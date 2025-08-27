# 🚀 Azure Ubuntu VM 오목 게임 배포 가이드

## 📋 사전 준비사항

- Azure 구독
- Azure CLI 설치 (선택사항)
- SSH 키 쌍 (VM 접속용)

## 🖥️ 1단계: Azure VM 생성

### Azure Portal에서 VM 생성

1. **Azure Portal** (https://portal.azure.com) 접속
2. **"가상 머신 만들기"** 클릭
3. **기본 정보** 설정:
   - 구독: 선택
   - 리소스 그룹: 새로 만들기 또는 기존 그룹 선택
   - 가상 머신 이름: `omok-game-server`
   - 지역: 가까운 지역 선택 (예: Korea Central)
   - 가용성 옵션: 기본값
   - 이미지: `Ubuntu Server 22.04 LTS`
   - 크기: `Standard_B2s` (2 vCPU, 4GB RAM) - 개발용
   - 인증 유형: `SSH 공개 키`
   - SSH 공개 키: 기존 키 또는 새로 생성

4. **네트워킹** 설정:
   - 가상 네트워크: 기본값
   - 서브넷: 기본값
   - 공용 IP: `새로 만들기`
   - NIC 네트워크 보안 그룹: `고급`
   - 공용 인바운드 포트: `선택한 포트 허용`
   - 인바운드 포트 선택: `22, 80, 443, 8000`

5. **검토 + 만들기** → **만들기**

## 🔧 2단계: VM 접속 및 기본 설정

### SSH로 VM 접속
```bash
ssh azureuser@<VM_PUBLIC_IP>
```

### 시스템 업데이트
```bash
sudo apt update && sudo apt upgrade -y
```

### 필수 패키지 설치
```bash
sudo apt install -y python3 python3-pip python3-venv nginx git curl
```

### Python 3.11+ 설치 (Ubuntu 22.04는 기본 3.10)
```bash
sudo apt install -y software-properties-common
sudo add-apt-repository ppa:deadsnakes/ppa
sudo apt update
sudo apt install -y python3.11 python3.11-venv python3.11-pip
```

## 📦 3단계: 프로젝트 배포

### 프로젝트 클론 또는 업로드
```bash
# 방법 1: Git에서 클론
git clone <your-repo-url>
cd omok-project-final

# 방법 2: 로컬에서 SCP로 업로드
# 로컬 터미널에서:
scp -r ./omok-project-final azureuser@<VM_PUBLIC_IP>:~/
```

### 백엔드 설정
```bash
cd backend

# Python 가상환경 생성
python3.11 -m venv venv
source venv/bin/activate

# 의존성 설치
pip install -r requirements.txt

# 추가 의존성 설치 (프로덕션용)
pip install gunicorn
```

### 프론트엔드 빌드
```bash
cd ../frontend

# Node.js 설치 (최신 LTS 버전)
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# 의존성 설치 및 빌드
npm install
npm run build
```

## 🌐 4단계: Nginx 설정

### Nginx 설정 파일 생성
```bash
sudo nano /etc/nginx/sites-available/omok-game
```

### 설정 내용
```nginx
server {
    listen 80;
    server_name <VM_PUBLIC_IP>;  # 또는 도메인

    # 프론트엔드 정적 파일
    location / {
        root /home/azureuser/omok-project-final/frontend/dist;
        try_files $uri $uri/ /index.html;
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
```

### Nginx 활성화
```bash
sudo ln -s /etc/nginx/sites-available/omok-game /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
sudo systemctl enable nginx
```

## 🔄 5단계: 백엔드 서비스 설정

### Systemd 서비스 파일 생성
```bash
sudo nano /etc/systemd/system/omok-game.service
```

### 서비스 내용
```ini
[Unit]
Description=Omok Game Backend
After=network.target

[Service]
Type=simple
User=azureuser
WorkingDirectory=/home/azureuser/omok-project-final/backend
Environment=PATH=/home/azureuser/omok-project-final/backend/venv/bin
ExecStart=/home/azureuser/omok-project-final/backend/venv/bin/gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 127.0.0.1:8000
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
```

### 서비스 활성화
```bash
sudo systemctl daemon-reload
sudo systemctl enable omok-game
sudo systemctl start omok-game
sudo systemctl status omok-game
```

## 🔒 6단계: 방화벽 및 보안 설정

### UFW 방화벽 설정
```bash
sudo ufw enable
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80
sudo ufw allow 443
sudo ufw status
```

### Azure NSG 규칙 확인
- Azure Portal에서 VM의 네트워크 보안 그룹 확인
- 인바운드 규칙: 22(SSH), 80(HTTP), 443(HTTPS), 8000(백엔드) 허용

## 🧪 7단계: 테스트

### 서비스 상태 확인
```bash
# 백엔드 서비스 상태
sudo systemctl status omok-game

# Nginx 상태
sudo systemctl status nginx

# 포트 리스닝 확인
sudo netstat -tlnp | grep :8000
sudo netstat -tlnp | grep :80
```

### 브라우저에서 테스트
- `http://<VM_PUBLIC_IP>` 접속
- 오목 게임 로비 표시 확인
- PvP 모드 테스트

## 📝 8단계: 로그 및 모니터링

### 로그 확인
```bash
# 백엔드 로그
sudo journalctl -u omok-game -f

# Nginx 로그
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log
```

### 서비스 재시작
```bash
# 백엔드 재시작
sudo systemctl restart omok-game

# Nginx 재시작
sudo systemctl restart nginx
```

## 🔧 9단계: 추가 최적화

### SSL 인증서 설정 (Let's Encrypt)
```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d yourdomain.com
```

### PM2 사용 (선택사항)
```bash
npm install -g pm2
cd /home/azureuser/omok-project-final/backend
pm2 start "gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 127.0.0.1:8000" --name omok-game
pm2 startup
pm2 save
```

## 🚨 문제 해결

### 일반적인 문제들
1. **포트 8000 접근 불가**: 방화벽 및 NSG 규칙 확인
2. **Nginx 502 에러**: 백엔드 서비스 상태 확인
3. **WebSocket 연결 실패**: 프록시 설정 확인

### 디버깅 명령어
```bash
# 서비스 로그
sudo journalctl -u omok-game -n 50

# 포트 사용 확인
sudo lsof -i :8000

# 프로세스 확인
ps aux | grep gunicorn
```

## 📊 성능 모니터링

### 시스템 리소스 확인
```bash
# CPU, 메모리 사용량
htop

# 디스크 사용량
df -h

# 네트워크 연결
netstat -an | grep :8000
```

## 🎯 다음 단계

- 도메인 연결
- CDN 설정
- 백업 전략
- 모니터링 도구 설정
- 로드 밸런서 설정

---

**배포 완료 후**: `http://<VM_PUBLIC_IP>`에서 오목 게임을 즐기세요! 🎮
