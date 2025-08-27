import React from 'react';

function Board({ boardData, onCellClick }) {
    return (
        <div className="board" style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(19, 30px)',
            gridTemplateRows: 'repeat(19, 30px)',
            gap: '0px'
        }}>
            {boardData.map((row, y) =>
                row.map((cell, x) => (
                    <div 
                        key={`${y}-${x}`} 
                        className="cell" 
                        onClick={() => onCellClick(x, y)}
                        style={{
                            width: '30px',
                            height: '30px',
                            border: '1px solid #8B4513',
                            cursor: 'pointer',
                            position: 'relative',
                            backgroundColor: '#DEB887'
                        }}
                    >
                        {cell === 1 && <div className="stone black"></div>}
                        {cell === 2 && <div className="stone white"></div>}
                    </div>
                ))
            )}
        </div>
    );
}

export default Board;