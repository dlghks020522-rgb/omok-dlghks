# 🚀 Azure Ubuntu VM 빠른 배포 가이드

## ⚡ 5분 배포 (자동 스크립트 사용)

### 1. Azure VM 생성
- **이미지**: Ubuntu Server 22.04 LTS
- **크기**: Standard_B2s (2 vCPU, 4GB RAM)
- **포트**: 22(SSH), 80(HTTP), 443(HTTPS), 8000(백엔드)

### 2. VM 접속
```bash
ssh azureuser@<VM_PUBLIC_IP>
```

### 3. 프로젝트 업로드
```bash
# 로컬에서 실행
scp -r ./omok-project-final azureuser@<VM_PUBLIC_IP>:~/
```

### 4. 자동 배포 실행
```bash
# VM에서 실행
cd omok-project-final
chmod +x deploy.sh
./deploy.sh
```

### 5. 완료! 🎉
- 브라우저에서 `http://<VM_PUBLIC_IP>` 접속
- 오목 게임 즐기기

---

## 🔧 수동 배포 (단계별)

### 필수 패키지 설치
```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y python3.11 python3.11-venv python3.11-pip nginx git curl
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs
```

### 백엔드 설정
```bash
cd backend
python3.11 -m venv venv
source venv/bin/activate
pip install -r requirements.txt gunicorn
```

### 프론트엔드 빌드
```bash
cd ../frontend
npm install
npm run build
```

### Nginx 설정
```bash
# /etc/nginx/sites-available/omok-game 파일 생성 후
sudo ln -s /etc/nginx/sites-available/omok-game /etc/nginx/sites-enabled/
sudo systemctl restart nginx
```

### 백엔드 서비스
```bash
# /etc/systemd/system/omok-game.service 파일 생성 후
sudo systemctl enable omok-game
sudo systemctl start omok-game
```

---

## 🌐 접속 정보

- **게임 URL**: `http://<VM_PUBLIC_IP>`
- **API**: `http://<VM_PUBLIC_IP>/api/`
- **WebSocket**: `ws://<VM_PUBLIC_IP>/ws/`

---

## 🚨 문제 해결

### 서비스 상태 확인
```bash
sudo systemctl status omok-game
sudo systemctl status nginx
```

### 로그 확인
```bash
sudo journalctl -u omok-game -f
sudo tail -f /var/log/nginx/error.log
```

### 포트 확인
```bash
sudo netstat -tlnp | grep :8000
sudo netstat -tlnp | grep :80
```

---

**자세한 내용은 `azure-deploy.md`를 참조하세요! 📚**
