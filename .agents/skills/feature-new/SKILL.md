---
name: feature-new
description: Scaffold a new parallel-development feature in the PlanX multi-feature workspace — create the zheng/yyyyMMdd/feature/<id> branch plus a git worktree per service, generate the _hub/plans/<id>/ plan skeleton, then check cross-feature conflicts and refresh the board. Use when starting a new feature ("开个 feature / 加功能 X / 建 feature / new feature") that qualifies as a new feature, significant change, or refactor.
---

# feature-new

为一个新 feature 创建工作区与计划骨架（L1 隔离 + L2 计划入口）。

## 何时用
用户说「开个新 feature / 加功能 X / 建 feature」，且属于「新功能 / 重要变更 / 重构」。单文件 typo、一行 bug fix 不走这里。

## 步骤
1. **定名与范围（你的判断）**：
   - feature id：kebab-case（如 `cold-vault`）。
   - Type：A=单服务 / B=跨服务 / C=合约·基础设施。
   - 实际会改哪些服务（进 `manifest.services`；worktree 默认全建以保证整体可编译）。
2. **建工作区**：运行 `_hub/scripts/new-feature.ps1 -Name <id>`（子集加 `-Only vul`，自定 base 加 `-Base <branch>`）。它建 `zheng/yyyyMMdd/feature/<id>` 分支 + worktree + 复制 plan 模板；owner 来自 `_hub/config.json.branchOwner`。
   - 如果本次包含 `planx-acceptance-tests`，复用工作区标准 conda 环境 `_hub.config.acceptanceTests.condaEnv`（默认 `planx-acceptance-test`）。首次或依赖变更后运行 `_hub/scripts/ensure-acceptance-env.ps1`；不要在 `feature-new` 阶段跑 live 验收，只做 `pytest --collect-only` 这类轻量基线。
3. **填 manifest**：编辑 `_hub/plans/<id>/feature.yaml`，补 title / type / services / migration_range（改 DB 时）/ api_changes（改接口时）/ contract_changes（改合约时）/ risk。**这是单一真相源。**
   - migration 号段：先看 `_hub/board.md` 现有占用，挑下一个未用段写入。
4. **写 proposal**：填 `_hub/plans/<id>/proposal.md`（问题 / 定稿目标 / 非目标 / 业务口径 / 影响面 / 验收标准）。
5. **查冲突**：调用 `conflict-lint` skill，确认没和其它活跃 feature 撞 migration 号 / endpoint / 合约 tag。
6. **刷新看板**：调用 `feature-board` skill 重新生成 `board.md`。
7. **Gate 1**：用 AskUserQuestion 跟 zheng 确认 proposal 方向，再进设计阶段（superpowers:brainstorming）。

## Plan 文档职责
- `proposal.md`：为什么做、目标/非目标、最终业务口径和验收标准。
- `design.md`：技术方案定稿，包括核心规则、流程、数据模型摘要、服务改造边界、取舍和回滚。
- `contract.md`：跨服务 DTO / Feign / MQ / 字段兼容契约；无跨服务契约时保留并写“无”。
- `ops.md`：DB migration、数据修复、Nacos 配置、Job/定时任务、发布顺序和回滚检查清单；按需填充，但文件保留。
- `tasks.md`：把 design 拆成独立可验证、单次提交粒度的任务；每项包含文件、测试、验证命令和验收口径。

## 约束
- 不要手改 `board.md`（派生物）。
- 这一步只到「计划骨架 + Gate 1」，**不写实现代码**。
- 镜像未建会跳过该服务——必要时先跑 `init-mirrors.ps1`。
- `planx-acceptance-tests` 使用共享 conda 环境 `planx-acceptance-test`；不要继续使用旧的 `planx-auto-tests` 作为默认验收环境。
- 进入阶段 4 前，`design.md` / `contract.md` / `ops.md` / `tasks.md` 要彼此对齐；DB、Nacos、Job 不只散落在设计描述里。
