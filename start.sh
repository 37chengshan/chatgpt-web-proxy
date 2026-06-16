#!/bin/bash
set -e

# 设置VNC密码
if [ -n "$VNC_PASSWORD" ]; then
    echo "VNC密码已设置"
else
    export VNC_PASSWORD="chatgpt123"
    echo "使用默认VNC密码: chatgpt123"
fi

# 确保目录权限正确
chown -R chrome:chrome /home/chrome

echo "================================"
echo "  ChatGPT 网页代理服务启动中..."
echo "================================"
echo ""
echo "  访问地址: http://YOUR_SERVER_IP:6080/vnc.html"
echo "  VNC密码: $VNC_PASSWORD"
echo ""
echo "  首次使用请在浏览器中登录ChatGPT账号"
echo "  登录后会自动保存状态，下次无需重新登录"
echo ""
echo "================================"

# 启动supervisor
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
