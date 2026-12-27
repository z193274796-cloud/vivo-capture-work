#!/usr/bin/env bash
set -uo pipefail
# 在宿主机上把容器 5555 端口映射出来，并用 cloudflared 暴露 tcp 隧道
# 先用 socat 或 docker port 转发：容器 5555 -> 宿主 15555
nohup socat TCP-LISTEN:15555,fork,reuseaddr TCP:127.0.0.1:5555 > /tmp/socat.log 2>&1 &
sleep 1
# cloudflared 只暴露 http；TCP 用 --url tcp://localhost:15555 需要 cloudflared tunnel 的 tcp 模式
nohup /tmp/cloudflared tunnel --url tcp://127.0.0.1:15555 --no-autoupdate --protocol http2 > /tmp/cf-adb.log 2>&1 &
sleep 10
HOST=$(grep -oE '[a-z0-9-]+\.trycloudflare\.com' /tmp/cf-adb.log | head -1 || true)
echo "ADB_HOST=$HOST"
echo "$HOST" > /tmp/adb-host
