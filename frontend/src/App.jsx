import React, { useState } from 'react';
import Lobby from './components/Lobby';
import Game from './components/Game';
import './App.css';

function App() {
    const [gameSettings, setGameSettings] = useState(null);

    const handleStartGame = (mode, difficulty) => {
-        setGameSettings({ mode, difficulty });
+        // Game.jsx가 기대하는 이름으로 맞춰줌
+        setGameSettings({ gameMode: mode, aiDifficulty: difficulty });
    };

    const handleGoBackToLobby = () => {
        setGameSettings(null);
    };

    return (
        <div className="App">
            {!gameSettings ? (
                <Lobby onStartGame={handleStartGame} />
            ) : (
                <Game settings={gameSettings} onGoBack={handleGoBackToLobby} />
            )}
        </div>
    );
}
export default App;