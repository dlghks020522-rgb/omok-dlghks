import React, { useState, useEffect, useCallback, useRef } from 'react';
import axios from 'axios';
import Board from './Board';

// REST API - 로컬 개발 환경용
const API_URL = "http://localhost:8000/api";
// WebSocket - 로컬 개발 환경용
const WS_URL  = "ws://localhost:8000/ws";

function Game({ settings, onGoBack }) {
    const { gameMode, aiDifficulty, mode, gameId: initialGameId, playerColor: initialPlayerColor, position } = settings;

    const [gameId, setGameId] = useState(initialGameId);
    const [gameState, setGameState] = useState(null);
    const [message, setMessage] = useState("오목 게임을 시작합니다.");
    const [socket, setSocket] = useState(null);
    const [chatMessages, setChatMessages] = useState([]);
    const [inputMessage, setInputMessage] = useState("");
    const [playerColor, setPlayerColor] = useState(initialPlayerColor);
    const [gameStarted, setGameStarted] = useState(false);
    const [waitingForPlayer, setWaitingForPlayer] = useState(false);
    const messagesEndRef = useRef(null);

    // 채팅 스크롤 자동
    useEffect(() => {
        messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
    }, [chatMessages]);

    // 게임 상태 불러오기
    const fetchGameState = useCallback(async (id) => {
        try {
            const response = await axios.get(`${API_URL}/game/${id}`);
            setGameState(response.data);
        } catch (error) {
            console.error("게임 상태 불러오기 실패:", error);
        }
    }, []);

    // 새로운 게임 시작 (내가 방장)
    const startNewGame = useCallback(async () => {
        try {
            setMessage("새로운 게임을 생성 중입니다...");
            setGameState(null);
            
            if (gameMode === 'pvp') {
                // PvP 게임 생성
                const response = await axios.post(`${API_URL}/game/new`, { game_type: "pvp" });
                const newGameId = response.data.game_id;
                setGameId(newGameId);
                setPlayerColor(1); // 방장은 항상 흑
                setWaitingForPlayer(true);
                setMessage("다른 플레이어가 참가할 때까지 기다리는 중...");
            } else {
                // PvAI 게임 생성
                const response = await axios.post(`${API_URL}/game/new`, { game_type: "pvai" });
                const newGameId = response.data.game_id;
                setGameId(newGameId);
                setPlayerColor(response.data.player_color);
                await fetchGameState(newGameId);
                setMessage("");
            }
        } catch (error) {
            console.error("새 게임 생성 실패:", error);
            setMessage("게임을 시작할 수 없습니다. 서버 상태를 확인하세요.");
        }
    }, [fetchGameState, gameMode]);

    // 기존 게임 참가 (상대방 방에 들어가기)
    const joinExistingGame = useCallback(async (id) => {
        try {
            setMessage("게임에 참가 중입니다...");
            const response = await axios.post(`${API_URL}/game/${id}/join`, { game_id: id });
            
            if (response.data.player_color) {
                setGameId(response.data.game_id);
                setPlayerColor(response.data.player_color);
                setWaitingForPlayer(false);
                await fetchGameState(response.data.game_id);
                setMessage("게임에 참가했습니다!");
            }
        } catch (error) {
            console.error("게임 참가 실패:", error);
            if (error.response?.data?.detail) {
                setMessage(error.response.data.detail);
            } else {
                setMessage("게임에 참가할 수 없습니다.");
            }
        }
    }, [fetchGameState]);

    // 초기 게임 설정
    useEffect(() => {
        if (gameMode === 'pvp' && mode === 'join' && initialGameId) {
            // 기존 게임에 참가
            joinExistingGame(initialGameId);
        } else {
            // 새 게임 시작
            startNewGame();
        }
    }, [gameMode, mode, initialGameId, joinExistingGame, startNewGame]);

    // PvP WebSocket 연결
    useEffect(() => {
        if (!gameId || gameMode !== 'pvp') return;

        const ws = new WebSocket(`${WS_URL}/${gameId}`);

        ws.onopen = () => {
            console.log("WebSocket connected");
            setMessage("게임에 연결되었습니다.");
        };
        
        ws.onmessage = (event) => {
            const data = JSON.parse(event.data);
            console.log("WebSocket message:", data);
            
            if (data.type === 'chat_message') {
                setChatMessages(prev => [...prev, { 
                    text: data.payload.message, 
                    sender: data.payload.sender || "상대방" 
                }]);
            } else if (data.type === 'game_update') {
                setGameState(data.payload);
                setWaitingForPlayer(false);
                setGameStarted(true);
                
                if (data.payload.message) {
                    setMessage(data.payload.message);
                }
            } else if (data.type === 'system') {
                // 시스템 메시지 처리
                if (data.payload.player_color) {
                    setPlayerColor(data.payload.player_color);
                }
                if (data.payload.message) {
                    setMessage(data.payload.message);
                }
                
                // 게임 시작 조건 확인
                if (data.payload.message && data.payload.message.includes("게임이 시작되었습니다")) {
                    setGameStarted(true);
                    setWaitingForPlayer(false);
                }
            }
        };
        
        ws.onclose = () => {
            console.log("WebSocket disconnected");
            setMessage("게임 연결이 끊어졌습니다.");
        };
        
        ws.onerror = (err) => {
            console.error("WebSocket error", err);
            setMessage("게임 연결 오류가 발생했습니다.");
        };

        setSocket(ws);

        return () => {
            if (ws.readyState === WebSocket.OPEN) {
                ws.close();
            }
        };
    }, [gameId, gameMode]);

    // 채팅 전송
    const handleSendMessage = () => {
        if (socket && socket.readyState === WebSocket.OPEN && inputMessage.trim() !== "") {
            const payload = {
                type: "chat_message",
                payload: { message: inputMessage }
            };
            socket.send(JSON.stringify(payload));
            setInputMessage("");
            setChatMessages(prev => [...prev, { text: inputMessage, sender: "나" }]);
        } else {
            console.warn("WebSocket이 열려있지 않습니다.");
        }
    };

    const handleChatInputChange = (e) => setInputMessage(e.target.value);
    const handleChatInputKeyPress = (e) => { if (e.key === 'Enter') handleSendMessage(); };

    // 바둑돌 두기
    const handleCellClick = async (x, y) => {
        if (!gameId || (gameState && gameState.game_over)) return;
        
        // PvAI 모드에서 AI 차례가 아니면 못 둠
        if (gameMode === 'pvai' && gameState.current_turn !== 1) return;
        
        // PvP 모드에서 내 차례가 아니면 못 둠
        if (gameMode === 'pvp' && gameState.current_turn !== playerColor) return;
        
        // PvP 모드에서 게임이 시작되지 않았으면 못 둠
        if (gameMode === 'pvp' && !gameStarted) return;

        try {
            const response = await axios.post(`${API_URL}/game/${gameId}/move`, { x, y });
            
            if (response.data.error) {
                setMessage(response.data.error);
                return;
            }
            
            if (gameMode === 'pvp') {
                // PvP는 WebSocket으로 상태 업데이트됨
                return;
            }
            
            // PvAI 모드 처리
            const newGameState = response.data;
            setMessage(newGameState.message || "");
            setGameState(newGameState);

            if (!newGameState.game_over) {
                setMessage("AI가 생각 중입니다...");
                const aiMoveResponse = await axios.post(`${API_URL}/game/${gameId}/ai-move`, { difficulty: aiDifficulty });
                setGameState(aiMoveResponse.data);
                setMessage("");
            }
        } catch (error) {
            if (error.response?.data?.detail) {
                setMessage(error.response.data.detail);
            } else {
                setMessage("알 수 없는 오류가 발생했습니다.");
            }
        }
    };

    const getGameStatusMessage = () => {
        if (!gameState) return message || "게임 로딩 중...";
        
        if (gameState.game_over) {
            if (message && message.includes("승리")) return message;
            const winner = gameState.winner === 1 ? '흑' : '백';
            return `게임 종료! 승자: ${winner}`;
        }
        
        if (waitingForPlayer) {
            return "다른 플레이어가 참가할 때까지 기다리는 중...";
        }
        
        if (message) return message;
        
        const currentPlayer = gameState.current_turn === 1 ? '흑' : '백';
        const isMyTurn = gameState.current_turn === playerColor;
        return `${currentPlayer} 차례${isMyTurn ? ' (내 차례)' : ''}`;
    };

    const getGameTitle = () => {
        if (gameMode === 'pvp') {
            if (mode === 'create') {
                return 'PvP - 방장 (흑)';
            } else {
                return `PvP - ${playerColor === 1 ? '흑' : '백'}`;
            }
        } else {
            return `PvAI - ${aiDifficulty}`;
        }
    };

    return (
        <div className="game-container">
            <h1>🎯 {getGameTitle()}</h1>
            
            {gameMode === 'pvp' && gameId && (
                <div className="game-info-box">
                    <p><strong>게임 ID:</strong> {gameId}</p>
                    <p><strong>내 돌:</strong> {playerColor === 1 ? '흑' : '백'}</p>
                    {mode === 'create' && (
                        <p><strong>상태:</strong> {waitingForPlayer ? '대기 중' : '게임 진행 중'}</p>
                    )}
                </div>
            )}
            
            <div className="game-info">{getGameStatusMessage()}</div>
            
            {gameState ? (
                <Board boardData={gameState.board} onCellClick={handleCellClick} />
            ) : (
                <div className="loading-board">
                    <p>{message}</p>
                </div>
            )}

            <div className="game-controls">
                <button onClick={startNewGame} className="control-btn">
                    🔄 재시작
                </button>
                <button onClick={onGoBack} className="control-btn">
                    🏠 로비로 돌아가기
                </button>
            </div>

            {gameMode === 'pvp' && (
                <div className="chat-container">
                    <h3>💬 채팅</h3>
                    <div className="messages">
                        {chatMessages.map((msg, index) => (
                            <div key={index} className="message">
                                <strong>{msg.sender}:</strong> {msg.text}
                            </div>
                        ))}
                        <div ref={messagesEndRef} />
                    </div>
                    <div className="chat-input">
                        <input 
                            type="text" 
                            value={inputMessage} 
                            onChange={handleChatInputChange} 
                            onKeyPress={handleChatInputKeyPress} 
                            placeholder="메시지 입력..." 
                            disabled={!gameStarted}
                        />
                        <button onClick={handleSendMessage} disabled={!gameStarted}>
                            전송
                        </button>
                    </div>
                </div>
            )}
        </div>
    );
}

export default Game;
