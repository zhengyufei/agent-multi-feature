---
name: feature-archive
description: Tear down a finished PlanX feature's worktrees and mark it archived after zheng has taken it for deployment. Runs _hub/scripts/archive-feature.ps1, sets status archived in feature.yaml, and refreshes the board. Does NOT deploy or merge. Use when asked to "归档 / 清理 / 收尾 / archive feature".
---

# feature-archive

收尾一个已完成（zheng 已接手部署）的 feature：拆 worktree + 标 archived。

## 步骤
1. **前置硬条件**：`_hub/plans/<id>/verify/EVIDENCE.md` 存在且结论为 PASS（`feature-verify` 产出），且 zheng 已接手部署/合并。缺任一则停，不得继续。
2. 运行 `_hub/scripts/archive-feature.ps1 -Name <id>`（已合并可加 `-DeleteBranch`；有未提交改动需显式 `-Force`）。
3. 编辑 `_hub/plans/<id>/feature.yaml`：`status: archived`。
4. 调用 `feature-board` skill 刷新 `board.md`。

## 约束
- **不部署、不合并**——只拆工作区 + 改状态。
- 有未提交改动时脚本默认拒绝（防丢代码），除非用户明确 `-Force`。
- plan 目录（`_hub/plans/<id>/`）保留作历史，不删。
