# 追加到 %USERPROFILE%\.litellm\env.ps1（网关和 opencode 共用一份）。
# 用法：. $HOME\.litellm\env.ps1
# 或在当前会话临时设置后再跑 setup-opencode.ps1。不要把填好的文件提交。

# ---- opencode 前端 key（网关 master key 或单独虚拟 key）----
$env:LITELLM_MASTER_KEY = "sk-local-<填你的>"

# ---- google-workspace MCP 的 OAuth 客户端（仅壳，token 不放这里）----
# 在 Google Cloud Console 建 OAuth 客户端后填入。
$env:GOOGLE_OAUTH_CLIENT_ID     = "<......apps.googleusercontent.com>"
$env:GOOGLE_OAUTH_CLIENT_SECRET = "<GOCSPX-......>"

# 可选：覆盖 google-workspace 的 BROWSER 行为（默认 /dev/null，即不弹浏览器）
# $env:GOOGLE_BROWSER = ""
