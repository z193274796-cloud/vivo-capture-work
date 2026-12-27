#!/usr/bin/env bash
set -uo pipefail
C=android-container
BASE="https://github.com/z193274796-cloud/vivo-capture-work/releases/download/apk-assets"

echo "[vivo] download APKs from GitHub Release CDN"
timeout 120 curl -fsSL "$BASE/vivo-appstore-10.6.21.0.apk" -o /tmp/vivo-appstore.apk || echo "[warn] store dl failed"
timeout 120 curl -fsSL "$BASE/vivo-wallet-5.4.1.1.apk" -o /tmp/vivo-wallet.apk || echo "[warn] wallet dl failed"
ls -lh /tmp/vivo-*.apk 2>/dev/null || true

docker cp /tmp/vivo-appstore.apk "$C:/tmp/vivo-appstore.apk" 2>/dev/null || true
docker cp /tmp/vivo-wallet.apk "$C:/tmp/vivo-wallet.apk" 2>/dev/null || true
echo "[vivo] adb install:"
docker exec "$C" bash -lc 'adb install -r /tmp/vivo-appstore.apk' 2>&1 || true
docker exec "$C" bash -lc 'adb install -r /tmp/vivo-wallet.apk' 2>&1 || true
echo "[vivo] installed packages:"
docker exec "$C" bash -lc 'adb shell pm list packages | grep -i -E "vivo|bbk"' || true
echo "[vivo] wallet version:"
docker exec -u 0 "$C" sh -c 'dumpsys package com.vivo.wallet | grep versionName' 2>/dev/null || true
