# 1. 시스템 업데이트
sudo apt update && sudo apt upgrade -y
# 2. 필수 패키지 설치
sudo apt install -y python3.11 python3.11-venv python3.11-pip nginx git curl software-properties-common
# 3. Python 3.11 설치
sudo add-apt-repository ppa:deadsnakes/ppa -y
sudo apt update
sudo apt install -y python3.11 python3.11-venv python3.11-pip
# 4. Node.js 설치
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs
ls
# 시스템 업데이트
sudo apt update && sudo apt upgrade -y
# 필수 패키지 설치
sudo apt install -y python3.11 python3.11-venv python3.11-pip nginx git curl software-properties-common
# Python 3.11 설치
sudo add-apt-repository ppa:deadsnakes/ppa -y
sudo apt update
sudo apt install -y python3.11 python3.11-venv python3.11-pip
# Node.js 설치
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs
ls
git clone https://github.com/dlghks020522-rgb/omok-dlghks.git
ls
cd omok-dlghks
ls -la
# 백엔드 디렉토리로 이동
cd backend
# Python 가상환경 생성
python3.11 -m venv venv
# 가상환경 활성화
source venv/bin/activate
# 의존성 설치
pip install -r requirements.txt
# 추가로 gunicorn 설치 (프로덕션용)
pip install gunicorn
# 서버 실행 테스트 (백그라운드에서)
nohup python main.py > server.log 2>&1 &
# 로그 확인
tail -f server.log
python3.11 -m venv venv
sudo apt install python3.11
ls
python3.11 -m venv venv
# pip 직접 설치
sudo apt install python3.11-pip
# 가상환경 생성 (--without-pip 옵션 사용)
python3.11 -m venv venv --without-pip
# 가상환경 활성화
source venv/bin/activate
# pip 수동 설치
curl https://bootstrap.pypa.io/get-pip.py | python
source venv/bin/activate
curl https://bootstrap.pypa.io/get-pip.py | python
pip install -r requirements.txt
# 추가로 gunicorn 설치 (프로덕션용)
pip install gunicorn
# 서버 실행 테스트 (백그라운드에서)
nohup python main.py > server.log 2>&1 &
# 로그 확인
tail -f server.lo
# 프론트엔드 디렉토리로 이동
cd ../frontend
# Node.js 의존성 설치
npm install
# 프로덕션 빌드
npm run build
# 빌드 결과 확인
ls -la dist/
# Nginx 설정 파일 생성
sudo tee /etc/nginx/sites-available/omok-game > /dev/null <<EOF
server {
    listen 80;
    server_name _;

    # 프론트엔드 정적 파일
    location / {
        root $(pwd)/dist;
        try_files \$uri \$uri/ /index.html;
    }

    # 백엔드 API 프록시
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }

    # WebSocket 프록시
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

# Nginx 활성화
sudo ln -sf /etc/nginx/sites-available/omok-game /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
# Nginx 설정 테스트 및 재시작
sudo nginx -t
sudo systemctl restart nginx
sudo systemctl enable nginx
# 백엔드 디렉토리로 돌아가기
cd ../backend
# Systemd 서비스 파일 생성
sudo tee /etc/systemd/system/omok-game.service > /dev/null <<EOF
[Unit]
Description=Omok Game Backend
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$(pwd)
Environment=PATH=$(pwd)/venv/bin
ExecStart=$(pwd)/venv/bin/gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 127.0.0.1:8000
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

