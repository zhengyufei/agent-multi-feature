# VUL Full Review - High Reasoning Plan

## 目标

在上一轮全量审查已收敛的基础上，以更高推理强度再次检查整个 VUL 仓，关闭已延期 P3，并识别中等推理轮次遗漏的生产缺陷。

## 独立基线

- 分支：`codex/20260719/vul-full-review-high-reasoning`
- VUL 起点：`13ec92e`
- 资料起点：`709d11b4`
- 上一轮证据：`../vul-full-review-20260719/EVIDENCE.md`

## 范围

- VUL 前端、后端、SQL、配置和测试的完整变更及共享旧代码交互。
- 不限部侧接口；重点复核认证授权、资源限制、文件处理、事务并发、调度恢复、前后端闭环和启动失败。
- mock/tests 仅在发现覆盖缺口时补充；生产问题必须先复现再修复。

## 固定审查视角

- Reviewer A：业务需求、API 合同、前后端闭环和数据语义。
- Reviewer B：并发、事务、幂等、持久化、调度与迁移。
- Reviewer C：安全、认证、资源耗尽、日志、文件和运维失败。

## 执行步骤

1. 关闭上一轮两个延期 P3，并补回归测试。
2. 固定 A/B/C 三位 reviewer 执行高推理全仓复审。
3. 对发现进行复现、裁决、TDD 修复和聚焦验证。
4. 重复复审，直到完整一轮无新增或未解决 P0/P1/P2。
5. 分别运行 backend/tests、backend/app/tests、真实本地 PostgreSQL 用例、前端构建和静态检查。
6. 输出独立 REVIEW_LOOP、REVIEW_CONTEXT 和 EVIDENCE。

## Stop Condition

最新完整 A/B/C 审查轮次没有新增或未解决 P0/P1/P2；所有已接受问题均已修复并验证。P3 必须记录，本轮明确要求处理的两个历史 P3 必须关闭。
