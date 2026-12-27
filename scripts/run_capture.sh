#!/usr/bin/env bash
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export DISPLAY=:99
export ANDROID_AVD_HOME="/tmp/avd"
export ANDROID_SDK_HOME="$HOME"

# start mitm + vnc
nohup mitmdump -w /tmp/cap/capture.flows --set confdir=/tmp/mitm --listen-host 0.0.0.0 --listen-port 8080 > /tmp/cap/mitm.log 2>&1 &
sleep 3
nohup Xvfb :99 -screen 0 1280x800x24 > /tmp/cap/xvfb.log 2>&1 &
sleep 2
DISPLAY=:99 nohup openbox > /tmp/cap/openbox.log 2>&1 &
DISPLAY=:99 nohup xterm > /tmp/cap/xterm.log 2>&1 &
nohup x11vnc -display :99 -forever -shared -passwd "$VNC_PASS" -listen 127.0.0.1 -rfbport 5900 > /tmp/cap/vnc.log 2>&1 &
nohup websockify --web /usr/share/novnc 6080 127.0.0.1:5900 > /tmp/cap/novnc.log 2>&1 &
nohup /tmp/cloudflared tunnel --url http://127.0.0.1:6080 > /tmp/cap/cf.log 2>&1 &

URL=""
for i in $(seq 1 20); do
  URL=$(grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' /tmp/cap/cf.log | head -n 1)
  [ -n "$URL" ] && break
  sleep 3
done

# write AVD config to force low res and default hw
ls -la ~/.android/avd/ || true
find / -name "config.ini" 2>/dev/null | grep avd || true

nohup "$ANDROID_HOME/emulator/emulator" -avd vivo -no-audio -no-boot-anim -gpu swiftshader_indirect -no-snapshot -no-snapshot-save -no-snapshot-load -verbose > /tmp/cap/emu.log 2>&1 &
EMU_PID=$!

BOOT="0"
for i in $(seq 1 40); do
  sleep 6
  if ! kill -0 "$EMU_PID" 2>/dev/null; then
    echo "EMULATOR PROCESS EXITED at check $i" > /tmp/diag.txt
    break
  fi
  B=$(timeout 8 adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r\n')
  echo "check $i alive, boot=$B"
  if [ "$B" = "1" ]; then BOOT="1"; break; fi
done

{
  echo "NOVNC_URL: $URL"
  echo "BOOT: $BOOT"
  echo "=== ADB DEVICES ==="
  adb devices -l 2>&1
  echo "=== EMU ERRORS ==="
  grep -i -E "error|fatal|critical|failed|cannot|kvm|segfault|abort|warning.*lib" /tmp/cap/emu.log | tail -n 50
  echo "=== EMU LAST 30 ==="
  tail -n 30 /tmp/cap/emu.log
cat /tmp/mitm/mitmproxy-ca-cert.pem > /dev/null
} > /tmp/status.txt
python3 scripts/post_issue.py /tmp/status.txt || true

if [ "$BOOT" != "1" ]; then
  exit 1
fi

timeout 20 adb shell settings put global device_provisioned 1 || true
timeout 20 adb shell settings put secure user_setup_complete 1 || true
CERT=/tmp/mitm/mitmproxy-ca-cert.pem
HASH=$(openssl x509 -inform PEM -subject_hash_old -in "$CERT" | head -1)
mkdir -p /tmp/cacerts
timeout 20 adb pull /system/etc/security/cacerts/. /tmp/cacerts/ > /dev/null 2>&1 || true
cp "$CERT" /tmp/cacerts/${HASH}.0
timeout 30 adb root || true
sleep 5
timeout 30 adb push /tmp/cacerts /data/local/tmp/cacerts > /dev/null || true
timeout 20 adb shell "mount -t tmpfs -o rw,mode=755 tmpfs /system/etc/security/cacerts && cp /data/local/tmp/cacerts/* /system/etc/security/cacerts/ && chmod 644 /system/etc/security/cacerts/*" || true
timeout 20 adb shell settings put global http_proxy 10.0.2.2:8080 || true
timeout 20 adb shell input keyevent 82 || true
timeout 20 adb shell am start -a android.intent.action.VIEW -d "https://m.baidu.com/s?word=vivo%E9%92%B1%E5%8C%85%20apk%E4%B8%8B%E8%BD%BD" || true

echo "READY! NOVNC=$URL" > /tmp/ready.txt
python3 scripts/post_issue.py /tmp/ready.txt
