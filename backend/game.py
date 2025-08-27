class OmokGame:
    def __init__(self, first_player=1, size=19):
        self.size = size
        self.board = [[0] * size for _ in range(size)]
        self.current_turn = first_player  # 1=흑, 2=백
        self.winner = None
        self.game_over = False

    def place_stone(self, x, y):
        if self.game_over:
            return False, "이미 게임이 끝났습니다."
        if self.board[y][x] != 0:
            return False, "이미 돌이 놓여 있습니다."

        # 흑 금수 규칙
        if self.current_turn == 1 and self.is_forbidden_move(x, y):
            return False, "흑의 금수 자리입니다!"

        # 정상 착수
        self.board[y][x] = self.current_turn

        if self.check_win(x, y):
            self.game_over = True
            self.winner = self.current_turn
            return True, f"{'흑' if self.current_turn == 1 else '백'}의 승리!"

        # 턴 교체
        self.current_turn = 2 if self.current_turn == 1 else 1
        return True, None

    # ---------------- 렌주룰 ----------------
    def is_forbidden_move(self, x, y):
        """흑의 금수(3-3, 4-4, 장목) 검사"""
        self.board[y][x] = 1
        open_threes = self.count_open_threes(x, y)
        open_fours = self.count_open_fours(x, y)
        overline = self.check_overline(x, y)
        self.board[y][x] = 0

        if overline: return True
        if open_threes >= 2: return True  # 3-3
        if open_fours >= 2: return True   # 4-4
        return False

    def check_overline(self, x, y):
        """육목 이상 금지"""
        return self.count_in_a_row(x, y, 1) >= 6

    def check_win(self, x, y):
        """정확히 5개만 승리"""
        return self.count_in_a_row(x, y, self.board[y][x]) == 5

    def count_in_a_row(self, x, y, color):
        """연속된 최대 길이"""
        directions = [(1,0),(0,1),(1,1),(1,-1)]
        longest = 1
        for dx, dy in directions:
            cnt = 1
            # 정방향
            nx, ny = x+dx, y+dy
            while 0 <= nx < self.size and 0 <= ny < self.size and self.board[ny][nx] == color:
                cnt += 1
                nx += dx; ny += dy
            # 역방향
            nx, ny = x-dx, y-dy
            while 0 <= nx < self.size and 0 <= ny < self.size and self.board[ny][nx] == color:
                cnt += 1
                nx -= dx; ny -= dy
            longest = max(longest, cnt)
        return longest

    def count_open_threes(self, x, y):
        """열린 3 개수"""
        return self.pattern_count(x, y, 1, length=3)

    def count_open_fours(self, x, y):
        """열린 4 개수"""
        return self.pattern_count(x, y, 1, length=4)

    def pattern_count(self, x, y, color, length):
        """열린 n (양쪽이 비어있는 n) 개수"""
        directions = [(1,0),(0,1),(1,1),(1,-1)]
        count = 0
        for dx, dy in directions:
            line = self.get_line(x, y, dx, dy, color)
            if self.is_open_pattern(line, length):
                count += 1
        return count

    def get_line(self, x, y, dx, dy, color):
        """(x,y)를 기준으로 직선상 연속된 돌 패턴 추출"""
        line = [1]  # 현재 착수
        # 정방향
        nx, ny = x+dx, y+dy
        while 0 <= nx < self.size and 0 <= ny < self.size and self.board[ny][nx] == color:
            line.append(1)
            nx += dx; ny += dy
        if 0 <= nx < self.size and 0 <= ny < self.size and self.board[ny][nx] == 0:
            line.append(0)  # 열린 끝

        # 역방향
        temp = []
        nx, ny = x-dx, y-dy
        while 0 <= nx < self.size and 0 <= ny < self.size and self.board[ny][nx] == color:
            temp.append(1)
            nx -= dx; ny -= dy
        if 0 <= nx < self.size and 0 <= ny < self.size and self.board[ny][nx] == 0:
            temp.append(0)  # 열린 끝
        line = temp[::-1] + line
        return line

    def is_open_pattern(self, line, length):
        """라인에서 열린 n 패턴인지 확인"""
        for i in range(len(line)-length-1):
            window = line[i:i+length+2]
            # 열린 n: [0, 1,1,...,1, 0]
            if window == [0] + [1]*length + [0]:
                return True
        return False
