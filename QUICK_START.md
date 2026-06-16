# 快速开始

## 最简部署（3步搞定）

### 第1步：连接服务器

```bash
ssh root@你的服务器IP
```

### 第2步：下载并运行部署脚本

```bash
# 下载项目
git clone https://github.com/yourusername/chatgpt-web-proxy.git
cd chatgpt-web-proxy

# 运行快速部署
chmod +x quick-deploy.sh
bash quick-deploy.sh
```

### 第3步：访问使用

脚本会显示访问地址和密码，浏览器打开即可。

---

## 一行命令部署（最最简）

如果你已经有Docker环境，可以直接运行：

```bash
curl -fsSL https://raw.githubusercontent.com/yourusername/chatgpt-web-proxy/main/quick-deploy.sh | bash
```

---

## 部署后首次使用

1. 打开浏览器访问 `http://服务器IP:6080/vnc.html`
2. 输入VNC密码
3. 在远程桌面中看到Chrome浏览器
4. Chrome会自动打开ChatGPT网页
5. 登录你的ChatGPT账号
6. 开始使用！

**重要**: 登录后Chrome会自动保存状态，下次启动容器无需重新登录。

---

## 常用命令

```bash
# 查看服务状态
docker ps

# 查看日志
docker compose logs -f

# 重启服务
docker compose restart

# 停止服务
docker compose down

# 启动服务
docker compose up -d
```

---

## 遇到问题？

1. **无法访问**: 检查防火墙是否开放6080端口
2. **Chrome启动失败**: 运行 `docker compose logs` 查看错误
3. **速度慢**: 选择离你更近的服务器地区

详见 [DEPLOY_GUIDE.md](DEPLOY_GUIDE.md)
