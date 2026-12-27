#!/usr/bin/env bash
set -uo pipefail
C=android-container
UA="Mozilla/5.0 (Linux; Android 11; V2049A) AppleWebKit/537.36 Chrome/120.0 Mobile Safari/537.36"

STORE_URL=$(curl -sI --max-time 15 -A "Mozilla/5.0" "https://m.downxia.com/downm/229539/" -e "https://m.downxia.com/downinfo/229539.html" | grep -i '^location:' | tr -d '\r' | awk '{print $2}')
WALLET_LOC=$(curl -sI --max-time 20 -A "$UA" "https://appstore.vivo.com.cn/appinfo/downloadApkFile-h5appstore?id=2444909" | grep -i '^location:' | tr -d '\r' | awk '{print $2}')
WALLET_URL=${WALLET_LOC/http:\/\//https:\/\/}

echo "[vivo] downloading appstore from $STORE_URL"
timeout 220 curl -fsSL --retry 2 -A "$UA" "$STORE_URL" -o /tmp/vivo-appstore.apk || echo "[warn] store dl failed"
echo "[vivo] downloading wallet"
timeout 120 curl -fsSL --retry 2 -A "$UA" -e "https://appstore.vivo.com.cn/" "$WALLET_URL" -o /tmp/vivo-wallet.apk || echo "[warn] wallet dl failed"
ls -lh /tmp/vivo-*.apk 2>/dev/null || true

docker cp /tmp/vivo-appstore.apk "$C:/tmp/vivo-appstore.apk" 2>/dev/null || true
docker cp /tmp/vivo-wallet.apk "$C:/tmp/vivo-wallet.apk" 2>/dev/null || true
echo "[vivo] adb install results:"
docker exec "$C" bash -lc 'adb install -r /tmp/vivo-appstore.apk' 2>&1 || true
docker exec "$C" bash -lc 'adb install -r /tmp/vivo-wallet.apk' 2>&1 || true
echo "[vivo] installed vivo packages:"
docker exec "$C" bash -lc 'adb shell pm list packages | grep -i vivo' || true
echo "[vivo] ABI support:"
docker exec -u 0 "$C" sh -c 'getprop ro.product.cpu.abilist' || true
