#!/usr/bin/env bash
set -uo pipefail
C=android-container
UA="Mozilla/5.0 (Linux; Android 11; V2049A) AppleWebKit/537.36 Chrome/120.0 Mobile Safari/537.36"

echo "[vivo] 下载 vivo 钱包官方 APK (timeout 90s)"
LOC=$(curl -sI --max-time 20 -A "$UA" "https://appstore.vivo.com.cn/appinfo/downloadApkFile-h5appstore?id=2444909" | grep -i '^location:' | tr -d '\r' | awk '{print $2}')
LOC_HTTPS=${LOC/http:\/\//https:\/\/}
timeout 90 curl -fsSL -A "$UA" -e "https://appstore.vivo.com.cn/" "$LOC_HTTPS" -o /tmp/vivo-wallet.apk || echo "[warn] wallet download failed"
ls -lh /tmp/vivo-wallet.apk 2>/dev/null || true

echo "[vivo] 检查容器 ARM 转译支持"
docker exec -u 0 "$C" sh -c 'ls /system/lib64 | grep -i -E "houdini|ndk_translation|arm" | head; getprop ro.product.cpu.abilist' || true

echo "[vivo] 安装钱包 APK"
if [ -s /tmp/vivo-wallet.apk ]; then
  docker cp /tmp/vivo-wallet.apk "$C:/tmp/vivo-wallet.apk"
  docker exec "$C" bash -lc 'adb install -r /tmp/vivo-wallet.apk' || true
fi
echo "[vivo] 已安装 vivo 包："
docker exec "$C" bash -lc 'adb shell pm list packages | grep -i vivo' || true
