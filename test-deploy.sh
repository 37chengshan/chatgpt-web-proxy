#!/bin/bash

# ChatGPT 网页代理 - 部署验证脚本
# 在服务器上运行此脚本验证部署是否成功

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "================================"
echo "  ChatGPT 网页代理 - 部署验证"
echo "================================"
echo ""

# 检查Docker
echo -n "检查Docker... "
if command -v docker &> /dev/null; then
    echo -e "${GREEN}✓ 已安装: $(docker --version | head -1)${NC}"
else
    echo -e "${RED}✗ 未安装${NC}"
    exit 1
fi

# 检查Docker Compose
echo -n "检查Docker Compose... "
if docker compose version &> /dev/null; then
    echo -e "${GREEN}✓ 已安装: $(docker compose version)${NC}"
elif command -v docker-compose &> /dev/null; then
    echo -e "${GREEN}✓ 已安装: $(docker-compose --version)${NC}"
else
    echo -e "${RED}✗ 未安装${NC}"
    exit 1
fi

# 检查容器状态
echo -n "检查容器状态... "
if docker ps | grep -q chatgpt-web-proxy; then
    echo -e "${GREEN}✓ 运行中${NC}"
else
    echo -e "${YELLOW}! 未运行，尝试启动...${NC}"
    docker compose up -d
    sleep 5
fi

# 检查端口
echo -n "检查端口6080... "
if netstat -tlnp 2>/dev/null | grep -q ":6080" || ss -tlnp | grep -q ":6080"; then
    echo -e "${GREEN}✓ 已监听${NC}"
else
    echo -e "${RED}✗ 未监听${NC}"
    echo "查看日志: docker compose logs"
    exit 1
fi

# 获取服务器IP
SERVER_IP=$(curl -s --connect-timeout 5 ifconfig.me 2>/dev/null || \
            curl -s --connect-timeout 5 ipinfo.io/ip 2>/dev/null || \
            hostname -I | awk '{print $1}')

echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}  部署验证通过！${NC}"
echo -e "${GREEN}================================${NC}"
echo ""
echo -e "访问地址: ${YELLOW}http://$SERVER_IP:6080/vnc.html${NC}"
echo ""

# 读取VNC密码
if [ -f .env ]; then
    VNC_PASSWORD=$(grep VNC_PASSWORD .env | cut -d'=' -f2)
    echo -e "VNC密码: ${YELLOW}$VNC_PASSWORD${NC}"
else
    echo -e "VNC密码: ${YELLOW}chatgpt123${NC}（默认）"
fi

echo ""
echo "如果无法访问，请检查："
echo "  1. 防火墙是否开放6080端口"
echo "  2. 云服务商安全组是否允许6080端口"
echo "  3. 运行 'docker compose logs' 查看日志"
