# opencode 一键环境部署

把 opencode 的**通用 skills、commands、插件、MCP 壳**收进一个仓库，新设备一条命令即可还原。
密钥一律走环境变量，仓库里只有模板。

## 一条命令

```powershell
# 先把密钥放进 %USERPROFILE%\.litellm\env.ps1（见下），然后：
powershell -NoProfile -ExecutionPolicy Bypass -File .\opencode\setup-opencode.ps1
```

脚本会：

1. 载入 `~/.litellm/env.ps1`（和网关共用一份）
2. 校验 `LITELLM_MASTER_KEY` / `GOOGLE_OAUTH_CLIENT_ID` / `GOOGLE_OAUTH_CLIENT_SECRET`
3. 把 `skills/` 同步到 `~/.config/opencode/skills`（**不动**已有私有技能）
4. 把 `commands/` 同步到 `~/.config/opencode/command`
5. 装插件依赖（`superpowers`、`@opencode-ai/plugin`）
6. 用模板生成 `~/.config/opencode/opencode.json`（旧文件自动备份）
7. 提示重启 opencode

可选参数：`-ConfigDir <路径>` 换目录、`-SkipNpm` 跳过 npm。

## 密钥（不进仓库）

追加到 `~/.litellm/env.ps1`，或临时设置后再跑脚本：

```powershell
$env:LITELLM_MASTER_KEY          = "sk-local-<你的>"
$env:GOOGLE_OAUTH_CLIENT_ID      = "<......apps.googleusercontent.com>"
$env:GOOGLE_OAUTH_CLIENT_SECRET  = "<GOCSPX-......>"
```

样例见 `templates/env.opencode.example.ps1`。生成的 `opencode.json` 含明文 key，`.gitignore` 已挡住。

## 目录

```
opencode/
  setup-opencode.ps1              一键部署
  package.json                    插件依赖（superpowers / @opencode-ai/plugin）
  package-lock.json
  skills/                         通用技能（可公开）
  commands/                       /auto /opsx-* /sdd* 等命令
  templates/
    opencode.json.template        带 {{占位符}} 的配置模板
    env.opencode.example.ps1      env 样例
```

## 刻意不放进来的东西

- **公司私有技能**：`po-adjust-log`、`po-adjust-op`（含内网域名/内部 ID/表结构/Sheet ID），
  留在本机 `~/.config/opencode/skills/` 或单独私有仓库。
- **tech-wiki MCP**：`server.py` 硬编码内网地址，不上传。
- **所有 token/账密**：op_token、MySQL 账密、OAuth secret、master key。

这些在每台机器上单独配置，脚本不会覆盖它们。

## 可选：在本机加回 tech-wiki MCP

在 `~/.config/opencode/opencode.json` 的 `mcp` 段里加（地址从本机/密码库取，不写进仓库）：

```json
"tech-wiki": {
  "type": "local",
  "command": ["python", "C:/Users/<you>/.config/opencode/mcp/tech-wiki/server.py"],
  "enabled": true,
  "environment": { "TECH_WIKI_BASE_URL": "http://<内部地址>:3001" }
}
```

## 勾子 / 私有技能如何共存

脚本对每个通用技能目录做 `/MIR` 镜像，但只在 `skills/` 下已有的目录里操作；
`po-adjust-log`、`po-adjust-op` 等不在仓库里的目录不会被删或改。

## 技能自身的运行时依赖（仍需一次性安装）

一键脚本只还原 **opencode 配置层**（skills 文件 / commands / 插件 / MCP 壳），不替你装各技能的
Python/Node 运行时依赖。新设备按需补：

- `docx` / `pptx` / `xlsx` / `pdf`：`pip install` 其 `scripts/` 下用到的库（见各 `SKILL.md`）
- `openspec*` 命令：装 `openspec` CLI（`npm i -g openspec` 或项目内安装）
- `webapp-testing`：`npx playwright install`
- `google-workspace` MCP：需要 `uv`（提供 `uvx`）

## 常见问题

- **改了配置没生效**：opencode 不热加载，必须完全退出重启。
- **`npm install` 需要 git/网络**：`superpowers` 走 `github:obra/superpowers`。
- **`uvx: command not found`**：google-workspace MCP 依赖 `uv`；装好后再启用该 MCP。
