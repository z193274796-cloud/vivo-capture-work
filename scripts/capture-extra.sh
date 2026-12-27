#!/usr/bin/env bash
set -uo pipefail
C=android-container
HASH=$(openssl x509 -inform PEM -subject_hash_old -in /tmp/mitm/mitmproxy-ca-cert.pem | head -1)

echo "[mitm] push CA into container as root"
docker cp /tmp/mitm/mitmproxy-ca-cert.pem "$C:/tmp/mitmproxy-ca.pem"
docker exec -u 0 "$C" sh -c "mkdir -p /system/etc/security/cacerts && cp /tmp/mitmproxy-ca.pem /system/etc/security/cacerts/${HASH}.0 && chmod 644 /system/etc/security/cacerts/${HASH}.0"
docker exec -u 0 "$C" sh -c "cp /tmp/mitmproxy-ca.pem /apex/com.android.conscrypt/cacerts/${HASH}.0 2>/dev/null || true; chmod 644 /apex/com.android.conscrypt/cacerts/${HASH}.0 2>/dev/null || true"
# 清除代理，保证应用商店联网；需要抓包时由外部 adb 开启
docker exec "$C" bash -lc 'adb shell settings put global http_proxy :0 || true'
docker exec "$C" bash -lc 'adb shell settings put global device_provisioned 1 || true'
docker exec "$C" bash -lc 'adb shell settings put secure user_setup_complete 1 || true'
# 开启容器 adb TCP 监听，便于宿主通过隧道连接
docker exec -u 0 "$C" sh -c 'adb tcpip 5555 || true'
echo "[mitm] CA installed, proxy OFF, adb tcpip 5555 enabled, hash=$HASH"
