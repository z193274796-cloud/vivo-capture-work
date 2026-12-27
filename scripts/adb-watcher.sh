#!/usr/bin/env bash
# 轮询 Issue #2 的评论，把 "ADB: <cmd>" 在云手机里执行，结果回写到该 Issue
set -uo pipefail
API="https://api.github.com/repos/z193274796-cloud/vivo-capture-work/issues/2/comments"
TOKEN="${PAT_TOKEN:-}"
C=android-container
LAST_ID=""
POST() {
  python3 -c "import json,sys,urllib.request; u='$API'; r=urllib.request.Request(u,data=json.dumps({'body':sys.argv[1]}).encode(),method='POST',headers={'Authorization':'token '+'$TOKEN','Content-Type':'application/json'}); urllib.request.urlopen(r,timeout=20)" "$1" || true
}
POST "ADB watcher 已启动，等待 ADB: 开头的命令。"
while true; do
  COMMENTS=$(curl -s -H "Authorization: token $TOKEN" "$API?per_page=100" || true)
  CID=$(echo "$COMMENTS" | python3 -c "
import sys,json
try:
  cs=json.load(sys.stdin)
  if isinstance(cs,list) and cs: print(cs[-1]['id'])
except: pass
" 2>/dev/null || true)
  if [ -n "$CID" ] && [ "$CID" != "$LAST_ID" ]; then
    LAST_ID="$CID"
    CMD=$(echo "$COMMENTS" | python3 -c "
import sys,json
cs=json.load(sys.stdin)
c=cs[-1]['body'].strip()
print(c[4:].strip() if c.startswith('ADB:') else '')
" 2>/dev/null || true)
    if [ -n "$CMD" ]; then
      OUT=$(docker exec "$C" bash -lc "adb shell $CMD" 2>&1 | head -c 8000 || true)
      POST "CMD: $CMD\n\`\`\`\n$OUT\n\`\`\`"
    fi
  fi
  sleep 8
done
