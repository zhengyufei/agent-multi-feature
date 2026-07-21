# 设计 - ministry-test-deployment-fixes

## 摘要

- 完整设计见 [测试环境联调问题修复设计](superpowers/specs/2026-07-22-test-deployment-fixes-design.md)。
- 正式代码只调整平台日志上报契约；联调记录由幂等 SQL 提供；枚举只按测试数据库实际值同步文档。

## 规则 / 流程

- 平台日志按发生时间闭区间选择全部未成功记录，继续复用既有出站 attempt 安全机制。
- 模拟数据使用固定标识、幂等写入和独立清理，不触发部侧请求。
- 枚举文档必须来自测试数据库只读查询，不能用本地旧库推测。

## 数据和状态变化

- 数据模型：不新增表或字段；仅按需写入测试记录。
- Cache / queue / external state：无新增。
- 状态流转：平台日志继续沿用 draft/reporting/failed/uncertain/completed。

## Service 变更

| Service | 变更 | 备注 |
|---|---|---|
| vul | 修改平台日志上报请求与按时间选取；新增测试数据 SQL | 不修改前端 |

## 决策

必要时把重要决策记录到 `decisions/`。

## 风险和回滚

- 风险：时间范围可能命中较多日志；按用户决定暂不设置上限。
- 回滚：回退代码即可恢复旧请求；测试数据通过清理 SQL 删除；文档可按变更记录回退。

## Gate 清单

- [x] 与 `proposal.md` 一致
- [x] 跨 service 契约已反映到 `contract.md`
- [x] Runtime/config/deployment 变更已反映到 `ops.md`
- [x] 任务已列入 `tasks.md`

