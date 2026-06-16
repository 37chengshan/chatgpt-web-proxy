# 完整部署指南

## 第一步：购买国外服务器

### 推荐配置

| 项目 | 最低要求 | 推荐配置 |
|------|----------|----------|
| CPU | 2核 | 2核+ |
| 内存 | 2GB | 4GB |
| 硬盘 | 20GB | 40GB SSD |
| 带宽 | 1Mbps | 5Mbps+ |
| 系统 | Ubuntu 22.04 | Ubuntu 22.04 |

### 推荐服务器提供商

#### 1. 搬瓦工 (BandwagonHost)
- 网址: https://bandwagonhost.com
- 推荐: CN2 GIA线路，速度快
- 价格: ~$50/年
- 地区: 洛杉矶、日本

#### 2. Vultr
- 网址: https://vultr.com
- 推荐: 按小时计费，灵活
- 价格: $6/月起
- 地区: 东京、新加坡、硅谷

#### 3. DigitalOcean
- 网址: https://digitalocean.com
- 推荐: 简单易用
- 价格: $6/月起
- 地区: 新加坡、旧金山

#### 4. AWS Lightsail
- 网址: https://aws.amazon.com/lightsail
- 推荐: 稳定可靠
- 价格: $5/月起
- 地区: 东京、首尔、新加坡

#### 5. 腾讯云轻量应用服务器
- 网址: https://cloud.tencent.com/product/lighthouse
- 推荐: 国内访问快
- 价格: ~30元/月起
- 地区: 新加坡、硅谷、东京

### 选择建议

- **追求速度**: 选择日本、新加坡、香港地区
- **追求稳定**: 选择AWS、腾讯云等大厂
- **追求性价比**: 选择Vultr、搬瓦工

---

## 第二步：连接服务器

### Windows用户

1. 下载 [MobaXterm](https://mobaxterm.mobatek.net/) 或 [PuTTY](https://www.putty.org/)
2. 新建SSH连接
   - 主机: 你的服务器IP
   - 端口: 22
   - 用户名: root
   - 密码: 购买时设置的密码

### Mac/Linux用户

打开终端，运行：
```bash
ssh root@你的服务器IP
```

---

## 第三步：部署ChatGPT代理

### 方式一：一键部署（推荐）

```bash
# 1. 更新系统
apt update && apt upgrade -y

# 2. 安装git
apt install -y git

# 3. 克隆项目
git clone https://github.com/yourusername/chatgpt-web-proxy.git
cd chatgpt-web-proxy

# 4. 运行部署脚本
chmod +x deploy.sh
sudo bash deploy.sh
```

### 方式二：手动部署

```bash
# 1. 安装Docker
curl -fsSL https://get.docker.com | sh

# 2. 启动Docker
systemctl start docker
systemctl enable docker

# 3. 克隆项目
git clone https://github.com/yourusername/chatgpt-web-proxy.git
cd chatgpt-web-proxy

# 4. 创建数据目录
mkdir -p data/chrome-profile data/downloads

# 5. 设置密码（可选，不设置则使用默认密码chatgpt123）
echo "VNC_PASSWORD=你的密码" > .env

# 6. 构建并启动
docker compose up -d --build

# 7. 查看日志
docker compose logs -f
```

---

## 第四步：配置防火墙

### 阿里云/腾讯云/AWS

在云控制台的安全组中添加规则：

| 端口 | 协议 | 来源 | 说明 |
|------|------|------|------|
| 6080 | TCP | 0.0.0.0/0 | noVNC网页访问 |
| 5900 | TCP | 你的IP/32 | VNC直接连接（可选） |
| 22 | TCP | 你的IP/32 | SSH连接 |

**安全建议**: 5900端口只对你的IP开放

### 服务器本地防火墙

```bash
# Ubuntu/Debian
ufw allow 6080/tcp
ufw allow 22/tcp
ufw enable

# CentOS/RHEL
firewall-cmd --permanent --add-port=6080/tcp
firewall-cmd --permanent --add-port=22/tcp
firewall-cmd --reload
```

---

## 第五步：访问和使用

### 1. 打开浏览器

访问: `http://你的服务器IP:6080/vnc.html`

### 2. 输入密码

输入VNC密码（默认: chatgpt123，或你在.env中设置的密码）

### 3. 登录ChatGPT

在远程桌面中：
1. Chrome浏览器会自动打开
2. 访问 https://chatgpt.com
3. 登录你的ChatGPT账号
4. 登录成功后会自动保存状态

### 4. 开始使用

现在你可以在国内通过这个网页直接使用ChatGPT了！

---

## 第六步：优化体验

### 1. 配置域名和HTTPS（推荐）

购买域名后，配置Nginx反向代理：

```bash
# 安装Nginx
apt install -y nginx

# 安装Certbot
apt install -y certbot python3-certbot-nginx

# 配置Nginx
cat > /etc/nginx/sites-available/chatgpt << 'EOF'
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:6080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_read_timeout 86400;
    }
}
EOF

# 启用配置
ln -s /etc/nginx/sites-available/chatgpt /etc/nginx/sites-enabled/
nginx -t
systemctl restart nginx

# 申请SSL证书
certbot --nginx -d your-domain.com
```

### 2. 优化Chrome性能

编辑 `supervisord.conf`，在Chrome命令行添加：
```
--disable-features=TranslateUI
--disable-extensions
--disable-background-networking
--disable-sync
--metrics-recording-only
```

### 3. 设置自动重启

```bash
# 创建systemd服务
cat > /etc/systemd/system/chatgpt-proxy.service << 'EOF'
[Unit]
Description=ChatGPT Web Proxy
After=docker.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/path/to/chatgpt-web-proxy
ExecStart=/usr/bin/docker compose up -d
ExecStop=/usr/bin/docker compose down

[Install]
WantedBy=multi-user.target
EOF

# 启用服务
systemctl daemon-reload
systemctl enable chatgpt-proxy
```

---

## 常见问题

### Q1: 无法访问6080端口

**检查步骤**:
1. 确认容器正在运行: `docker ps`
2. 确认端口已监听: `netstat -tlnp | grep 6080`
3. 检查防火墙: `ufw status` 或 `iptables -L`
4. 检查云控制台安全组

### Q2: Chrome启动失败

**解决方法**:
```bash
# 查看日志
docker compose logs

# 进入容器调试
docker compose exec chatgpt-proxy bash

# 增加共享内存
# 编辑docker-compose.yml，增加:
# shm_size: '4gb'
```

### Q3: ChatGPT登录后掉线

**原因**: Chrome配置没有持久化

**解决方法**: 确认 `data/chrome-profile` 目录存在且有写入权限

### Q4: 访问速度慢

**优化方法**:
1. 选择离你更近的服务器地区
2. 升级服务器带宽
3. 配置CDN加速
4. 使用压缩传输

---

## 安全建议

1. **修改默认密码**: 立即修改VNC密码
2. **使用HTTPS**: 配置SSL证书
3. **限制访问IP**: 只允许你的IP访问
4. **定期更新**: 更新系统和Docker镜像
5. **备份配置**: 定期备份 `data/` 目录
6. **监控日志**: 定期查看异常日志

---

## 维护命令

```bash
# 查看容器状态
docker ps

# 查看日志
docker compose logs -f

# 重启服务
docker compose restart

# 停止服务
docker compose down

# 更新镜像
docker compose pull
docker compose up -d

# 备份数据
tar -czf backup-$(date +%Y%m%d).tar.gz data/

# 恢复数据
tar -xzf backup-20240101.tar.gz
```
