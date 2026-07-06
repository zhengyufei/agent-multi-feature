---
name: feature-verify
description: Adversarial verification gate for a PlanX feature before handoff — run each affected service's real test commands (mvn test / npx hardhat test / pytest), spawn 2-3 independent reviewer agents with distinct lenses (correctness, security, regression) over the feature diff, and write evidence to _hub/plans/<id>/verify/EVIDENCE.md. Verdict is PASS or FAIL only; PASS is a hard precondition for feature-archive. Use when asked to "验证 / 验收 / verify / 检查能不能交付 / 这个 feature 好了吗".
---

# feature-verify

阶段 6 的验证关卡：实测 + 对抗审查，产出证据。**禁止自我宣称完成——结论必须基于实测输出与 reviewer 裁决。**

## 步骤

1. **取上下文**：读 `_hub/plans/<id>/`（`feature.yaml`、`proposal.md` 的验收标准、`design.md`、`tasks.md`）。
2. **实测**：对 `manifest.services` 中每个服务，在 `features/<id>/<svc>/` 跑真实命令并记录「命令 + 退出码 + 关键输出」：
   - Java 服务：`mvn test`（最低限度 `mvn clean package -DskipTests` 验证可编译）
   - 合约：`npx hardhat compile && npx hardhat test`
   - Python：`pytest` 或项目自带验证脚本
3. **对抗审查**：派 2–3 个独立 reviewer 子代理，各持一个镜头——**正确性**（实现是否符合 design/验收标准）、**安全**（资金流/权限/注入/越权）、**回归**（是否破坏既有行为/接口兼容性）。输入 = feature diff（`git diff origin/<base>...HEAD`，逐服务）+ 验收标准；互相不可见对方结论；各自输出「发现 + 裁决」。
4. **合约 feature 强制项**：`manifest.contract_changes` 非空 → 必跑 `solidity-audit`；含 `upgrade: true` → 再跑 `contract-upgrade`（storage layout 校验）。
5. **写证据**：汇总到 `_hub/plans/<id>/verify/EVIDENCE.md`——实测命令输出摘要、各 reviewer 裁决、未解决项清单、最终结论。
6. **裁决**：
   - **PASS** → 报告 ryan（Gate 3 确认验证产出），manifest `phase` 可进 `ready`。
   - **FAIL** → 列出修复项，回阶段 5（实施）；修完重跑本 skill。

## 约束

- 只验证不修复：发现问题写报告，修复动作回实施阶段（带着 FAIL 清单）。
- 结论只有 PASS / FAIL+清单两种，不许「基本没问题」。
- 本 skill 的 PASS 是 `feature-archive` 的**前置硬条件**。
- reviewer 子代理必须独立（互不可见对方结论），且至少有一个以「试图推翻」为目标提问。
