import sys, json, os, urllib.request
text = open(sys.argv[1], encoding='utf-8', errors='replace').read()[:60000]
body = json.dumps({"body": text}).encode('utf-8')
url = "https://api.github.com/repos/" + os.environ["GITHUB_REPOSITORY"] + "/issues/1"
req = urllib.request.Request(url, data=body, method="PATCH", headers={
    "Authorization": "token " + os.environ.get("PAT_TOKEN"),
    "Content-Type": "application/json",
    "Accept": "application/vnd.github+json"
})
try:
    with urllib.request.urlopen(req, timeout=20) as r:
        print("posted to issue, status", r.status)
except Exception as e:
    print("post failed", e)
