#!/usr/bin/env bash
# 在 docker-android 容器里安装 mitmproxy 系统 CA 并设置全局代理
set -euo pipefail
C=android-container
HASH=$(openssl x509 -inform PEM -subject_hash_old -in /tmp/mitm/mitmproxy-ca-cert.pem | head -1)

echo "[mitm] push CA into container"
docker cp /tmp/mitm/mitmproxy-ca-cert.pem "$C:/tmp/mitmproxy-ca.pem"
docker exec "$C" sudo mkdir -p /system/etc/security/cacerts
docker exec "$C" sudo cp /tmp/mitmproxy-ca.pem "/system/etc/security/cacerts/${HASH}.0"
docker exec "$C" sudo chmod 644 "/system/etc/security/cacerts/${HASH}.0"
# Android 14+ 可加 conscrypt apex；Android 11 只需 /system
docker exec "$C" bash -lc 'adb shell settings put global http_proxy 10.0.2.2:8080 || true'
docker exec "$C" bash -lc 'adb shell settings put global device_provisioned 1 || true'
docker exec "$C" bash -lc 'adb shell settings put secure user_setup_complete 1 || true'
docker exec "$C" bash -lc 'adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE || true'
echo "[mitm] CA + proxy configured, hash=$HASH"
