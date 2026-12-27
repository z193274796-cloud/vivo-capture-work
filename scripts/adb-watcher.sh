#!/usr/bin/env bash
# 轮询 Issue #2 评论：
#   ADB: <cmd>  -> 容器内 adb shell <cmd>
#   SH:  <cmd>  -> 宿主机直接执行（可 docker cp / adb install）
set -uo pipefail
API="https://api.github.com/repos/z193274796-cloud/vivo-capture-work/issues/2/comments"
TOKEN="${PAT_TOKEN:-}"
C=android-container
LAST_ID=""
POST() {
  python3 -c "import json,sys,urllib.request; r=urllib.request.Request('$API',data=json.dumps({'body':sys.argv[1]}).encode(),method='POST',headers={'Authorization':'token '+'$TOKEN','Content-Type':'application/json'}); urllib.request.urlopen(r,timeout=20)" "$1" || true
}
POST "ADB/SH watcher 已启动。"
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
    LINE=$(echo "$COMMENTS" | python3 -c "
import sys,json
cs=json.load(sys.stdin); c=cs[-1]['body'].strip()
if c.startswith('ADB:'): print('ADB|'+c[4:].strip())
elif c.startswith('SH:'): print('SH|'+c[3:].strip())
" 2>/dev/null || true)
    if [ -n "$LINE" ]; then
      KIND="${LINE%%|*}"
      CMD="${LINE#*|}"
      if [ "$KIND" = "ADB" ]; then
        OUT=$(docker exec "$C" bash -lc "adb shell $CMD" 2>&1 | head -c 8000 || true)
      else
        OUT=$(bash -lc "$CMD" 2>&1 | head -c 8000 || true)
      fi
      POST "$KIND: $CMD\n\`\`\`\n$OUT\n\`\`\`"
    fi
  fi
  sleep 6
done
