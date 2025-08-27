import React, { useState, useEffect } from 'react';
import axios from 'axios';
import Game from './Game';

const API_URL = "http://localhost:8000/api";

function Lobby() {
    const [currentView, setCurrentView] = useState("lobby");
    const [settings, setSettings] = useState(null);
    const [joinGameId, setJoinGameId] = useState("");
    const [availableGames, setAvailableGames] = useState([]);
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState("");
    
    // 사용 가능한 PvP 게임 목록 가져오기
    const fetchAvailableGames = async () => {
        try {
            setLoading(true);
            const response = await axios.get(`${API_URL}/games/available`);
            setAvailableGames(response.data.games || []);
            setError("");
        } catch (err) {
            console.error("게임 목록 가져오기 실패:", err);
            setError("게임 목록을 가져올 수 없습니다.");
        } finally {
            setLoading(false);
        }
    };
    
    // 주기적으로 게임 목록 업데이트
    useEffect(() => {
        fetchAvailableGames();
        const interval = setInterval(fetchAvailableGames, 5000); // 5초마다 업데이트
        return () => clearInterval(interval);
    }, []);
    
    // 게임 시작 핸들러
    const handleStartPvAI = (difficulty) => {
        setSettings({ gameMode: "pvai", aiDifficulty: difficulty });
        setCurrentView("game");
    };
    
    // PvP 모드에서 방 만들기
    const handleCreatePvP = async () => {
        try {
            setLoading(true);
            const response = await axios.post(`${API_URL}/game/new`, { game_type: "pvp" });
            
            if (response.data.game_id) {
                setSettings({ 
                    gameMode: "pvp", 
                    mode: "create", 
                    gameId: response.data.game_id 
                });
                setCurrentView("game");
            }
        } catch (err) {
            console.error("PvP 게임 생성 실패:", err);
            setError("PvP 게임을 생성할 수 없습니다.");
        } finally {
            setLoading(false);
        }
    };
    
    // PvP 모드에서 방 참가
    const handleJoinPvP = async () => {
        if (!joinGameId.trim()) {
            setError("게임 ID를 입력해주세요.");
            return;
        }
        
        try {
            setLoading(true);
            const response = await axios.post(`${API_URL}/game/${joinGameId.trim()}/join`, { 
                game_id: joinGameId.trim() 
            });
            
            if (response.data.player_color) {
                setSettings({ 
                    gameMode: "pvp", 
                    mode: "join", 
                    gameId: joinGameId.trim(),
                    playerColor: response.data.player_color,
                    position: response.data.position
                });
                setCurrentView("game");
                setError("");
            }
        } catch (err) {
            console.error("게임 참가 실패:", err);
            if (err.response?.data?.detail) {
                setError(err.response.data.detail);
            } else {
                setError("게임에 참가할 수 없습니다.");
            }
        } finally {
            setLoading(false);
        }
    };
    
    // 게임 로비로 돌아가기
    const handleGoBack = () => {
        setCurrentView("lobby");
        setSettings(null);
        setJoinGameId("");
        setError("");
    };
    
    // 게임 화면으로 전환
    if (currentView === "game") {
        return <Game settings={settings} onGoBack={handleGoBack} />;
    }

    return (
        <div className="lobby-container">
            <h1>🎯 리액트 렌주룰 오목</h1>
            
            {/* 에러 메시지 */}
            {error && (
                <div style={{ 
                    color: 'red', 
                    backgroundColor: '#ffe6e6', 
                    padding: '10px', 
                    borderRadius: '5px', 
                    marginBottom: '20px' 
                }}>
                    {error}
                </div>
            )}

            {/* AI 대전 섹션 */}
            <div className="game-section">
                <h2>🤖 AI 대전</h2>
                <div className="button-group">
                    <button 
                        onClick={() => handleStartPvAI("easy")}
                        disabled={loading}
                        className="difficulty-btn easy"
                    >
                        🟢 쉬움
                    </button>
                    <button 
                        onClick={() => handleStartPvAI("normal")}
                        disabled={loading}
                        className="difficulty-btn normal"
                    >
                        🟡 보통
                    </button>
                    <button 
                        onClick={() => handleStartPvAI("hard")}
                        disabled={loading}
                        className="difficulty-btn hard"
                    >
                        🔴 어려움
                    </button>
                </div>
            </div>

            {/* PvP 대전 섹션 */}
            <div className="game-section">
                <h2>👥 PvP 대전</h2>
                
                {/* 방 만들기 */}
                <div className="pvp-section">
                    <h3>🏠 새 방 만들기</h3>
                    <button 
                        onClick={handleCreatePvP}
                        disabled={loading}
                        className="create-btn"
                    >
                        {loading ? "생성 중..." : "새 방 만들기"}
                    </button>
                </div>

                {/* 사용 가능한 게임 목록 */}
                <div className="pvp-section">
                    <h3>🔍 참가 가능한 방</h3>
                    {loading ? (
                        <p>게임 목록을 불러오는 중...</p>
                    ) : availableGames.length > 0 ? (
                        <div className="game-list">
                            {availableGames.map((game) => (
                                <div key={game.game_id} className="game-item">
                                    <span>방 ID: {game.game_id.slice(0, 8)}...</span>
                                    <span>플레이어: {game.player_count}/2</span>
                                    <button 
                                        onClick={() => {
                                            setJoinGameId(game.game_id);
                                            handleJoinPvP();
                                        }}
                                        className="join-btn"
                                    >
                                        참가하기
                                    </button>
                                </div>
                            ))}
                        </div>
                    ) : (
                        <p>참가 가능한 방이 없습니다.</p>
                    )}
                </div>

                {/* 직접 게임 ID로 참가 */}
                <div className="pvp-section">
                    <h3>🔑 게임 ID로 참가</h3>
                    <div className="join-input-group">
                        <input 
                            type="text" 
                            placeholder="게임 ID 입력" 
                            value={joinGameId} 
                            onChange={(e) => setJoinGameId(e.target.value)}
                            disabled={loading}
                        />
                        <button 
                            onClick={handleJoinPvP}
                            disabled={loading || !joinGameId.trim()}
                            className="join-btn"
                        >
                            {loading ? "참가 중..." : "참가하기"}
                        </button>
                    </div>
                </div>
            </div>

            {/* 새로고침 버튼 */}
            <div style={{ marginTop: '30px' }}>
                <button 
                    onClick={fetchAvailableGames}
                    disabled={loading}
                    className="refresh-btn"
                >
                    🔄 새로고침
                </button>
            </div>
        </div>
    );
}

export default Lobby;
