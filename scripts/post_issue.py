import json, os, urllib.request
url = open(os.sys.argv[1]).read().strip()
body = "**云手机已就绪！**\n\n- 远程桌面网址: **" + url + "**\n- VNC 密码: 找搭建者获取\n- 已装系统级 mitmproxy 证书并开启全局代理，浏览器下载 vivo 钱包 APK 操作「天天领会员」即可抓包。"
req = urllib.request.Request("https://api.github.com/repos/" + os.environ["GITHUB_REPOSITORY"] + "/issues/1",
    data=json.dumps({"body": body}).encode(), method="PATCH",
    headers={"Authorization": "token " + os.environ["PAT_TOKEN"], "Content-Type": "application/json"})
try:
    urllib.request.urlopen(req, timeout=20)
    print("posted URL to issue")
except Exception as e:
    print("post failed", e)
