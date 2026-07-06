---
name: conflict-lint
description: Scan all active PlanX feature manifests for cross-feature collisions — overlapping DB migration number ranges, the same API endpoint touched by two features, and clashing smart-contract deploy tags or addresses. Read-only. Use before creating a feature, before handing off for deploy, or when asked "查冲突 / 有没有撞 / conflict check / lint".
---

# conflict-lint

读所有活跃 feature 的 `feature.yaml`，检测三类跨 feature 冲突。

## 步骤
1. 读 `_hub/plans/*/feature.yaml`，仅取 `status: active` 与 `ready`（跳过 `_TEMPLATE` 与 archived）。
2. 检测：
   - **Migration 号段重叠**：同一 service 下两 feature 的 `migration_range` 区间相交。
   - **Endpoint 撞车**：两 feature 的 `api_changes` 命中同一 `service + endpoint`（尤其任一为 breaking）。
   - **合约 tag/地址撞**：两 feature 的 `contract_changes` 用了相同 `deploy_tag`，或同一 contract 同时 `upgrade: true`。
3. 输出报告：每条冲突列出涉及的两个 feature + 撞点 + 建议（改号段 / 协调接口 / 换 tag）。
4. 有冲突 → 明确报「FAIL + N 条」；无 → 报「PASS」。

## 约束
- **只读**，不改任何文件。
- 这是 `feature-new` 的把关步骤，也可随时手动跑。
