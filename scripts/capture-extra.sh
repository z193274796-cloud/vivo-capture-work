#!/usr/bin/env bash
set -euo pipefail
C=android-container
HASH=$(openssl x509 -inform PEM -subject_hash_old -in /tmp/mitm/mitmproxy-ca-cert.pem | head -1)

echo "[mitm] push CA into container as root"
docker cp /tmp/mitm/mitmproxy-ca-cert.pem "$C:/tmp/mitmproxy-ca.pem"
docker exec -u 0 "$C" sh -c "mkdir -p /system/etc/security/cacerts && cp /tmp/mitmproxy-ca.pem /system/etc/security/cacerts/${HASH}.0 && chmod 644 /system/etc/security/cacerts/${HASH}.0"
# Android 14+ / Conscrypt APEX 目录也覆盖（Android 11 不存在则忽略）
docker exec -u 0 "$C" sh -c "cp /tmp/mitmproxy-ca.pem /apex/com.android.conscrypt/cacerts/${HASH}.0 2>/dev/null || true; chmod 644 /apex/com.android.conscrypt/cacerts/${HASH}.0 2>/dev/null || true"
docker exec "$C" bash -lc 'adb shell settings put global http_proxy 10.0.2.2:8080 || true'
docker exec "$C" bash -lc 'adb shell settings put global device_provisioned 1 || true'
docker exec "$C" bash -lc 'adb shell settings put secure user_setup_complete 1 || true'
echo "[mitm] CA + proxy configured, hash=$HASH"
