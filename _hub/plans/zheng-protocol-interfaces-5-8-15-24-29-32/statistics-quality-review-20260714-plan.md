# Statistics Quality Review Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复接口26/27上报中的陈旧快照、无界文件证据、路径穿越、transport错误分类、无界查询和在线索引风险。

**Architecture:** 报告入口先做静态配置预检，再由仓储在单个事务内用 `SELECT FOR UPDATE` 和 `populate_existing` 取得最新记录并生成 fencing token。快照SQL与svc12归档移入独立模块；归档持久化为可复跑artifact，数据库和receipt只保存元数据。文件客户端逐片流式加密、发送和释放，并用带 `sent/category/evidence` 的异常向状态机传递确定性。

**Tech Stack:** Python 3.11、FastAPI、SQLAlchemy AsyncSession、SQLModel、PostgreSQL、httpx、tarfile、pytest/pytest-asyncio。

---

### Task 1: Fresh Locked Claim

**Files:**
- Modify: `backend/app/services/statistics_report_resource_service.py`
- Test: `backend/tests/test_additional_ministry_statistics.py`

- [ ] 写真实PG双session失败测试：report session预载旧对象，PUT持锁更新并提交后，report必须发送新 `procTime/tasStaObj`。
- [ ] 写并发claim失败测试：claim等待PUT提交，发送内容必须来自锁定后重新装载的版本。
- [ ] 在 `claim_for_report` 查询加入 `execution_options(populate_existing=True)`，必要时 `refresh`；删除report路径的无锁 `_peek`。
- [ ] 回跑两个PG节点，确认旧实现红、修复后绿。

### Task 2: Bounded File Evidence and Streaming Transport

**Files:**
- Modify: `backend/app/integrations/ministry_conn/crypto.py`
- Modify: `backend/app/integrations/ministry_conn/client2.py`
- Modify: `backend/app/services/statistics_report_resource_service.py`
- Test: `backend/tests/test_additional_ministry_statistics.py`

- [ ] 写失败测试：100MB文件上传的INFO、receipt和阶段JSON均不得出现 `contentBase64` 或等长字符串。
- [ ] 写失败测试：multipart接收文件对象/流，分片发送后立即删除临时明文和密文。
- [ ] 为 `_Sm4Gcm` 增加与现有算法字节一致的流式文件加密，返回tag、大小和SHA-256。
- [ ] 将严格文件receipt改为artifact引用、文件名、大小、SHA-256、分片序号和响应；仅保留小型L3密文。
- [ ] 将统计归档持久化到 `UPLOAD_DIR/ministry_statistics`，`file_data/snapshot`保存artifact元数据，停止写 `file_payload`。

### Task 3: Safe Tar Members

**Files:**
- Create: `backend/app/services/statistics_report_archive.py`
- Modify: `backend/app/services/statistics_report_resource_service.py`
- Test: `backend/tests/test_additional_ministry_statistics.py`

- [ ] 写 `../`、正反斜杠和NUL的失败测试，断言tar member不能包含原始 `log_id` 路径片段。
- [ ] 用 `sha256(log_id)` 生成确定性安全文件token；原 `log_id` 仅进入manifest `objectID` 和业务JSON。
- [ ] NUL直接拒绝，路径字符统一通过hash隔离；校验每个member解析后仍位于唯一归档根目录。

### Task 4: Transport Outcome Classification

**Files:**
- Modify: `backend/app/integrations/ministry_conn/client2.py`
- Modify: `backend/app/schemas/statistics_report.py`
- Modify: `backend/app/api/statistics_report.py`
- Modify: `backend/app/services/statistics_report_resource_service.py`
- Test: `backend/tests/test_additional_ministry_statistics.py`

- [ ] 写配置缺失、序列化/加密失败、HTTP 4xx、connect失败、read timeout/reset的失败测试。
- [ ] 增加带 `sent/category/request/response/evidence` 的transport异常和receipt元数据。
- [ ] 映射为 `failed/rejected/uncertain`；HTTP API分别稳定返回503/422/202，冲突仍为409/423。
- [ ] claim前只做不依赖快照的配置/目录预检；锁定新快照后完成序列化与加密，发送前错误不得进入uncertain。

### Task 5: Bounded SQL Snapshot and Streaming Archive

**Files:**
- Create: `backend/app/services/statistics_report_snapshot.py`
- Create: `backend/app/services/statistics_report_archive.py`
- Modify: `backend/app/services/statistics_report_resource_service.py`
- Modify: `backend/app/config.py`
- Test: `backend/tests/test_additional_ministry_statistics.py`

- [ ] 写SQL断言测试：`transfer_time`秒/毫秒范围在WHERE中过滤，按ID排序并 `limit+1`。
- [ ] 写硬上限失败测试和分页/`stream_results`测试。
- [ ] 用有界异步stream读取系统漏洞；关联查询按页；归档用 `tarfile.open(path, 'w:gz')` 直接写artifact。
- [ ] service只保留编排、仓储和状态机；兼容导出测试依赖的公共函数名。

### Task 6: Online Index Operations

**Files:**
- Modify: `backend/sql/vul.sql`
- Create: `backend/sql/ops/outbound_statistics_26_27_indexes.sql`
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/ops.md`
- Test: `backend/tests/test_additional_ministry_statistics.py`

- [ ] 写失败测试：主DDL不得含 `CREATE INDEX`；运维脚本必须使用 `CREATE INDEX CONCURRENTLY IF NOT EXISTS` 且无事务块。
- [ ] 从主DDL移出状态、sequence和 `sys_vulnerability(transfer_time,id)` 索引。
- [ ] 在运维脚本设置明确 `lock_timeout/statement_timeout`，文档注明逐条、独立事务执行和验证/回滚方式。
- [ ] 真实PG先执行幂等DDL两次，再逐条执行并验证并发索引脚本。

### Task 7: Final Verification

**Files:**
- Test: all touched Python/SQL/docs

- [ ] 用指定 `MINISTRY_TEST_PG_DSN` 跑全部统计测试，确认零skip。
- [ ] 跑两组共享回归和接口25baseline；接口25专属文件diff必须为空。
- [ ] 跑Ruff、`py_compile`、`git diff --check`、`.env.dev`状态检查和TODO/U16扫描。
- [ ] 输出改动文件、命令结果、运维SQL执行说明和遗留风险；不提交。
