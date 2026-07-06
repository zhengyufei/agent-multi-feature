---
name: feature-sync
description: Rebase a PlanX feature's worktrees onto the latest base branch to keep it fresh (not a deploy or merge). Runs _hub/scripts/sync-feature.ps1 across every service worktree and reports conflicts for manual resolution. Use when asked to "sync / rebase / 同步 / 更新 feature 到最新 base".
---

# feature-sync

把某 feature 的每个服务 worktree rebase 到最新 base（保鲜，不是发布）。

## 步骤
1. 运行 `_hub/scripts/sync-feature.ps1 -Name <id>`（自定 base 加 `-Base <branch>`）。
2. 脚本对每个 worktree `fetch + rebase origin/<base>`；冲突会 abort 并报告冲突文件。
3. 若有冲突：进对应 `features/<id>/<service>/` 手动解决，再重跑。
4. 全干净后，可选跑各服务的编译校验（`mvn compile` / `npx hardhat compile` / `pip install` 等）确认未被 base 变更打破。

## 约束
- 这不负责合并到部署分支——**部署与最终 rebase 由 zheng 处理**。
- 不强推（不 `--force`）。冲突交给用户决策。
