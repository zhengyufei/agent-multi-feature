# Review Loop - ministry-test-deployment-fixes

固定 reviewer：A（需求与领域）、B（回归/并发/持久化）、C（安全/运维/数据）。本次按用户要求固定执行 3 轮；只有 P0 会继续额外轮次。

## 第 1 轮

- Reviewer A：1 个 P1、3 个 P2；Reviewer B：1 个 P2；Reviewer C：2 个 P1、2 个 P2。
- 去重后：枚举事实核对 1 项（P1，测试库网络阻塞）；当前 feature 修正 5 项；无 P0。
- 已修正：严格 camelCase 请求、模拟交互状态与协议字段、fixture 归属/碰撞保护、API 文档字段错位、运维环境保护与执行后核验。
- 验证：聚合测试 `47 passed`；出站 attempt PostgreSQL 回归 `26 passed`；Ruff 通过；SQL 幂等 `3/3/6`、清理 `0/0/0`、外部同编号记录不被覆盖或删除。
- 裁决：枚举项保留为外部依赖，禁止用本地库值替代；其余发现均已接受并修复。

## 第 2 轮

- Reviewer A：2 个 P2；Reviewer B：无发现；Reviewer C：1 个 P2；无 P0/P1。
- 已修正：活动文档残留的按 ID 勾选上报说明；相等时间边界与批准设计不一致；PowerShell 未检查 `psql.exe` 非零退出码。
- 契约裁决：按已批准设计执行，要求 `startTime < endTime`；日志筛选仍是 `>= startTime AND <= endTime` 的闭区间。
- 验证：严格时间边界测试通过；扫描四份活动文档未再发现“允许相等”或“ID 用于批量上报”的有效说明。

## 第 3 轮（最终轮）

- Reviewer A：1 个 P1、1 个 P2；Reviewer B：1 个 P1（与 A 的测试遗漏重复）；Reviewer C：无发现；无 P0。
- 已修正：严格时间边界启用后仍使用相等时间的 7 个成功请求；四份活动文档字段表中“不得早于”的歧义措辞。
- 验证：聚合测试 `47 passed`；出站 attempt PostgreSQL 回归 `26 passed`；Ruff 通过；最终 SQL 演练首次/重复 `3/3/6`、清理 `0/0/0`。
- 结论：按用户限制在第 3 轮停止，不再开启第 4 轮；三轮均无 P0。测试环境枚举核对仍因 `192.168.1.201:5432` 连接超时而未完成。
