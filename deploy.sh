#!/bin/bash

# 🚀 Azure Ubuntu VM 오목 게임 자동 배포 스크립트
# 사용법: chmod +x deploy.sh && ./deploy.sh

set -e  # 오류 발생 시 스크립트 중단

echo "🎯 오목 게임 Azure 배포 시작..."

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 로그 함수
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 시스템 업데이트
log_info "시스템 업데이트 중..."
sudo apt update && sudo apt upgrade -y

# 필수 패키지 설치
log_info "필수 패키지 설치 중..."
sudo apt install -y python3 python3-pip python3-venv nginx git curl software-properties-common

# Python 3.11 설치
log_info "Python 3.11 설치 중..."
sudo add-apt-repository ppa:deadsnakes/ppa -y
sudo apt update
sudo apt install -y python3.11 python3.11-venv python3.11-pip

# Node.js 설치
log_info "Node.js 설치 중..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# 프로젝트 디렉토리 확인
if [ ! -d "omok-project-final" ]; then
    log_error "omok-project-final 디렉토리를 찾을 수 없습니다."
    log_info "현재 디렉토리: $(pwd)"
    log_info "디렉토리 내용:"
    ls -la
    exit 1
fi

cd omok-project-final

# 백엔드 설정
log_info "백엔드 설정 중..."
cd backend

# Python 가상환경 생성
if [ ! -d "venv" ]; then
    log_info "Python 가상환경 생성 중..."
    python3.11 -m venv venv
fi

source venv/bin/activate

# 의존성 설치
log_info "Python 의존성 설치 중..."
pip install --upgrade pip
pip install -r requirements.txt
pip install gunicorn

# 프론트엔드 빌드
log_info "프론트엔드 빌드 중..."
cd ../frontend

# 의존성 설치
log_info "Node.js 의존성 설치 중..."
npm install

# 프로덕션 빌드
log_info "프로덕션 빌드 중..."
npm run build

# Nginx 설정
log_info "Nginx 설정 중..."
cd ..

# Nginx 설정 파일 생성
sudo tee /etc/nginx/sites-available/omok-game > /dev/null <<EOF
server {
    listen 80;
    server_name _;

    # 프론트엔드 정적 파일
    location / {
        root $(pwd)/frontend/dist;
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
sudo rm -f /etc/nginx/sites-enabled/default  # 기본 사이트 비활성화

# Nginx 설정 테스트 및 재시작
sudo nginx -t
sudo systemctl restart nginx
sudo systemctl enable nginx

# Systemd 서비스 파일 생성
log_info "백엔드 서비스 설정 중..."
sudo tee /etc/systemd/system/omok-game.service > /dev/null <<EOF
[Unit]
Description=Omok Game Backend
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$(pwd)/backend
Environment=PATH=$(pwd)/backend/venv/bin
ExecStart=$(pwd)/backend/venv/bin/gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 127.0.0.1:8000
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

# 서비스 활성화
sudo systemctl daemon-reload
sudo systemctl enable omok-game
sudo systemctl start omok-game

# 방화벽 설정
log_info "방화벽 설정 중..."
sudo ufw --force enable
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80
sudo ufw allow 443

# 서비스 상태 확인
log_info "서비스 상태 확인 중..."
sleep 5

if sudo systemctl is-active --quiet omok-game; then
    log_info "✅ 백엔드 서비스가 정상적으로 실행 중입니다."
else
    log_error "❌ 백엔드 서비스 실행 실패"
    sudo systemctl status omok-game
    exit 1
fi

if sudo systemctl is-active --quiet nginx; then
    log_info "✅ Nginx가 정상적으로 실행 중입니다."
else
    log_error "❌ Nginx 실행 실패"
    sudo systemctl status nginx
    exit 1
fi

# 포트 리스닝 확인
log_info "포트 리스닝 상태 확인 중..."
if sudo netstat -tlnp | grep -q ":8000"; then
    log_info "✅ 백엔드 서비스가 포트 8000에서 리스닝 중입니다."
else
    log_error "❌ 백엔드 서비스가 포트 8000에서 리스닝하지 않습니다."
fi

if sudo netstat -tlnp | grep -q ":80"; then
    log_info "✅ Nginx가 포트 80에서 리스닝 중입니다."
else
    log_error "❌ Nginx가 포트 80에서 리스닝하지 않습니다."
fi

# 공용 IP 확인
PUBLIC_IP=$(curl -s ifconfig.me)
log_info "🌐 공용 IP: $PUBLIC_IP"
log_info "🎮 오목 게임 접속 주소: http://$PUBLIC_IP"

# 배포 완료 메시지
echo ""
echo "🎉 배포가 완료되었습니다!"
echo ""
echo "📋 다음 단계:"
echo "1. 브라우저에서 http://$PUBLIC_IP 접속"
echo "2. 오목 게임 로비 확인"
echo "3. PvP 모드 테스트"
echo ""
echo "🔧 유용한 명령어:"
echo "- 서비스 상태 확인: sudo systemctl status omok-game"
echo "- 로그 확인: sudo journalctl -u omok-game -f"
echo "- 서비스 재시작: sudo systemctl restart omok-game"
echo "- Nginx 재시작: sudo systemctl restart nginx"
echo ""
echo "📚 문제 해결: azure-deploy.md 파일을 참조하세요."
echo ""
