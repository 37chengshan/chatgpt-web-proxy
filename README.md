# ChatGPT 网页代理

在国内稳定快速使用ChatGPT网页版的自托管方案。

## 方案原理

在国外服务器上运行一个Docker容器，里面包含：
- Chrome浏览器（自动打开ChatGPT）
- VNC远程桌面服务
- noVNC（网页版VNC客户端）

你通过网页访问服务器上的Chrome，直接操作ChatGPT网页版。

## 优势

- ✅ **完全使用ChatGPT网页版**，不是API封装
- ✅ **支持登录ChatGPT账号**，登录状态持久化
- ✅ **无需API Key**，使用网页版的所有功能
- ✅ **Docker一键部署**，5分钟搞定
- ✅ **支持GPT-4、GPTs、插件**等所有网页版功能

## 前置要求

- 一台国外服务器（推荐2核4G内存以上）
- 服务器安装了Docker和Docker Compose
- 服务器地区推荐：美国、日本、新加坡、香港

## 快速部署

### 1. 克隆项目

```bash
git clone <your-repo-url> chatgpt-web-proxy
cd chatgpt-web-proxy
```

### 2. 配置环境（可选）

创建 `.env` 文件设置VNC密码：

```bash
echo "VNC_PASSWORD=your_secure_password" > .env
```

### 3. 启动服务

```bash
docker-compose up -d
```

### 4. 访问

打开浏览器访问：`http://YOUR_SERVER_IP:6080/vnc.html`

输入VNC密码（默认：chatgpt123），即可看到远程桌面。

### 5. 登录ChatGPT

在远程桌面中，Chrome浏览器会自动打开ChatGPT网页。登录你的ChatGPT账号即可。

## 首次登录流程

1. 打开 `http://YOUR_SERVER_IP:6080/vnc.html`
2. 输入VNC密码
3. 在远程桌面中看到Chrome浏览器
4. 点击或导航到 `https://chatgpt.com`
5. 登录你的ChatGPT账号（邮箱密码或Google/Microsoft登录）
6. 登录成功后，Chrome会保存登录状态
7. 下次启动容器时会自动保持登录

## 常用命令

```bash
# 启动服务
docker-compose up -d

# 查看日志
docker-compose logs -f

# 停止服务
docker-compose down

# 重启服务
docker-compose restart

# 重新构建（更新后）
docker-compose up -d --build
```

## 数据持久化

- `./data/chrome-profile/` - Chrome配置和登录状态
- `./data/downloads/` - 下载的文件

这些目录会持久化保存，即使容器重建也不会丢失。

## 安全建议

1. **修改默认密码**：部署后立即修改VNC密码
2. **使用HTTPS**：配置Nginx反向代理 + SSL证书
3. **限制访问IP**：在防火墙中只允许你的IP访问6080端口
4. **定期更新**：定期更新Docker镜像和依赖

## Nginx反向代理配置（可选，支持HTTPS）

```nginx
server {
    listen 443 ssl;
    server_name your-domain.com;

    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;

    location / {
        proxy_pass http://localhost:6080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 86400;
    }
}
```

## 故障排除

### Chrome无法启动
```bash
# 检查日志
docker-compose logs chatgpt-proxy

# 进入容器调试
docker-compose exec chatgpt-proxy bash
```

### VNC连接失败
```bash
# 检查端口是否开放
netstat -tlnp | grep 6080
netstat -tlnp | grep 5900

# 检查防火墙
iptables -L -n
```

### ChatGPT访问慢
- 确保服务器地区选择正确（美国、日本、新加坡）
- 检查服务器网络带宽
- 考虑使用CDN加速

## 技术栈

- Ubuntu 22.04
- Google Chrome
- Xvfb (虚拟显示)
- x11vnc (VNC服务器)
- noVNC (网页VNC客户端)
- Fluxbox (轻量级窗口管理器)
- Supervisor (进程管理)

## License

MIT
