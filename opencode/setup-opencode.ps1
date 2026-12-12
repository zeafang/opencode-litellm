<#
.SYNOPSIS
  一键部署 opencode 环境：通用 skills + commands + 插件 + 生成 opencode.json。
  密钥全部走环境变量，仓库里只有模板；生成物只落本机 ~/.config/opencode。

.PARAMETER ConfigDir
  opencode 全局配置目录，默认 $HOME\.config\opencode。

.PARAMETER SkipNpm
  跳过 npm install（已装好插件时用）。
#>
param(
  [string]$ConfigDir = (Join-Path $HOME '.config\opencode'),
  [switch]$SkipNpm
)

$ErrorActionPreference = "Stop"
$here = $PSScriptRoot

function Step($m)  { Write-Host "==> $m" -ForegroundColor Cyan }
function Ok($m)    { Write-Host "    $m" -ForegroundColor Green }
function Warn2($m) { Write-Host "    $m" -ForegroundColor Yellow }

# 1. 载入共享 env
$litellmEnv = Join-Path $HOME '.litellm\env.ps1'
if (Test-Path -LiteralPath $litellmEnv) {
  Step "载入 $litellmEnv"
  . $litellmEnv
}

# 2. 校验必需环境变量（缺任何一个都中止，避免生成空 key）
$required = 'LITELLM_MASTER_KEY', 'GOOGLE_OAUTH_CLIENT_ID', 'GOOGLE_OAUTH_CLIENT_SECRET'
$missing  = @($required | Where-Object { [string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable($_)) })
if ($missing.Count -gt 0) {
  Warn2 ("缺少环境变量: " + ($missing -join ', '))
  Warn2 "先设置再重跑。模板见 opencode\templates\env.opencode.example.ps1"
  throw "缺少必需环境变量，已中止"
}

# 3. 目录
New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null
$cfgSkills = Join-Path $ConfigDir 'skills'
$cfgCmds   = Join-Path $ConfigDir 'command'
New-Item -ItemType Directory -Force -Path $cfgSkills | Out-Null
New-Item -ItemType Directory -Force -Path $cfgCmds | Out-Null

# 4. 同步通用 skills（逐目录镜像，不碰用户私有技能）
Step "同步通用 skills"
$count = 0
Get-ChildItem -Directory -LiteralPath (Join-Path $here 'skills') | ForEach-Object {
  $to = Join-Path $cfgSkills $_.Name
  $null = robocopy $_.FullName $to /MIR /XD __pycache__ /XF *.pyc /NFL /NDL /NJH /NJS /NP
  if ($LASTEXITCODE -ge 8) { throw "robocopy 失败: $($_.Name) ($LASTEXITCODE)" }
  $count++
}
Ok "$count 个技能已同步（私有技能如 po-adjust-* 保持不变）"

# 5. 同步 commands
Step "同步 commands"
Get-ChildItem -File -LiteralPath (Join-Path $here 'commands') -Filter *.md | ForEach-Object {
  Copy-Item -LiteralPath $_.FullName -Destination $cfgCmds -Force
}
Ok "commands 已同步"

# 6. package + npm install
Step "安装插件依赖"
Copy-Item -LiteralPath (Join-Path $here 'package.json') -Destination (Join-Path $ConfigDir 'package.json') -Force
$lock = Join-Path $here 'package-lock.json'
if (Test-Path -LiteralPath $lock) {
  Copy-Item -LiteralPath $lock -Destination (Join-Path $ConfigDir 'package-lock.json') -Force
}
if (-not $SkipNpm) {
  if (Get-Command npm -ErrorAction SilentlyContinue) {
    Push-Location $ConfigDir
    try {
      npm install --no-audit --no-fund
      if ($LASTEXITCODE -ne 0) { throw "npm install 失败 ($LASTEXITCODE)" }
    } finally { Pop-Location }
    Ok "npm install 完成"
  } else {
    Warn2 "未找到 npm，跳过插件安装；装好 Node.js 后重跑"
  }
} else {
  Warn2 "已跳过 npm install (-SkipNpm)"
}

# 7. 生成 opencode.json
Step "生成 opencode.json"
$cfgJson = Join-Path $ConfigDir 'opencode.json'
if (Test-Path -LiteralPath $cfgJson) {
  $bak = "$cfgJson.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
  Copy-Item -LiteralPath $cfgJson -Destination $bak -Force
  Ok "已备份旧配置 -> $bak"
}
$template = Get-Content -LiteralPath (Join-Path $here 'templates\opencode.json.template') -Raw
$cfgDirJson = $ConfigDir.Replace('\', '/')
$browser = if ($env:GOOGLE_BROWSER) { $env:GOOGLE_BROWSER } else { '/dev/null' }
$out = $template
$out = $out.Replace('{{CONFIG_DIR}}', $cfgDirJson)
$out = $out.Replace('{{LITELLM_MASTER_KEY}}', $env:LITELLM_MASTER_KEY)
$out = $out.Replace('{{GOOGLE_OAUTH_CLIENT_ID}}', $env:GOOGLE_OAUTH_CLIENT_ID)
$out = $out.Replace('{{GOOGLE_OAUTH_CLIENT_SECRET}}', $env:GOOGLE_OAUTH_CLIENT_SECRET)
$out = $out.Replace('{{GOOGLE_BROWSER}}', $browser)
$null = $out | ConvertFrom-Json   # 写前校验 JSON 合法
$utf8 = New-Object System.Text.UTF8Encoding -ArgumentList $false
[System.IO.File]::WriteAllText($cfgJson, $out, $utf8)
Ok "已写入 $cfgJson（含密钥，勿提交）"

# 8. env 参考
$envRef = Join-Path $here 'templates\env.opencode.example.ps1'
if (Test-Path -LiteralPath $envRef) {
  Copy-Item -LiteralPath $envRef -Destination (Join-Path $ConfigDir 'env.opencode.example.ps1') -Force
}

# 9. 汇总
Write-Host ""
Write-Host "完成。" -ForegroundColor Green
Write-Host "  配置目录 : $ConfigDir"
Write-Host "  生成配置 : $cfgJson"
Write-Host "  私有技能 : 未包含 po-adjust-*，需要时单独放进 $cfgSkills"
Write-Host "  tech-wiki : 未包含，手动添加见 opencode\README.md"
Write-Host "下一步：完全退出并重启 opencode 使配置生效。" -ForegroundColor Yellow
