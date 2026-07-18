# 部侧接口 1-33 全量本地验收报告

## 简说

- 范围：部侧协议接口 1-33、共享认证/加密/路由/ACK/文件/幂等链路，以及对应浏览器业务 API。
- 方法：协议矩阵审查、Backend/Mock/Acceptance 全量回归、独立 Mock oracle、真实本地 Backend + Redis + PostgreSQL HTTP 系统矩阵、三人交叉 review loop。
- 本地结果：Backend 全量 `1485 passed`；Mock `423 passed`；Acceptance `382 passed`；current 系统矩阵 `22 passed`；additional 系统矩阵 `94 passed`。
- 边界：本报告证明指定提交差异在本机可复跑环境中的行为，不替代测试环境、生产环境或真实工信部平台联调。
- 最终 review stop 结论见 [REVIEW_LOOP.md](../REVIEW_LOOP.md)。

## 交付导航

| 内容 | 文档 |
| --- | --- |
| 接口 1-33 逐项映射 | [INTERFACE_MATRIX.md](../INTERFACE_MATRIX.md) |
| 部侧/运维接入、请求响应示例 | [OPS_INTERFACE_GUIDE.md](OPS_INTERFACE_GUIDE.md) |
| 前端读取、编辑、保存、上报 API | [FRONTEND_BUSINESS_API.md](FRONTEND_BUSINESS_API.md) |
| 精确测试命令和结果 | [run-results.md](run-results.md) |
| Review 问题与修复记录 | [REVIEW_LOOP.md](../REVIEW_LOOP.md) |
| 原始证据索引 | [EVIDENCE.md](../EVIDENCE.md) |

## 详细解释

### 审查对象

生产仓以 `7e705fa` 为基线，Mock 以 `3e6494b` 为基线，Acceptance 以 `b7a577d` 为基线。审查不是只按接口号逐个看 handler，也横向检查了认证、统一入口、密文信封、精确路由、协议 ACK、数据库事务、重复请求、主动上报 attempt、文件分片和归档等共享链路。

### 本轮主要修复

1. 接口 1/2 按明文认证协议提供根路径和兼容路径，出站 token 获取改为异步，避免阻塞事件循环。
2. 修正旧 outbound client 对响应信封的解释，避免接口 13/14/23/25/28 把响应外层误作请求外层。
3. 接口 9/10 增加完整字段校验和 `tskRspParams` ACK；接口 31 严格区分 inline 与 file-backed 模式。
4. 入站提交、文件完成和统计归档增加取消安全；接口 33 按 100 MiB 分片上限、流式落盘和安全归档路径处理。
5. 接口 16/23/28/29/30/31 增加持久化 outbound attempt、幂等键、冻结资源集、失败恢复和人工对账；接口 23 支持注册、注销、再注册，接口 29 重试恢复原 PlatformEvent。
6. 接口 25 增加持久化前端资源闭环；接口 25/26/27 均覆盖创建、读取、编辑、失败、重试和数据库状态。
7. Mock 与 Acceptance 补齐接口 1-33 的协议 oracle 和关键负例，并增加真实本地 HTTP+PG 系统验证。
8. 接口 14 回传按扫描器分组列表建模；接口 23 严格输出协议注册字段、位掩码设备类型并走生产正式设备管理出口。
9. 接口 16/23/28/29/30/31 的成功回执与人工对账统一投影到业务资源；接口 31 允许被拒绝资源修正后重新上报。
10. 接口 33 增加进程级并发容量保护，避免并发分片在解密与落盘阶段无界占用内存。
11. 接口 28/30 的完成投影绑定冻结的键值快照；业务数据在网络往返期间被更新时，旧 attempt 不会把新数据误标为已上报。
12. 接口23完成态重放改为只读，设备注册项绑定冻结摘要；浏览器真实发送入口统一要求 `ministry_outbound:send`，接口31 Oracle 同步修正计数与文件组合语义。
13. Windows 受管测试运行器增加 PID 启动时间身份校验和 `taskkill /T` 返回码检查：排除旧 PID 复用误报，同时在无法证明进程树已清理时 fail-closed。

### 数据库升级

上线前执行 `backend/sql/ops/zheng_protocol_interfaces_feature_upgrade.sql` 与 `backend/sql/ops/ministry_outbound_attempt_upgrade.sql`。后者创建主动上报 attempt 及资源项表；脚本可重复执行。详细步骤和回滚边界见 [ops.md](../../../ops.md)。

### 自测结论边界

系统矩阵使用本机专用 `codex_zheng_full_system` 数据库、环回端口和本地 Redis，不读取或写入测试/生产数据库。证据保留加密外层、解密业务体、响应和数据库观察，但不记录 Authorization、Cookie、accessToken、SM2/SM4 密钥及认证头。真实部侧网络、VPN、证书、运维部署参数仍需上线联调确认。
