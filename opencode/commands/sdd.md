---
description: SDD 起步：把一句需求变成完整变更提案（OpenSpec propose：proposal/design/specs/tasks）
---

请先用 `skill` 工具加载技能 `openspec-propose`，加载成功后严格按照该技能的流程执行。

用户需求：
$ARGUMENTS

补充要求：
- 若 $ARGUMENTS 为空，先问用户「你想做什么改动？」再继续。
- 若 skill 工具不可用或加载失败，改用 OpenSpec CLI 流程：先运行 `openspec list --json` 确认当前目录有 openspec 根；如果 `root` 为 null，先询问用户是否在本目录执行 `openspec init . --tools opencode --scope global --no-animation`，不要擅自初始化。确认后再按 propose 流程用 `openspec new change`、`openspec status`、`openspec instructions` 生成 proposal、design、specs、tasks。
- 只做规划，不改业务代码。生成完所有 artifacts 后停下，展示摘要和 tasks.md，并提示「确认后运行 /opsx-apply 或 /auto」。
- 使用中文输出（按项目 openspec/config.yaml 的 context 约定）。
