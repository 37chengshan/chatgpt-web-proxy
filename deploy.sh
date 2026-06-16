#!/bin/bash

# ChatGPT 网页代理 - 快速部署脚本
# 适用于 Ubuntu/Debian 系统

set -e

echo "================================"
echo "  ChatGPT 网页代理 - 部署脚本"
echo "================================"
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 检测是否为root用户
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}请使用root用户运行此脚本${NC}"
    echo "运行: sudo bash deploy.sh"
    exit 1
fi

# 检测操作系统
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
    VERSION=$VERSION_ID
else
    echo -e "${RED}无法检测操作系统${NC}"
    exit 1
fi

echo -e "${GREEN}检测到系统: $OS $VERSION${NC}"

# 安装Docker
install_docker() {
    echo ""
    echo -e "${YELLOW}正在安装Docker...${NC}"

    if command -v docker &> /dev/null; then
        echo -e "${GREEN}Docker已安装: $(docker --version)${NC}"
    else
        # 更新包索引
        apt-get update

        # 安装依赖
        apt-get install -y \
            ca-certificates \
            curl \
            gnupg \
            lsb-release

        # 添加Docker官方GPG密钥
        mkdir -p /etc/apt/keyrings
        curl -fsSL https://download.docker.com/linux/$OS/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

        # 设置仓库
        echo \
            "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$OS \
            $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

        # 安装Docker Engine
        apt-get update
        apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

        # 启动Docker
        systemctl start docker
        systemctl enable docker

        echo -e "${GREEN}Docker安装完成${NC}"
    fi
}

# 安装Docker Compose
install_docker_compose() {
    echo ""
    echo -e "${YELLOW}正在检查Docker Compose...${NC}"

    if docker compose version &> /dev/null; then
        echo -e "${GREEN}Docker Compose已安装: $(docker compose version)${NC}"
    elif command -v docker-compose &> /dev/null; then
        echo -e "${GREEN}Docker Compose已安装: $(docker-compose --version)${NC}"
    else
        echo -e "${YELLOW}安装Docker Compose插件...${NC}"
        apt-get install -y docker-compose-plugin
        echo -e "${GREEN}Docker Compose安装完成${NC}"
    fi
}

# 配置防火墙
setup_firewall() {
    echo ""
    echo -e "${YELLOW}配置防火墙...${NC}"

    if command -v ufw &> /dev/null; then
        ufw allow 6080/tcp comment "ChatGPT Web Proxy - noVNC"
        ufw allow 5900/tcp comment "ChatGPT Web Proxy - VNC"
        echo -e "${GREEN}防火墙规则已添加${NC}"
    elif command -v firewall-cmd &> /dev/null; then
        firewall-cmd --permanent --add-port=6080/tcp
        firewall-cmd --permanent --add-port=5900/tcp
        firewall-cmd --reload
        echo -e "${GREEN}防火墙规则已添加${NC}"
    else
        echo -e "${YELLOW}未检测到防火墙，请手动开放6080和5900端口${NC}"
    fi
}

# 生成随机密码
generate_password() {
    openssl rand -base64 12 | tr -d "=+/" | cut -c1-16
}

# 主流程
main() {
    echo ""
    echo "此脚本将自动完成以下操作："
    echo "  1. 安装Docker和Docker Compose"
    echo "  2. 配置防火墙"
    echo "  3. 构建并启动ChatGPT网页代理服务"
    echo ""

    read -p "是否继续？(y/n): " -n 1 -r
    echo ""

    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "已取消"
        exit 0
    fi

    # 安装依赖
    install_docker
    install_docker_compose

    # 配置防火墙
    setup_firewall

    # 生成VNC密码
    VNC_PASSWORD=$(generate_password)

    # 创建数据目录
    mkdir -p data/chrome-profile data/downloads

    # 创建.env文件
    cat > .env << EOF
VNC_PASSWORD=$VNC_PASSWORD
SCREEN_WIDTH=1920
SCREEN_HEIGHT=1080
SCREEN_DEPTH=24
EOF

    echo ""
    echo -e "${GREEN}================================${NC}"
    echo -e "${GREEN}  配置完成！${NC}"
    echo -e "${GREEN}================================${NC}"
    echo ""
    echo -e "VNC密码: ${YELLOW}$VNC_PASSWORD${NC}"
    echo ""
    echo "请记住此密码，访问时需要使用"
    echo ""

    # 启动服务
    read -p "现在启动服务？(y/n): " -n 1 -r
    echo ""

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo ""
        echo -e "${YELLOW}正在构建和启动服务...${NC}"
        echo "首次构建可能需要5-10分钟，请耐心等待"
        echo ""

        docker compose up -d --build

        echo ""
        echo -e "${GREEN}================================${NC}"
        echo -e "${GREEN}  服务启动成功！${NC}"
        echo -e "${GREEN}================================${NC}"
        echo ""

        # 获取服务器IP
        SERVER_IP=$(curl -s ifconfig.me 2>/dev/null || hostname -I | awk '{print $1}')

        echo -e "访问地址: ${YELLOW}http://$SERVER_IP:6080/vnc.html${NC}"
        echo -e "VNC密码: ${YELLOW}$VNC_PASSWORD${NC}"
        echo ""
        echo "首次使用请在远程桌面中登录ChatGPT账号"
        echo "登录后会自动保存状态，下次无需重新登录"
        echo ""
        echo "常用命令："
        echo "  查看日志: docker compose logs -f"
        echo "  停止服务: docker compose down"
        echo "  重启服务: docker compose restart"
        echo ""
    fi
}

# 运行主流程
main
