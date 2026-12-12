---
description: 在当前项目初始化 OpenSpec（SDD），生成 openspec/ 与全局 skills
---

在当前工作目录初始化 OpenSpec。

步骤：
1. 先运行 `openspec list --json` 检查是否已有根（`root` 不为 null 就说明已初始化，直接告诉用户，不要重复初始化）。
2. 若未初始化，询问用户确认后运行：`openspec init . --tools opencode --scope global --no-animation`
3. 完成后运行 `openspec list --json` 验证根已创建，并告诉用户下一步：`/auto <需求>` 或 `/opsx-propose <需求>`。

用户附加说明：
$ARGUMENTS

中文输出。
