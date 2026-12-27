#!/usr/bin/env bash
set -euo pipefail
C=android-container
UA="Mozilla/5.0 (Linux; Android 11; V2049A) AppleWebKit/537.36 Chrome/120.0 Mobile Safari/537.36"

echo "[vivo] 下载 vivo 钱包官方 APK"
LOC=$(curl -sI --max-time 30 -A "$UA" "https://appstore.vivo.com.cn/appinfo/downloadApkFile-h5appstore?id=2444909" | grep -i '^location:' | tr -d '\r' | awk '{print $2}')
LOC_HTTPS=${LOC/http:\/\//https:\/\/}
curl -fsSL --retry 3 --max-time 300 -A "$UA" -e "https://appstore.vivo.com.cn/" "$LOC_HTTPS" -o /tmp/vivo-wallet.apk
ls -lh /tmp/vivo-wallet.apk

echo "[vivo] 下载 vivo 应用商店 APK"
curl -fsSL --retry 3 --max-time 300 -A "$UA" "https://dx.downxia.com/down/apk/vivoyyshangdian.apk?uskey=aa27dc136575fde1ab84a46a00694e95&time=1798371900" -o /tmp/vivo-appstore.apk
ls -lh /tmp/vivo-appstore.apk

echo "[vivo] 安装到云手机"
docker cp /tmp/vivo-appstore.apk "$C:/tmp/vivo-appstore.apk"
docker cp /tmp/vivo-wallet.apk "$C:/tmp/vivo-wallet.apk"
docker exec "$C" bash -lc 'adb install -r /tmp/vivo-appstore.apk' || echo "[warn] appstore install failed"
docker exec "$C" bash -lc 'adb install -r /tmp/vivo-wallet.apk' || echo "[warn] wallet install failed"

echo "[vivo] 已安装的应用："
docker exec "$C" bash -lc 'adb shell pm list packages | grep -i vivo' || true
