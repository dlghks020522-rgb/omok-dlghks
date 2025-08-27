from fastapi import FastAPI, WebSocket, WebSocketDisconnect, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel
from starlette.websockets import WebSocketState
import uuid
import os
from typing import Dict, Optional

from game import OmokGame
from ai import find_best_move

# ---------------------------------------------------------------------
# FastAPI 기본 설정
# ---------------------------------------------------------------------
app = FastAPI(title="오목 게임 서버", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 프론트엔드 정적 파일 서빙
frontend_path = os.path.join(os.path.dirname(__file__), "../frontend/dist")
if os.path.isdir(frontend_path):
    app.mount("/", StaticFiles(directory=frontend_path, html=True), name="frontend")

# ---------------------------------------------------------------------
# 게임 상태 관리
# ---------------------------------------------------------------------
class GameRoom:
    def __init__(self, game_id: str):
        self.game_id = game_id
        self.game = OmokGame(first_player=1)
        self.players = {"black": None, "white": None}  # WebSocket 연결
        self.player_colors = {}  # WebSocket -> 플레이어 컬러 매핑
        self.spectators = []  # 관전자들
        self.created_at = None
        self.is_active = True

# 게임 방 관리: { game_id: GameRoom }
game_rooms: Dict[str, GameRoom] = {}

# ---------------------------------------------------------------------
# 모델
# ---------------------------------------------------------------------
class Move(BaseModel):
    x: int
    y: int

class AIRequest(BaseModel):
    difficulty: str

class CreateGameRequest(BaseModel):
    game_type: str  # "pvp" or "pvai"

class JoinGameRequest(BaseModel):
    game_id: str

# ---------------------------------------------------------------------
# 유틸리티 함수
# ---------------------------------------------------------------------
def game_to_dict(game: OmokGame, game_id: str = None, message: str = ""):
    d = {
        "board": game.board,
        "current_turn": game.current_turn,
        "game_over": game.game_over,
        "winner": game.winner,
        "size": game.size,
    }
    if game_id is not None:
        d["game_id"] = game_id
    if message:
        d["message"] = message
    return d

def get_available_games():
    """사용 가능한 PvP 게임 목록 반환"""
    available = []
    for game_id, room in game_rooms.items():
        if room.is_active and room.game_type == "pvp":
            player_count = sum(1 for p in room.players.values() if p is not None)
            if player_count < 2:
                available.append({
                    "game_id": game_id,
                    "player_count": player_count,
                    "created_at": room.created_at
                })
    return available

# ---------------------------------------------------------------------
# REST API
# ---------------------------------------------------------------------
@app.post("/api/game/new")
async def create_game(request: CreateGameRequest):
    """새 게임 생성"""
    game_id = str(uuid.uuid4())
    
    if request.game_type == "pvp":
        # PvP 게임 생성
        room = GameRoom(game_id)
        room.game_type = "pvp"
        room.created_at = "now"  # 실제로는 datetime 사용
        game_rooms[game_id] = room
        
        return {
            "game_id": game_id,
            "game_type": "pvp",
            "message": "PvP 게임이 생성되었습니다. 다른 플레이어가 참가할 수 있습니다."
        }
    else:
        # PvAI 게임 생성
        game = OmokGame(first_player=1)
        game_rooms[game_id] = GameRoom(game_id)
        game_rooms[game_id].game = game
        game_rooms[game_id].game_type = "pvai"
        
        return {
            "game_id": game_id,
            "game_type": "pvai",
            "player_color": 1
        }

@app.get("/api/games/available")
async def get_available_games_api():
    """사용 가능한 PvP 게임 목록"""
    return {"games": get_available_games()}

@app.post("/api/game/{game_id}/join")
async def join_game(game_id: str, request: JoinGameRequest):
    """게임 참가"""
    if game_id not in game_rooms:
        raise HTTPException(status_code=404, detail="게임을 찾을 수 없습니다")
    
    room = game_rooms[game_id]
    if not room.is_active:
        raise HTTPException(status_code=400, detail="게임이 종료되었습니다")
    
    if room.game_type == "pvp":
        # PvP 게임 참가
        if room.players["black"] is None:
            return {"game_id": game_id, "player_color": 1, "position": "black"}
        elif room.players["white"] is None:
            return {"game_id": game_id, "player_color": 2, "position": "white"}
        else:
            raise HTTPException(status_code=400, detail="게임이 가득 찼습니다")
    else:
        # PvAI 게임 참가
        return {"game_id": game_id, "player_color": 1}

@app.get("/api/game/{game_id}")
async def get_game(game_id: str):
    """게임 상태 조회"""
    if game_id not in game_rooms:
        raise HTTPException(status_code=404, detail="게임을 찾을 수 없습니다")
    
    room = game_rooms[game_id]
    return game_to_dict(room.game, game_id)

@app.post("/api/game/{game_id}/move")
async def place_stone(game_id: str, move: Move):
    """돌 놓기"""
    if game_id not in game_rooms:
        raise HTTPException(status_code=404, detail="게임을 찾을 수 없습니다")
    
    room = game_rooms[game_id]
    if not room.is_active:
        raise HTTPException(status_code=400, detail="게임이 종료되었습니다")
    
    # 턴 검증
    current_player = room.game.current_turn
    if current_player == 1 and room.players["black"] is None:
        raise HTTPException(status_code=400, detail="흑 플레이어가 연결되지 않았습니다")
    if current_player == 2 and room.players["white"] is None:
        raise HTTPException(status_code=400, detail="백 플레이어가 연결되지 않았습니다")
    
    success, message = room.game.place_stone(move.x, move.y)
    if not success:
        return {"error": message}
    
    # 게임 상태 업데이트
    game_state = game_to_dict(room.game, game_id, message)
    
    # PvP인 경우 WebSocket으로 브로드캐스트
    if room.game_type == "pvp":
        await broadcast_game_update(room, game_state)
    
    return game_state

@app.post("/api/game/{game_id}/ai-move")
async def ai_move(game_id: str, req: AIRequest):
    """AI 수"""
    if game_id not in game_rooms:
        raise HTTPException(status_code=404, detail="게임을 찾을 수 없습니다")
    
    room = game_rooms[game_id]
    if room.game_type != "pvai":
        raise HTTPException(status_code=400, detail="PvAI 게임이 아닙니다")
    
    if room.game.game_over:
        raise HTTPException(status_code=400, detail="이미 종료된 게임입니다")
    
    # 난이도 매핑
    level_map = {
        "easy": "beginner",
        "normal": "intermediate", 
        "hard": "intermediate",
        "beginner": "beginner",
        "intermediate": "intermediate",
    }
    level = level_map.get(req.difficulty, "beginner")
    
    move = find_best_move(room.game, level)
    if not move:
        raise HTTPException(status_code=400, detail="AI 수를 찾지 못했습니다")
    
    success, message = room.game.place_stone(move[0], move[1])
    if not success:
        raise HTTPException(status_code=400, detail=f"AI 오류: {message}")
    
    return game_to_dict(room.game, game_id)

# ---------------------------------------------------------------------
# WebSocket 연결 관리
# ---------------------------------------------------------------------
async def broadcast_game_update(room: GameRoom, game_state: dict):
    """게임 상태를 모든 플레이어에게 브로드캐스트"""
    payload = {"type": "game_update", "payload": game_state}
    
    for player_ws in room.players.values():
        if player_ws and player_ws.application_state == WebSocketState.CONNECTED:
            try:
                await player_ws.send_json(payload)
            except Exception:
                pass

async def broadcast_chat(room: GameRoom, sender: str, message: str):
    """채팅 메시지를 모든 플레이어에게 브로드캐스트"""
    payload = {
        "type": "chat_message",
        "payload": {"sender": sender, "message": message}
    }
    
    for player_ws in room.players.values():
        if player_ws and player_ws.application_state == WebSocketState.CONNECTED:
            try:
                await player_ws.send_json(payload)
            except Exception:
                pass

@app.websocket("/ws/{game_id}")
async def websocket_endpoint(websocket: WebSocket, game_id: str):
    await websocket.accept()
    
    if game_id not in game_rooms:
        await websocket.close()
        return
    
    room = game_rooms[game_id]
    if not room.is_active:
        await websocket.close()
        return
    
    # 플레이어 위치 할당
    player_position = None
    player_color = None
    
    if room.players["black"] is None:
        room.players["black"] = websocket
        player_position = "black"
        player_color = 1
    elif room.players["white"] is None:
        room.players["white"] = websocket
        player_position = "white"
        player_color = 2
    else:
        # 관전자로 추가
        room.spectators.append(websocket)
        await websocket.send_json({
            "type": "system",
            "payload": {"message": "관전자로 참가했습니다."}
        })
    
    # 플레이어인 경우 입장 안내
    if player_position:
        room.player_colors[websocket] = player_color
        await websocket.send_json({
            "type": "system",
            "payload": {
                "message": f"게임에 참가했습니다. 당신의 돌은 {'흑' if player_color == 1 else '백'}입니다.",
                "player_color": player_color,
                "position": player_position
            }
        })
        
        # 게임 시작 조건 확인
        if room.players["black"] and room.players["white"]:
            await broadcast_game_update(room, game_to_dict(room.game, game_id, "게임이 시작되었습니다!"))
    
    try:
        while True:
            data = await websocket.receive_json()
            msg_type = data.get("type")
            
            if msg_type == "chat_message":
                sender_name = "흑" if player_color == 1 else "백" if player_color == 2 else "관전자"
                await broadcast_chat(room, sender_name, data["payload"]["message"])
            
            elif msg_type == "ready":
                # 플레이어 준비 상태
                pass
            
            else:
                continue
                
    except WebSocketDisconnect:
        # 연결 해제 처리
        if player_position:
            room.players[player_position] = None
            if websocket in room.player_colors:
                del room.player_colors[websocket]
        else:
            if websocket in room.spectators:
                room.spectators.remove(websocket)
        
        # 게임 종료 조건 확인
        if room.game_type == "pvp" and not any(room.players.values()):
            room.is_active = False
            del game_rooms[game_id]

# ---------------------------------------------------------------------
# 서버 상태 확인
# ---------------------------------------------------------------------
@app.get("/api/health")
async def health_check():
    return {"status": "healthy", "active_games": len(game_rooms)}
