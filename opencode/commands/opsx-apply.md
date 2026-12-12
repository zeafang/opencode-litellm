---
description: OpenSpec 实现：按 tasks.md 逐项完成变更
---

用 `skill` 工具加载 `openspec-apply-change`，严格按其流程执行。用户输入（可选变更名）：
$ARGUMENTS

未给变更名时，按技能规则从上下文推断或列出活动变更让用户选择。逐项勾选 tasks 并运行测试；失败就停下汇报。中文输出。
