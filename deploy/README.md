# Briefy 服务器部署

## 首次服务器准备

在服务器上执行一次：

```bash
# 1. 安装 uv（若未安装）
curl -LsSf https://astral.sh/uv/install.sh | sh

# 2. 创建应用目录
sudo mkdir -p /opt/briefy
sudo chown "$USER" /opt/briefy

# 3. 在服务器上创建 /opt/briefy/.env（从本机 .env.example 复制后修改）
# 本机执行：scp .env.example briefy-server:/opt/briefy/.env
# 然后 ssh briefy 编辑 /opt/briefy/.env

# 4. 安装 systemd 服务
sudo cp /opt/briefy/deploy/briefy.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable briefy
```

若应用目录不用 `/opt/briefy`，请修改 `deploy/briefy.service` 中的 `WorkingDirectory`、`EnvironmentFile`、`ExecStart` 里的路径，以及本机部署时环境变量 `REMOTE_APP_DIR`。

## 日常部署

在本机项目根目录执行：

```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh          # 使用默认 SSH 主机 briefy-server
./scripts/deploy.sh myhost   # 指定其他 SSH 主机
```

会同步代码、在服务器执行 `uv sync` 并重启 `briefy` 服务。

## 查看日志

在服务器上：

```bash
# 最近 50 行
sudo journalctl -u briefy.service -n 50

# 实时跟踪
sudo journalctl -u briefy.service -f
```