# 서비스 활성화
sudo systemctl daemon-reload
sudo systemctl enable omok-game
sudo systemctl start omok-game
# 서비스 상태 확인
sudo systemctl status omok-game
sudo ln -sf /etc/nginx/sites-available/omok-game /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
# Nginx 설정 테스트 및 재시작
sudo nginx -t
sudo systemctl restart nginx
sudo systemctl enable nginx
# 시스템 업데이트
sudo apt update
# Nginx 설치
sudo apt install nginx -y
# Nginx 상태 확인
sudo systemctl status nginx
[200~# sites-available 디렉토리 확인
ls -la /etc/nginx/
# sites-enabled 디렉토리 생성 (없다면)
sudo mkdir -p /etc/nginx/sites-enabled
# 심볼릭 링크 생성
sudo ln -sf /etc/nginx/sites-available/omok-game /etc/nginx/sites-enabled/
# Nginx 설정 테스트
sudo nginx -t
# Nginx 재시작
sudo systemctl restart nginx
# Nginx 자동 시작 설정
sudo systemctl enable nginx
# Nginx 상태 확인
sudo systemctl status nginx
# Nginx가 포트 80에서 리스닝하는지 확인
sudo netstat -tlnp | grep :80
# 또는 ss 명령어 사용
sudo ss -tlnp | grep :80
sudo ln -sf /etc/nginx/sites-available/omok-game /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
# Nginx 설정 테스트 및 재시작
sudo nginx -t
sudo systemctl restart nginx
sudo systemctl enable nginx
# 백엔드 디렉토리로 돌아가기
cd ../backend
# Systemd 서비스 파일 생성
sudo tee /etc/systemd/system/omok-game.service > /dev/null <<EOF
[Unit]
Description=Omok Game Backend
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$(pwd)
Environment=PATH=$(pwd)/venv/bin
ExecStart=$(pwd)/venv/bin/gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 127.0.0.1:8000
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

# 서비스 활성화
sudo systemctl daemon-reload
sudo systemctl enable omok-game
sudo systemctl start omok-game
# 서비스 상태 확인
sudo systemctl status omok-game
# UFW 방화벽 설정
sudo ufw --force enable
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80
sudo ufw allow 443
# 방화벽 상태 확인
sudo ufw status
# 서비스 상태 확인
sudo systemctl status omok-game
sudo systemctl status nginx
# 포트 리스닝 확인
sudo netstat -tlnp | grep :8000
sudo netstat -tlnp | grep :80
# 공용 IP 확인
curl -s ifconfig.me
# 백엔드 디렉토리로 이동하고 서버 실행
cd ~/omok-dlghks/backend && source venv/bin/activate && nohup python main.py > server.log 2>&1 &
# 서버 상태 확인
sleep 3 && ps aux | grep python && sudo netstat -tlnp | grep :8000
# 공용 IP 확인
echo "서버 IP: $(curl -s ifconfig.me)"
# 백엔드 디렉토리로 이동하고 서버 실행
cd ~/omok-dlghks/backend && source venv/bin/activate && nohup python main.py > server.log 2>&1 &
# 서버 상태 확인
sleep 3 && ps aux | grep python && sudo netstat -tlnp | grep :8000
# 공용 IP 확인
echo "서버 IP: $(curl -s ifconfig.me)"
tail -f server.log
# 포트 8000 상태 확인
sudo ss -tlnp | grep :8000
# 포트 80 상태 확인 (Nginx)
sudo ss -tlnp | grep :80
# Nginx 상태 확인
sudo systemctl status nginx
# Nginx가 실행되지 않았다면 시작
sudo systemctl start nginx
sudo systemctl enable nginx
cd ~/omok-dlghks && sudo tee /etc/nginx/sites-available/omok-game > /dev/null <<EOF
server {
    listen 80;
    server_name _;
    
    location / {
        root /home/jme09042/omok-dlghks/frontend/dist;
        try_files \$uri \$uri/ /index.html;
    }
    
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
    
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

sudo mkdir -p /etc/nginx/sites-enabled && sudo rm -f /etc/nginx/sites-enabled/default && sudo ln -sf /etc/nginx/sites-available/omok-game /etc/nginx/sites-enabled/ && sudo nginx -t && sudo systemctl start nginx && sudo systemctl status nginx
# 포트 80 (Nginx) 확인
sudo ss -tlnp | grep :80
# 포트 8000 (백엔드) 확인
sudo ss -tlnp | grep :8000
# 방화벽 상태 확인
sudo ufw status
# 필요한 포트 허용
sudo ufw allow 80
sudo ufw allow 443
sudo ufw allow 8000
# 프론트엔드 디렉토리 확인
ls -la ~/omok-dlghks/frontend/
# dist 폴더가 없다면 빌드
cd ~/omok-dlghks/frontend
npm install
npm run build
# 로컬에서 API 테스트
curl http://localhost/api/health
# 또는
curl http://127.0.0.1/api/health
# 백엔드 디렉토리로 이동
cd ~/omok-dlghks/backend
# 가상환경 활성화
source venv/bin/activate
# 백엔드 서버 직접 테스트
curl http://localhost:8000/api/health
# 프로세스 확인
ps aux | grep gunicorn
# 포트 상태 확인
sudo ss -tlnp | grep :8000
# 백엔드 로그 확인
tail -f server.log
# main.py 파일 내용 확인
cat main.py
nano main.py
# 백업
cp main.py main.py.backup
# 간단한 테스트용 main.py 생성
cat > main.py << 'EOF'
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="오목 게임 서버", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {"message": "오목 게임 서버가 실행 중입니다!"}

@app.get("/api/health")
async def health_check():
    return {"status": "healthy", "message": "서버가 정상적으로 실행 중입니다"}

@app.get("/api/test")
async def test():
    return {"message": "API 테스트 성공!"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
EOF

# 기존 프로세스 종료
pkill -f gunicorn
# 새로운 main.py로 서버 시작
nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1 &
# 상태 확인
sleep 3 && ps aux | grep gunicorn
# 서버 재시작 후 테스트
curl http://127.0.0.1:8000/
curl http://127.0.0.1:8000/api/health
curl http://127.0.0.1:8000/api/test
# 백업
cp main.py main.py.backup
# 간단한 테스트용 main.py 생성
cat > main.py << 'EOF'
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="오목 게임 서버", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {"message": "오목 게임 서버가 실행 중입니다!"}

@app.get("/api/health")
async def health_check():
    return {"status": "healthy", "message": "서버가 정상적으로 실행 중입니다"}

@app.get("/api/test")
async def test():
    return {"message": "API 테스트 성공!"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
EOF

# 기존 프로세스 모두 종료
pkill -f gunicorn
# 잠시 대기
sleep 2
# 새로운 main.py로 서버 시작
nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1 &
# 상태 확인
sleep 3 && ps aux | grep gunicorn
# 서버 로그 확인
tail -f server.log
# 서버 재시작 후 테스트
curl http://127.0.0.1:8000/
curl http://127.0.0.1:8000/api/health
curl http://127.0.0.1:8000/api/test
# 모든 gunicorn 프로세스 강제 종료
sudo pkill -f gunicorn
# 또는 더 강력하게
sudo pkill -9 -f gunicorn
# 프로세스 확인
ps aux | grep gunicorn
# 포트 8000 사용 상태 확인
sudo ss -tlnp | grep :8000
# 또는
sudo lsof -i :8000
# 새로운 main.py로 서버 시작
nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1 &
# 상태 확인
sleep 3 && ps aux | grep gunicorn
# 포트 8000 상태 확인
sudo ss -tlnp | grep :8000
# 서버 재시작 후 테스트
curl http://127.0.0.1:8000/
curl http://127.0.0.1:8000/api/health
curl http://127.0.0.1:8000/api/test
# 외부에서도 테스트
curl http://0.0.0.0:8000/api/health
(venv) jme09042@smail.kongju.ac.kr@omok-dlghks:~/omok-dlghks/backend$ # 포트 8000 상태 확인
sudo ss -tlnp | grep :8000
LISTEN 0      2048       127.0.0.1:8000      0.0.0.0:*    users:(("gunicorn",pid=14167,fd=5),("gunicorn",pid=14164,fd=5),("gunicorn",pid=14163,fd=5),("gunicorn",pid=14162,fd=5),("gunicorn",pid=14161,fd=5))
(venv) jme09042@smail.kongju.ac.kr@omok-dlghks:~/omok-dlghks/backend$ # 서버 재시작 후 테스트
curl http://127.0.0.1:8000/
curl http://127.0.0.1:8000/api/health
curl http://127.0.0.1:8000/api/test
# 외부에서도 테스트
curl http://0.0.0.0:8000/api/health
[1]+  Exit 1                  nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1
{"message":"오목 게임 서버가 실행 중입니다!"}{"status":"healthy","message":"서버가 정상적으로 실행 중입니다"}{"message":"API 테스트 성공!"}{"status":"healthy","message":"서버가 정상적으로 실행 중입니다"}(venv) jme09042@smail.kongju.ac.kr@omok-dlghks:~/omok-dlghks/backend$ 
# 프론트엔드 디렉토리 확인
ls -la ~/omok-dlghks/frontend/
# dist 폴더 확인
ls -la ~/omok-dlghks/frontend/dist/
# 프론트엔드 디렉토리로 이동
cd ~/omok-dlghks/frontend
# 의존성 설치
npm install
# 프로덕션 빌드
npm run build
# 빌드 결과 확인
ls -la dist/
# Nginx 재시작 후 테스트
curl http://localhost/
curl http://localhost/api/health
# 간단한 테스트 페이지 생성
sudo tee /var/www/html/index.html > /dev/null <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>오목 게임 서버</title>
    <style>
        body { font-family: Arial, sans-serif; text-align: center; padding: 50px; }
        .container { max-width: 600px; margin: 0 auto; }
        .status { background: #e8f5e8; padding: 20px; border-radius: 10px; margin: 20px 0; }
        .api-test { background: #f0f8ff; padding: 20px; border-radius: 10px; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎯 오목 게임 서버</h1>
        <div class="status">
            <h2>✅ 서버 상태</h2>
            <p>백엔드 API가 정상적으로 실행 중입니다!</p>
            <p>서버 IP: 4.190.168.60</p>
        </div>
        <div class="api-test">
            <h2>🔧 API 테스트</h2>
            <p><a href="/api/health" target="_blank">/api/health</a> - 서버 상태 확인</p>
            <p><a href="/api/test" target="_blank">/api/test</a> - API 테스트</p>
        </div>
        <div style="margin-top: 30px;">
            <h3>🎮 다음 단계</h3>
            <p>프론트엔드를 빌드하여 완전한 오목 게임을 실행하세요!</p>
        </div>
    </div>
</body>
</html>
EOF

# Nginx 재시작 후 테스트
curl http://localhost/
curl http://localhost/api/health
# Nginx 설정을 간단하게 수정
sudo tee /etc/nginx/sites-available/omok-game > /dev/null <<EOF
server {
    listen 80;
    server_name _;

    # 간단한 테스트 페이지
    location / {
        root /var/www/html;
        try_files \$uri \$uri/ /index.html;
    }

    # 백엔드 API 프록시
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

# Nginx 재시작
sudo nginx -t
sudo systemctl restart nginx
# 서버 재시작 후 테스트
curl http://127.0.0.1:8000/
curl http://127.0.0.1:8000/api/health
curl http://127.0.0.1:8000/api/test
# 외부에서도 테스트
curl http://0.0.0.0:8000/api/health
# Nginx 에러 로그 확인
sudo tail -f /var/log/nginx/error.log
# 간단한 테스트 페이지 생성
sudo tee /var/www/html/index.html > /dev/null <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>오목 게임 서버</title>
    <style>
        body { font-family: Arial, sans-serif; text-align: center; padding: 50px; }
        .container { max-width: 600px; margin: 0 auto; }
        .status { background: #e8f5e8; padding: 20px; border-radius: 10px; margin: 20px 0; }
        .api-test { background: #f0f8ff; padding: 20px; border-radius: 10px; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎯 오목 게임 서버</h1>
        <div class="status">
            <h2>✅ 서버 상태</h2>
            <p>백엔드 API가 정상적으로 실행 중입니다!</p>
            <p>서버 IP: 4.190.168.60</p>
        </div>
        <div class="api-test">
            <h2>🔧 API 테스트</h2>
            <p><a href="/api/health" target="_blank">/api/health</a> - 서버 상태 확인</p>
            <p><a href="/api/test" target="_blank">/api/test</a> - API 테스트</p>
        </div>
        <div style="margin-top: 30px;">
            <h3>🎮 다음 단계</h3>
            <p>프론트엔드를 빌드하여 완전한 오목 게임을 실행하세요!</p>
        </div>
    </div>
</body>
</html>
EOF

# Nginx 설정을 완전히 수정
sudo tee /etc/nginx/sites-available/omok-game > /dev/null <<EOF
server {
    listen 80;
    server_name _;

    # 간단한 테스트 페이지
    location / {
        root /var/www/html;
        try_files \$uri \$uri/ /index.html;
        index index.html;
    }

    # 백엔드 API 프록시
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

# Nginx 설정 테스트 및 재시작
sudo nginx -t
sudo systemctl restart nginx
# HTML 파일 권한 확인
ls -la /var/www/html/
# 권한 수정
sudo chown -R www-data:www-data /var/www/html/
sudo chmod -R 755 /var/www/html/
# Nginx 재시작 후 테스트
curl http://localhost/
curl http://localhost/api/health
# Nginx 설정을 완전히 수정 (간단한 HTML 파일 사용)
sudo tee /etc/nginx/sites-available/omok-game > /dev/null <<EOF
server {
    listen 80;
    server_name _;

    # 간단한 테스트 페이지
    location / {
        root /var/www/html;
        index index.html;
    }

    # 백엔드 API 프록시
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

# 간단한 테스트 페이지 생성
sudo tee /var/www/html/index.html > /dev/null <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>오목 게임 서버</title>
    <style>
        body { font-family: Arial, sans-serif; text-align: center; padding: 50px; }
        .container { max-width: 600px; margin: 0 auto; }
        .status { background: #e8f5e8; padding: 20px; border-radius: 10px; margin: 20px 0; }
        .api-test { background: #f0f8ff; padding: 20px; border-radius: 10px; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎯 오목 게임 서버</h1>
        <div class="status">
            <h2>✅ 서버 상태</h2>
            <p>백엔드 API가 정상적으로 실행 중입니다!</p>
            <p>서버 IP: 4.190.168.60</p>
        </div>
        <div class="api-test">
            <h2>🔧 API 테스트</h2>
            <p><a href="/api/health" target="_blank">/api/health</a> - 서버 상태 확인</p>
            <p><a href="/api/test" target="_blank">/api/test</a> - API 테스트</p>
        </div>
        <div style="margin-top: 30px;">
            <h3>🎮 다음 단계</h3>
            <p>프론트엔드를 빌드하여 완전한 오목 게임을 실행하세요!</p>
        </div>
    </div>
</body>
</html>
EOF

# HTML 파일 권한 설정
sudo chown -R www-data:www-data /var/www/html/
sudo chmod -R 755 /var/www/html/
# 파일 확인
ls -la /var/www/html/
# Nginx 설정 테스트
sudo nginx -t
# Nginx 재시작
sudo systemctl restart nginx
# Nginx 상태 확인
sudo systemctl status nginx
# Nginx 재시작 후 테스트
curl http://localhost/
curl http://localhost/api/health
# 현재 디렉토리 확인
pwd
# 프로젝트 위치로 이동
cd ~/omok-dlghks
# 백엔드 서버 상태 확인
ps aux | grep gunicorn
# Nginx 상태 확인
sudo systemctl status nginx
# 포트 상태 확인
sudo ss -tlnp | grep :8000
sudo ss -tlnp | grep :80
# 백엔드 디렉토리로 이동
cd ~/omok-dlghks/backend
# 가상환경 활성화
source venv/bin/activate
# 백엔드 서버 시작
nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1 &
# 상태 확인
sleep 3 && ps aux | grep gunicorn
# 백엔드 디렉토리로 이동
cd ~/omok-dlghks/backend
# 가상환경 활성화
source venv/bin/activate
# 백엔드 서버 시작
nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1 &
# 상태 확인
sleep 3 && ps aux | grep gunicorn
# 포트 8000 상태 확인
sudo ss -tlnp | grep :8000
# 백엔드 API 테스트
curl http://127.0.0.1:8000/api/health
# 메인 페이지 테스트
curl http://localhost/
# API 프록시 테스트
curl http://localhost/api/health
echo "=== 방화벽 상태 ===" && sudo ufw status && echo -e "\n=== 포트 80 허용 ===" && sudo ufw allow 80/tcp && echo -e "\n=== 방화벽 활성화 ===" && sudo ufw enable && echo -e "\n=== 최종 상태 ===" && sudo ufw status
curl http://localhost/ 
echo "=== 방화벽 설정 ===" && sudo ufw allow 80/tcp && sudo ufw enable && echo -e "\n=== 최종 상태 ===" && sudo ufw status
curl http://localhost/
# 프론트엔드 디렉토리로 이동
cd ~/omok-dlghks/frontend
# 의존성 설치
npm install
# 프로덕션 빌드
npm run build
# Nginx 설정 파일 수정
sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;

    # 프론트엔드 정적 파일 서빙
    location / {
        root /home/jme09042/omok-dlghks/frontend/dist;
        try_files $uri $uri/ /index.html;
        add_header Content-Type "text/html; charset=utf-8";
    }

    # 백엔드 API 프록시
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # WebSocket 프록시
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

# 설정 테스트
sudo nginx -t
# Nginx 재시작
sudo systemctl restart nginx
# 상태 확인
sudo systemctl status nginx
cd ~/omok-dlghks/frontend && npm install && npm run build && echo "=== Nginx 설정 수정 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /home/jme09042/omok-dlghks/frontend/dist;
        try_files $uri $uri/ /index.html;
        add_header Content-Type "text/html; charset=utf-8";
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

echo "=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx && echo "=== 상태 확인 ===" && sudo systemctl status nginx
;
echo "=== 에러 로그 확인 ===" && sudo tail -10 /var/log/nginx/error.log && echo -e "\n=== 프론트엔드 상태 ===" && ls -la ~/omok-dlghks/frontend/ && echo -e "\n=== 간단한 HTML 생성 ===" && sudo tee /var/www/html/index.html > /dev/null << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>오목 게임</title>
    <meta charset="utf-8">
</head>
<body>
    <h1>�� 오목 게임</h1>
    <p>서버가 정상 작동 중입니다!</p>
    <p><a href="/api/health">API 상태 확인</a></p>
</body>
</html>
EOF

echo "=== 권한 수정 ===" && sudo chown -R www-data:www-data ~/omok-dlghks/frontend/dist && sudo chmod -R 755 ~/omok-dlghks/frontend/dist && echo -e "\n=== Nginx 설정 수정 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /home/jme09042/omok-dlghks/frontend/dist;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx && echo -e "\n=== 상태 확인 ===" && sudo systemctl status nginx
echo "=== 에러 로그 확인 ===" && sudo tail -20 /var/log/nginx/error.log && echo -e "\n=== 프론트엔드 상태 ===" && ls -la ~/omok-dlghks/frontend/dist/ && echo -e "\n=== Nginx 설정 확인 ===" && sudo cat /etc/nginx/sites-available/omok-game
echo "=== 강력한 권한 설정 ===" && sudo chmod -R 777 ~/omok-dlghks/frontend/dist && echo -e "\n=== Nginx 설정 단순화 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /home/jme09042/omok-dlghks/frontend/dist;
        index index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF

echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx && echo -e "\n=== 상태 확인 ===" && sudo systemctl status nginx
echo "=== Nginx 사용자 확인 ===" && ps aux | grep nginx && echo -e "\n=== 상위 디렉토리 권한 설정 ===" && sudo chmod 755 ~/omok-dlghks && sudo chmod 755 ~/omok-dlghks/frontend && echo -e "\n=== 프론트엔드 권한 설정 ===" && sudo chmod -R 755 ~/omok-dlghks/frontend/dist && echo -e "\n=== 최종 권한 확인 ===" && ls -la ~/omok-dlghks/frontend/dist/
echo "=== 로컬 테스트 ===" && curl http://localhost/ && echo -e "\n\n=== API 테스트 ===" && curl http://localhost/api/health && echo -e "\n\n=== Nginx 재시작 ===" && sudo systemctl restart nginx && echo -e "\n=== 상태 확인 ===" && sudo systemctl status nginx
echo "=== 에러 로그 확인 ===" && sudo tail -20 /var/log/nginx/error.log && echo -e "\n=== 간단한 HTML 생성 ===" && sudo tee /var/www/html/index.html > /dev/null << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>오목 게임</title>
    <meta charset="utf-8">
</head>
<body>
    <h1>�� 오목 게임</h1>
    <p>서버가 정상 작동 중입니다!</p>
    <p><a href="/api/health">API 상태 확인</a></p>
</body>
</html>
EOF

echo -e "\n=== Nginx 설정 수정 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /var/www/html;
        index index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF

echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx
echo "=== Nginx 설정 완료 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /var/www/html;
        index index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF

echo -e "\n=== Nginx 재시작 ===" && sudo systemctl restart nginx && echo -e "\n=== 상태 확인 ===" && sudo systemctl status nginx && echo -e "\n=== 로컬 테스트 ===" && curl http://localhost/
cd ~/omok-dlghks/frontend && echo "=== 프론트엔드 빌드 ===" && npm run build && echo -e "\n=== Nginx 설정 수정 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /home/jme09042/omok-dlghks/frontend/dist;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

echo -e "\n=== 권한 설정 ===" && sudo chown -R www-data:www-data ~/omok-dlghks/frontend/dist && sudo chmod -R 755 ~/omok-dlghks/frontend/dist && echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx
echo "=== 권한 문제 해결 ===" && sudo chown -R jme09042@smail.kongju.ac.kr:jme09042@smail.kongju.ac.kr ~/omok-dlghks/frontend/dist && echo -e "\n=== 프론트엔드 빌드 ===" && npm run build && echo -e "\n=== 빌드 후 권한 설정 ===" && sudo chown -R www-data:www-data ~/omok-dlghks/frontend/dist && sudo chmod -R 755 ~/omok-dlghks/frontend/dist && echo -e "\n=== 빌드 결과 확인 ===" && ls -la dist/
echo "=== Nginx 설정 수정 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /home/jme09042/omok-dlghks/frontend/dist;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx && echo -e "\n=== 상태 확인 ===" && sudo systemctl status nginx && echo -e "\n=== 로컬 테스트 ===" && curl http://localhost/ | head -20
echo "=== 에러 로그 확인 ===" && sudo tail -20 /var/log/nginx/error.log && echo -e "\n=== 현재 설정 확인 ===" && sudo cat /etc/nginx/sites-available/omok-game && echo -e "\n=== 프론트엔드 파일 확인 ===" && ls -la ~/omok-dlghks/frontend/dist/ && echo -e "\n=== index.html 내용 확인 ===" && cat ~/omok-dlghks/frontend/dist/index.html | head -10
echo "=== 강력한 권한 설정 ===" && sudo chmod -R 777 ~/omok-dlghks/frontend/dist && sudo chmod 755 ~/omok-dlghks && sudo chmod 755 ~/omok-dlghks/frontend && echo -e "\n=== Nginx 설정 단순화 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /home/jme09042/omok-dlghks/frontend/dist;
        index index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx && echo -e "\n=== 상태 확인 ===" && sudo systemctl status nginx
# 현재 Nginx 설정 확인
sudo cat /etc/nginx/sites-available/omok-game
# sites-enabled 링크 확인
ls -la /etc/nginx/sites-enabled/
echo "=== 현재 상태 확인 ===" && ls -la ~/omok-dlghks/frontend/dist/ && echo -e "\n=== 강력한 권한 설정 ===" && sudo chmod -R 777 ~/omok-dlghks/frontend/dist && sudo chmod 777 ~/omok-dlghks/frontend && sudo chmod 777 ~/omok-dlghks && echo -e "\n=== Nginx 설정 확인 ===" && sudo cat /etc/nginx/sites-available/omok-game && echo -e "\n=== 에러 로그 확인 ===" && sudo tail -10 /var/log/nginx/error.log
echo "=== Nginx 완전 재시작 ===" && sudo systemctl stop nginx && sudo pkill -9 nginx && sudo systemctl start nginx && echo -e "\n=== 상태 확인 ===" && sudo systemctl status nginx && echo -e "\n=== 로컬 테스트 ===" && sleep 3 && curl http://localhost/ | head -20
# Nginx 완전 중지
sudo systemctl stop nginx
# Nginx 프로세스 강제 종료
sudo pkill -9 nginx
# Nginx 시작
sudo systemctl start nginx
# 상태 확인
sudo systemctl status nginx
# 로컬 테스트
curl http://localhost/
# API 테스트
curl http://localhost/api/health
# Nginx 완전 중지
sudo systemctl stop nginx
# Nginx 프로세스 강제 종료
sudo pkill -9 nginx
# Nginx 시작
sudo systemctl start nginx
# 상태 확인
sudo systemctl status nginx
echo "=== 간단한 HTML 생성 ===" && sudo tee /var/www/html/index.html > /dev/null << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>오목 게임</title>
    <meta charset="utf-8">
</head>
<body>
    <h1> 오목 게임</h1>
    <p>서버가 정상 작동 중입니다!</p>
    <p><a href="/api/health">API 상태 확인</a></p>
</body>
</html>
EOF

echo -e "\n=== Nginx 설정 수정 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /var/www/html;
        index index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF

echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx && echo -e "\n=== 상태 확인 ===" && sudo systemctl status nginx
cd ~/omok-dlghks/frontend && echo "=== 프론트엔드 빌드 ===" && npm run build && echo -e "\n=== Nginx 설정 수정 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /home/jme09042/omok-dlghks/frontend/dist;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

echo -e "\n=== 권한 설정 ===" && sudo chown -R www-data:www-data ~/omok-dlghks/frontend/dist && sudo chmod -R 755 ~/omok-dlghks/frontend/dist && echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx
cd ~/omok-dlghks/frontend && echo "=== 프론트엔드 빌드 ===" && npm run build && echo -e "\n=== Nginx 설정 수정 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /home/jme09042/omok-dlghks/frontend/dist;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

echo -e "\n=== 권한 설정 ===" && sudo chown -R www-data:www-data ~/omok-dlghks/frontend/dist && sudo chmod -R 755 ~/omok-dlghks/frontend/dist && echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx
echo "=== 권한 문제 해결 ===" && sudo chown -R jme09042@smail.kongju.ac.kr:jme09042@smail.kongju.ac.kr ~/omok-dlghks/frontend/dist && echo -e "\n=== 프론트엔드 빌드 ===" && npm run build && echo -e "\n=== 빌드 후 권한 설정 ===" && sudo chown -R www-data:www-data ~/omok-dlghks/frontend/dist && sudo chmod -R 755 ~/omok-dlghks/frontend/dist && echo -e "\n=== 빌드 결과 확인 ===" && ls -la dist/
# 시스템 표준 웹 디렉토리 사용
sudo mkdir -p /var/www/omok-game
sudo chown -R www-data:www-data /var/www/omok-game
# 프론트엔드를 시스템 디렉토리로 복사
sudo cp -r ~/omok-dlghks/frontend/dist/* /var/www/omok-game/
# Nginx 설정 수정
sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    
    location / {
        root /var/www/omok-game;
        index index.html;
    }
    
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF

echo "=== 시스템 표준 디렉토리 생성 ===" && sudo mkdir -p /var/www/omok-game && sudo chown -R www-data:www-data /var/www/omok-game && echo -e "\n=== 프론트엔드 복사 ===" && sudo cp -r ~/omok-dlghks/frontend/dist/* /var/www/omok-game/ && echo -e "\n=== Nginx 설정 수정 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /var/www/omok-game;
        index index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF

echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx
echo "=== 백엔드 상태 확인 ===" && ps aux | grep gunicorn && echo -e "\n=== 포트 상태 확인 ===" && sudo ss -tlnp | grep :8000 && echo -e "\n=== 백엔드 재시작 ===" && cd ~/omok-dlghks/backend && source venv/bin/activate && sudo pkill -9 -f gunicorn && nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1 & sleep 3 && echo -e "\n=== 백엔드 상태 확인 ===" && ps aux | grep gunicorn && echo -e "\n=== API 테스트 ===" && curl http://127.0.0.1:8000/api/health
cd ~/omok-dlghks/backend && source venv/bin/activate && echo "=== 백엔드 서버 시작 ===" && nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1 & sleep 3 && echo -e "\n=== 백엔드 상태 확인 ===" && ps aux | grep gunicorn && echo -e "\n=== API 테스트 ===" && curl http://127.0.0.1:8000/api/health && echo -e "\n=== Nginx API 테스트 ===" && curl http://localhost/api/health
# 백엔드 프로세스 상태 확인
ps aux | grep gunicorn
# 포트 8000 상태 확인
sudo ss -tlnp | grep :8000
# 백엔드 로그 확인
cd ~/omok-dlghks/backend
tail -20 server.log
# 로컬 API 테스트
curl http://127.0.0.1:8000/api/health
# 게임 목록 API 테스트
curl http://127.0.0.1:8000/api/games
# Nginx를 통한 API 테스트
curl http://localhost/api/health
# 백엔드 디렉토리로 이동
cd ~/omok-dlghks/backend
# 가상환경 활성화
source venv/bin/activate
# 기존 프로세스 종료
sudo pkill -9 -f gunicorn
# 백엔드 서버를 0.0.0.0:8000으로 시작 (외부 접근 허용)
nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1 &
# 상태 확인
sleep 3 && ps aux | grep gunicorn
# 포트 8000 상태 확인
sudo ss -tlnp | grep :8000
# API 재테스트
curl http://127.0.0.1:8000/api/health
# 백엔드 코드 확인
cd ~/omok-dlghks/backend
cat main.py
# 또는 특정 부분만 확인
head -50 main.py
# 백엔드 코드에 필요한 엔드포인트 추가
sudo tee main.py > /dev/null << 'EOF'
from fastapi import FastAPI, WebSocket, WebSocketDisconnect, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Dict, Optional
import json
import uuid
from datetime import datetime

app = FastAPI()

# CORS 설정
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 게임 방 관리
game_rooms: Dict[str, Dict] = {}

class GameCreate(BaseModel):
    game_type: str  # "pvp" or "pvai"
    ai_difficulty: Optional[str] = "normal"

class GameJoin(BaseModel):
    game_id: str

@app.get("/")
async def root():
    return {"message": "오목 게임 서버"}

@app.get("/api/health")
async def health_check():
    return {"status": "healthy", "message": "서버가 정상적으로 실행 중입니다"}

@app.get("/api/games")
async def get_games():
    """사용 가능한 게임 목록 반환"""
    available_games = []
    for game_id, game_info in game_rooms.items():
        if game_info["status"] == "waiting":
            available_games.append({
                "id": game_id,
                "type": game_info["game_type"],
                "created_at": game_info["created_at"],
                "players": len(game_info["players"])
            })
    return {"games": available_games}

@app.post("/api/create_game")
async def create_game(game: GameCreate):
    """새 게임 방 생성"""
    game_id = str(uuid.uuid4())
    game_rooms[game_id] = {
        "id": game_id,
        "game_type": game.game_type,
        "ai_difficulty": game.ai_difficulty,
        "status": "waiting",
        "players": [],
        "board": [[0] * 19 for _ in range(19)],
        "current_turn": "black",
        "created_at": datetime.now().isoformat()
    }
    return {"game_id": game_id, "message": "게임이 생성되었습니다"}

@app.post("/api/join_game")
async def join_game(game: GameJoin):
    """기존 게임에 참가"""
    if game.game_id not in game_rooms:
        raise HTTPException(status_code=404, detail="게임을 찾을 수 없습니다")
    
    game_room = game_rooms[game.game_id]
    if game_room["status"] != "waiting":
        raise HTTPException(status_code=400, detail="게임이 이미 시작되었습니다")
    
    if len(game_room["players"]) >= 2:
        raise HTTPException(status_code=400, detail="게임이 가득 찼습니다")
    
    return {"message": "게임에 참가했습니다", "game_info": game_room}

@app.websocket("/ws/{game_id}")
async def websocket_endpoint(websocket: WebSocket, game_id: str):
    await websocket.accept()
    
    if game_id not in game_rooms:
        await websocket.close(code=4004, reason="게임을 찾을 수 없습니다")
        return
    
    try:
        while True:
            data = await websocket.receive_text()
            message = json.loads(data)
            
            # 메시지 처리 로직
            await websocket.send_text(json.dumps({
                "type": "message",
                "content": f"메시지 수신: {message}"
            }))
            
    except WebSocketDisconnect:
        pass

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
EOF

# 백엔드 코드에 필요한 엔드포인트 추가
sudo tee main.py > /dev/null << 'EOF'
from fastapi import FastAPI, WebSocket, WebSocketDisconnect, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Dict, Optional
import json
import uuid
from datetime import datetime

app = FastAPI()

# CORS 설정
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 게임 방 관리
game_rooms: Dict[str, Dict] = {}

class GameCreate(BaseModel):
    game_type: str  # "pvp" or "pvai"
    ai_difficulty: Optional[str] = "normal"

class GameJoin(BaseModel):
    game_id: str

@app.get("/")
async def root():
    return {"message": "오목 게임 서버"}

@app.get("/api/health")
async def health_check():
    return {"status": "healthy", "message": "서버가 정상적으로 실행 중입니다"}

@app.get("/api/games")
async def get_games():
    """사용 가능한 게임 목록 반환"""
    available_games = []
    for game_id, game_info in game_rooms.items():
        if game_info["status"] == "waiting":
            available_games.append({
                "id": game_id,
                "type": game_info["game_type"],
                "created_at": game_info["created_at"],
                "players": len(game_info["players"])
            })
    return {"games": available_games}

@app.post("/api/create_game")
async def create_game(game: GameCreate):
    """새 게임 방 생성"""
    game_id = str(uuid.uuid4())
    game_rooms[game_id] = {
        "id": game_id,
        "game_type": game.game_type,
        "ai_difficulty": game.ai_difficulty,
        "status": "waiting",
        "players": [],
        "board": [[0] * 19 for _ in range(19)],
        "current_turn": "black",
        "created_at": datetime.now().isoformat()
    }
    return {"game_id": game_id, "message": "게임이 생성되었습니다"}

@app.post("/api/join_game")
async def join_game(game: GameJoin):
    """기존 게임에 참가"""
    if game.game_id not in game_rooms:
        raise HTTPException(status_code=404, detail="게임을 찾을 수 없습니다")
    
    game_room = game_rooms[game.game_id]
    if game_room["status"] != "waiting":
        raise HTTPException(status_code=400, detail="게임이 이미 시작되었습니다")
    
    if len(game_room["players"]) >= 2:
        raise HTTPException(status_code=400, detail="게임이 가득 찼습니다")
    
    return {"message": "게임에 참가했습니다", "game_info": game_room}

@app.websocket("/ws/{game_id}")
async def websocket_endpoint(websocket: WebSocket, game_id: str):
    await websocket.accept()
    
    if game_id not in game_rooms:
        await websocket.close(code=4004, reason="게임을 찾을 수 없습니다")
        return
    
    try:
        while True:
            data = await websocket.receive_text()
            message = json.loads(data)
            
            # 메시지 처리 로직
            await websocket.send_text(json.dumps({
                "type": "message",
                "content": f"메시지 수신: {message}"
            }))
            
    except WebSocketDisconnect:
        pass

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
EOF

# 백엔드 재시작
sudo pkill -9 -f gunicorn
nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1 &
# 상태 확인
sleep 3 && ps aux | grep gunicorn
# 기존 main.py 백업
cp main.py main.py.backup
# 새로운 main.py 생성
cat > main.py << 'EOF'
from fastapi import FastAPI, WebSocket, WebSocketDisconnect, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Dict, Optional
import json
import uuid
from datetime import datetime

app = FastAPI(title="오목 게임 서버", version="1.0.0")

# CORS 설정
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 게임 방 관리
game_rooms: Dict[str, Dict] = {}

class GameCreate(BaseModel):
    game_type: str  # "pvp" or "pvai"
    ai_difficulty: Optional[str] = "normal"

class GameJoin(BaseModel):
    game_id: str

@app.get("/")
async def root():
    return {"message": "오목 게임 서버가 실행 중입니다!"}

@app.get("/api/health")
async def health_check():
    return {"status": "healthy", "message": "서버가 정상적으로 실행 중입니다"}

@app.get("/api/test")
async def test():
    return {"message": "API 테스트 성공!"}

@app.get("/api/games")
async def get_games():
    """사용 가능한 게임 목록 반환"""
    available_games = []
    for game_id, game_info in game_rooms.items():
        if game_info["status"] == "waiting":
            available_games.append({
                "id": game_id,
                "type": game_info["game_type"],
                "created_at": game_info["created_at"],
                "players": len(game_info["players"])
            })
    return {"games": available_games}

@app.post("/api/create_game")
async def create_game(game: GameCreate):
    """새 게임 방 생성"""
    game_id = str(uuid.uuid4())
    game_rooms[game_id] = {
        "id": game_id,
        "game_type": game.game_type,
        "ai_difficulty": game.ai_difficulty,
        "status": "waiting",
        "players": [],
        "board": [[0] * 19 for _ in range(19)],
        "current_turn": "black",
        "created_at": datetime.now().isoformat()
    }
    return {"game_id": game_id, "message": "게임이 생성되었습니다"}

@app.post("/api/join_game")
async def join_game(game: GameJoin):
    """기존 게임에 참가"""
    if game.game_id not in game_rooms:
        raise HTTPException(status_code=404, detail="게임을 찾을 수 없습니다")
    
    game_room = game_rooms[game.game_id]
    if game_room["status"] != "waiting":
        raise HTTPException(status_code=400, detail="게임이 이미 시작되었습니다")
    
    if len(game_room["players"]) >= 2:
        raise HTTPException(status_code=400, detail="게임이 가득 찼습니다")
    
    return {"message": "게임에 참가했습니다", "game_info": game_room}

@app.websocket("/ws/{game_id}")
async def websocket_endpoint(websocket: WebSocket, game_id: str):
    await websocket.accept()
    
    if game_id not in game_rooms:
        await websocket.close(code=4004, reason="게임을 찾을 수 없습니다")
        return
    
    try:
        while True:
            data = await websocket.receive_text()
            message = json.loads(data)
            
            # 메시지 처리 로직
            await websocket.send_text(json.dumps({
                "type": "message",
                "content": f"메시지 수신: {message}"
            }))
            
    except WebSocketDisconnect:
        pass

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
EOF

# 파일 내용 확인
head -30 main.py
# 파일 크기 확인
ls -la main.py
# 백엔드 재시작
sudo pkill -9 -f gunicorn
nohup gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000 > server.log 2>&1 &
# 상태 확인
sleep 3 && ps aux | grep gunicorn
# 게임 목록 API 테스트
curl http://127.0.0.1:8000/api/games
# 게임 생성 API 테스트
curl -X POST http://127.0.0.1:8000/api/create_game   -H "Content-Type: application/json"   -d '{"game_type": "pvp", "ai_difficulty": "normal"}'
# Nginx를 통한 API 테스트
curl http://localhost/api/games
# 백엔드 로그 확인
tail -20 server.log
# 또는 실시간 로그 모니터링
tail -f server.log
# 프론트엔드 디렉토리로 이동
cd ~/omok-dlghks/frontend
# Lobby.jsx 파일 확인
cat src/components/Lobby.jsx
# Game.jsx 파일 확인
cat src/components/Game.jsx
# 프론트엔드 재빌드
npm run build
# 빌드 결과 확인
ls -la dist/
# Nginx 설정 확인
sudo cat /etc/nginx/sites-available/omok-game
# Nginx 설정 확인
sudo cat /etc/nginx/sites-available/omok-game
# Nginx 재시작
sudo systemctl restart nginx
# 상태 확인
sudo systemctl status nginx
# 현재 Nginx 설정 확인
sudo cat /etc/nginx/sites-available/omok-game
# Nginx 설정을 올바르게 수정
sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    
    # 오목 게임 프론트엔드
    location / {
        root /var/www/omok-game;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
    
    # 백엔드 API 프록시 - 중요!
    location /api/ {
        proxy_pass http://127.0.0.1:8000/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    # WebSocket 프록시
    location /ws/ {
        proxy_pass http://127.0.0.1:8000/ws/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

# 설정 테스트
sudo nginx -t
# Nginx 재시작
sudo systemctl restart nginx
# 상태 확인
sudo systemctl status nginx
# Nginx를 통한 API 테스트
curl http://localhost/api/health
curl http://localhost/api/games
# 외부에서 API 테스트
curl http://4.190.168.60/api/health
# 설정 테스트
sudo nginx -t
# Nginx 재시작
sudo systemctl restart nginx
# 상태 확인
sudo systemctl status nginx
# Nginx 설정 확인
sudo cat /etc/nginx/sites-available/omok-game
# 백엔드 상태 확인
ps aux | grep gunicorn
# 포트 상태 확인
sudo ss -tlnp | grep :8000
# API 직접 테스트
curl http://127.0.0.1:8000/api/health
# Nginx 에러 로그 확인
sudo tail -20 /var/log/nginx/error.log
# Nginx 액세스 로그 확인
sudo tail -20 /var/log/nginx/access.log
# Nginx 설정을 수정 (프록시 경로 문제 해결)
sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    
    # 프론트엔드
    location / {
        root /var/www/omok-game;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
    
    # API 프록시 - 경로 문제 해결!
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    # WebSocket
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF

# 설정 테스트
sudo nginx -t
# Nginx 재시작
sudo systemctl restart nginx
# 상태 확인
sudo systemctl status nginx
echo "=== Nginx 설정 수정 ===" && sudo tee /etc/nginx/sites-available/omok-game > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    location / {
        root /var/www/omok-game;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    location /ws/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF

echo -e "\n=== Nginx 재시작 ===" && sudo nginx -t && sudo systemctl restart nginx && echo -e "\n=== 상태 확인 ===" && sudo systemctl status nginx && echo -e "\n=== API 테스트 ===" && curl http://localhost/api/health
echo "=== 로컬 API 테스트 ===" && curl http://localhost/api/health && echo -e "\n=== 외부 API 테스트 ===" && curl http://4.190.168.60/api/health && echo -e "\n=== 게임 생성 테스트 ===" && curl -X POST http://localhost/api/create_game -H "Content-Type: application/json" -d '{"game_type": "pvp", "ai_difficulty": "normal"}'
cd ~/omok-dlghks/frontend && echo "=== 잘못된 API URL 찾기 ===" && grep -r "localhost:8000" src/ && echo -e "\n=== 잘못된 API 경로 찾기 ===" && grep -r "api/games/available" src/ && echo -e "\n=== API URL 수정 ===" && sed -i 's|http://localhost:8000|/api|g' src/components/Lobby.jsx && sed -i 's|ws://localhost:8000|ws://4.190.168.60/ws|g' src/components/Lobby.jsx && echo -e "\n=== 수정된 파일 확인 ===" && grep -r "/api" src/components/Lobby.jsx
# 프론트엔드 재빌드
npm run build
# 빌드 결과 확인
ls -la dist/
# Nginx 재시작
sudo systemctl restart nginx
# 상태 확인
sudo systemctl status nginx
cd
npm install -g @‌anthropic-ai/claude-code
cd
ls
cd
