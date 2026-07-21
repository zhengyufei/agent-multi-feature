# 任务 - ministry-test-deployment-fixes

任务应该可以独立验证，并尽量接近一次 commit 的大小。
每个实现任务都应该写明文件、测试、验证命令和完成标准。

## 任务列表

- [x] T1（`vul` / platform logs）：以 TDD 将批量 ID 上报改为发生时间范围上报。
  - 文件：schema、API、service、平台日志 API 测试。
  - 测试：旧字段拒绝、时间校验、闭区间、空范围、已上报排除、`procTime`。
  - 验证命令：当前 feature 专用 pytest runner。
  - 完成标准：目标测试全部通过且保留原有 attempt 安全语义。
- [x] T2（`vul` / fixture SQL）：提供统计和测试数据交互的幂等写入、验证、清理 SQL。
  - 文件：`backend/sql/ops/` 下写入和清理脚本。
  - 测试：SQL 静态合同及专用本地 PostgreSQL 重复执行。
  - 验证命令：pytest SQL 合同测试与本地 psql。
  - 完成标准：第二次执行零重复，清理不影响非测试记录。
- [ ] T3（docs / enum audit）：读取测试数据库实值并同步三个 Tab 活动文档（当前测试库连接超时，等待 VPN 后继续）。
  - 文件：四份活动接口文档、历史差距说明、`verify/ENUM_CODE_AUDIT.md`。
  - 测试：查询结果与文档码表逐项对照。
  - 验证命令：测试库只读 SQL 和 Markdown 扫描。
  - 完成标准：十类枚举与测试库一致，代码差异显式记录。
- [x] T4（review）：完成三轮 review loop。
  - 文件：`verify/REVIEW_CONTEXT.md`、`verify/REVIEW_LOOP.md`。
  - 测试：每轮修复后运行最小相关测试，最后运行聚合回归。
  - 验证命令：按 review 记录执行。
  - 完成标准：第三轮完成裁决且无未解决 P0；若出现 P0，继续到解决为止。

## 依赖关系

T1、T2 可独立实施；T3 依赖 VPN 可访问测试数据库；T4 必须在 T1-T3 完成后执行。

## Gate 清单

- [x] 每个任务都有文件、测试、验证命令和完成标准
- [x] Runtime/config/data 任务与 `ops.md` 一致
- [x] 跨 service 任务与 `contract.md` 一致

