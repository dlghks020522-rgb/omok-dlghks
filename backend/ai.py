import random

def find_best_move(game, difficulty):
    if difficulty == 'beginner': 
        return find_random_move(game)
    elif difficulty == 'intermediate': 
        return find_heuristic_move(game)
    else: 
        return find_random_move(game)

def find_random_move(game):
    empty_cells = [(x, y) for y in range(game.size) for x in range(game.size) if game.board[y][x] == 0]
    return random.choice(empty_cells) if empty_cells else None

def find_heuristic_move(game):
    best_score = -1
    best_move = None
    empty_cells = [(x, y) for y in range(game.size) for x in range(game.size) if game.board[y][x] == 0]
    
    for x, y in empty_cells:
        score = _calculate_score_for_cell(game, x, y)
        if score > best_score:
            best_score = score
            best_move = (x, y)
    
    return best_move if best_move is not None else find_random_move(game)

def _calculate_score_for_cell(game, x, y):
    ai_player = game.current_turn
    human_player = 2 if game.current_turn == 1 else 1
    
    # 공격 점수 계산
    game.board[y][x] = ai_player
    offensive_score = _get_score(game, x, y, ai_player)
    game.board[y][x] = 0
    
    # 방어 점수 계산
    game.board[y][x] = human_player
    defensive_score = _get_score(game, x, y, human_player)
    game.board[y][x] = 0
    
    # 공격에 더 높은 가중치 부여
    return offensive_score * 1.2 + defensive_score

def _get_score(game, x, y, player):
    scores = {'five': 100000, 'four': 10000, 'three': 1000, 'two': 100}
    total_score = 0
    directions = [(1, 0), (0, 1), (1, 1), (1, -1)]
    
    for dx, dy in directions:
        count = 1
        # 정방향
        nx, ny = x + dx, y + dy
        while 0 <= nx < game.size and 0 <= ny < game.size and game.board[ny][nx] == player:
            count += 1
            nx += dx
            ny += dy
        
        # 역방향
        nx, ny = x - dx, y - dy
        while 0 <= nx < game.size and 0 <= ny < game.size and game.board[ny][nx] == player:
            count += 1
            nx -= dx
            ny -= dy
        
        # 점수 계산
        if count >= 5: 
            total_score += scores['five']
        elif count == 4: 
            total_score += scores['four']
        elif count == 3: 
            total_score += scores['three']
        elif count == 2: 
            total_score += scores['two']
    
    return total_score