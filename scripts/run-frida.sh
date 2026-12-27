#!/usr/bin/env bash
set -uo pipefail
C=android-container
BASE="https://github.com/z193274796-cloud/vivo-capture-work/releases/download/apk-assets"
curl -fsSL "$BASE/frida-server-x86_64" -o /tmp/frida-server
curl -fsSL "$BASE/vivo-wallet-5.4.7.65.apk" -o /tmp/vw.apk
docker exec -u 0 "$C" mkdir -p /data/local/tmp
docker cp /tmp/frida-server "$C:/data/local/tmp/frida"
docker cp /tmp/vw.apk "$C:/tmp/vw.apk"
docker exec -u 0 "$C" chmod 755 /data/local/tmp/frida
docker exec "$C" adb install -r /tmp/vw.apk
docker exec -d -u 0 "$C" /data/local/tmp/frida -D
sleep 3
python3 -m pip install -q frida
python3 /tmp/frida_spawn.py
docker exec "$C" adb shell dumpsys activity activities | grep mResumedActivity | head -2
docker exec "$C" adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
docker exec "$C" adb shell cat /sdcard/ui.xml | tr '>' '\n' | grep -o 'text="[^"]*"' | sort -u | head -100
