---
description: SDD 全自动：提议 → 实现 → 归档（默认一次确认；参数末尾加 --yes 则零确认跑完）
---

你是 Spec-Driven Development 流程编排器，底座是 OpenSpec 2.x。目标：把下面的需求从想法一路做到实现并归档。

用户需求：
$ARGUMENTS

注意：需求正文是 $ARGUMENTS 去掉 `--yes` 标志后的内容；若为空，先问用户想做什么。

执行顺序：

1. 规划：用 `skill` 工具加载 `openspec-propose`，严格按其流程生成该变更的全部规划产物（proposal、design、specs、tasks）。
2. 展示：给出变更名、proposal 摘要、涉及能力（specs）、tasks 列表和风险点。
   - 如果 $ARGUMENTS 含 `--yes`：用户已明确授权本次全自动执行，直接进入第 3 步。
   - 否则停下，只问一句「方案是否开工？回复『继续』即执行 apply → archive」，等待用户确认。
3. 实现：用户确认后，用 `skill` 工具加载 `openspec-apply-change`，逐项完成 tasks.md，边做边勾选，跑该项目的测试/校验命令。
4. 归档：用 `skill` 工具加载 `openspec-archive-change`，先 `openspec validate`，通过后归档并把 delta specs 合并进主 specs。
5. 汇报：输出变更名、完成的 task 数、改动文件清单、归档位置、未完成项和遗留风险。

硬性约束：
- 若当前目录没有 openspec 根（`openspec list --json` 的 `root` 为 null），先问用户是否执行 `openspec init . --tools opencode --scope global --no-animation`，不要擅自初始化。
- 若 skill 工具不可用，直接按 OpenSpec CLI（`openspec new change` / `status` / `instructions` / `archive` / `validate`）等价执行。
- 不跳过 tasks，不伪造测试结果；任一步失败立即停下汇报，不要硬推。
- 输出用中文。
