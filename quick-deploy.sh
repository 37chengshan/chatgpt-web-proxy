#!/bin/bash

# ChatGPT 网页代理 - 一键快速部署脚本
# 适用于已有Docker环境的服务器

set -e

echo "================================"
echo "  ChatGPT 网页代理 - 快速部署"
echo "================================"
echo ""

# 生成随机密码
generate_password() {
    openssl rand -base64 12 | tr -d "=+/" | cut -c1-16
}

# 配置
VNC_PASSWORD=$(generate_password)
INSTALL_DIR="$HOME/chatgpt-web-proxy"

# 创建安装目录
echo "创建安装目录: $INSTALL_DIR"
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

# 创建docker-compose.yml
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  chatgpt-proxy:
    image: ubuntu:22.04
    container_name: chatgpt-web-proxy
    ports:
      - "6080:6080"
    volumes:
      - ./data/chrome-profile:/home/chrome/.config/google-chrome
      - ./data/downloads:/home/chrome/Downloads
    environment:
      - VNC_PASSWORD=${VNC_PASSWORD:-chatgpt123}
      - SCREEN_WIDTH=1920
      - SCREEN_HEIGHT=1080
      - SCREEN_DEPTH=24
    restart: unless-stopped
    shm_size: '2gb'
    command: >
      bash -c "
        export DEBIAN_FRONTEND=noninteractive &&
        apt-get update &&
        apt-get install -y locales sudo curl wget gnupg2 xvfb x11vnc novnc websockify supervisor fluxbox xterm fonts-wqy-zenhei fonts-noto-cjk &&
        locale-gen en_US.UTF-8 &&
        wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /usr/share/keyrings/google-archive-keyring.gpg &&
        echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/google-archive-keyring.gpg] http://dl.google.com/linux/chrome/deb/ stable main' > /etc/apt/sources.list.d/google-chrome.list &&
        apt-get update &&
        apt-get install -y google-chrome-stable &&
        useradd -m -s /bin/bash chrome &&
        echo 'chrome ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers &&
        mkdir -p /home/chrome/.config/google-chrome /home/chrome/Downloads &&
        chown -R chrome:chrome /home/chrome &&
        cat > /etc/supervisor/conf.d/supervisord.conf << SUPEREOF
[supervisord]
nodaemon=true

[program:xvfb]
command=Xvfb :1 -screen 0 1920x1080x24 -ac +extension GLX +render -noreset
autorestart=true
priority=100

[program:fluxbox]
command=fluxbox
environment=DISPLAY=\":1\"
autorestart=true
priority=200

[program:x11vnc]
command=x11vnc -display :1 -forever -shared -rfbport 5900 -passwd ${VNC_PASSWORD}
autorestart=true
priority=300

[program:novnc]
command=/usr/share/novnc/utils/novnc_proxy --vnc localhost:5900 --listen 6080
autorestart=true
priority=400

[program:chrome]
command=google-chrome --no-sandbox --disable-gpu --start-maximized --user-data-dir=/home/chrome/.config/google-chrome --disable-dev-shm-usage --no-first-run --disable-features=TranslateUI --disable-extensions --window-size=1920,1080 https://chatgpt.com
user=chrome
environment=DISPLAY=\":1\"
autorestart=true
priority=500
SUPEREOF
        exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
      "
EOF

# 创建.env文件
cat > .env << EOF
VNC_PASSWORD=$VNC_PASSWORD
EOF

# 创建数据目录
mkdir -p data/chrome-profile data/downloads

echo ""
echo "================================"
echo "  部署配置完成！"
echo "================================"
echo ""
echo "VNC密码: $VNC_PASSWORD"
echo ""
echo "启动服务..."
echo "首次启动需要下载依赖，可能需要5-10分钟"
echo ""

# 启动服务
docker compose up -d

# 获取服务器IP
SERVER_IP=$(curl -s --connect-timeout 5 ifconfig.me 2>/dev/null || \
            curl -s --connect-timeout 5 ipinfo.io/ip 2>/dev/null || \
            hostname -I | awk '{print $1}')

echo ""
echo "================================"
echo "  部署完成！"
echo "================================"
echo ""
echo "访问地址: http://$SERVER_IP:6080/vnc.html"
echo "VNC密码: $VNC_PASSWORD"
echo ""
echo "请在远程桌面中登录ChatGPT账号"
echo ""

# 保存部署信息
cat > deploy-info.txt << EOF
部署时间: $(date)
访问地址: http://$SERVER_IP:6080/vnc.html
VNC密码: $VNC_PASSWORD
安装目录: $INSTALL_DIR
EOF

echo "部署信息已保存到: $INSTALL_DIR/deploy-info.txt"
