# 追加部侧接口运维交付说明

- 范围: 接口 3、4、11、12、17、18、19、21、22、26、27
- 生产服务: `vul/backend`
- 辅助验收: `cheng-mock-suite`、`cheng-acceptance-tests`
- 本地证据: [REPORT.md](REPORT.md)
- 前端统一文档: [URL_REQUEST_RESPONSE.md](../../frontend-business-api/URL_REQUEST_RESPONSE.md)
- 追加接口分项附录: [FRONTEND_INTEGRATION_GUIDE.md](FRONTEND_INTEGRATION_GUIDE.md)
- 系统矩阵运行汇总: [system-matrix-summary.md](docs/system-matrix-summary.md)

## 1. 协议 URL 与方向

| 接口 | 方向 | 生产 URL |
| --- | --- | --- |
| 3、17、18、19、21、22 | 部到省 | 本系统 `POST /api/ministry/receive` |
| 17、18 的延迟文件 | 部到省 | 本系统 `POST /api/ministry/file` |
| 4、11、12 | 省到部 | `{UPSTREAM_BASE_URL}{UPSTREAM_ORDER_URL}` |
| 19、21、22 的导出文件 | 省到部 | `{UPSTREAM_BASE_URL}{UPSTREAM_FILE_URL}` |
| 26、27 | 省到部 | `{UPSTREAM_BASE_URL}{UPSTREAM_STAT_URL}` |
| 27 的前置任务和文件 | 省到部 | order URL + file URL |

前端不直接调用上表协议 URL。前端业务 URL 见 [URL 总表](FRONTEND_INTEGRATION_GUIDE.md#1-url-总表)。

## 2. 部署配置

目标环境至少核对以下变量，不要把真实值写入交付文档或提交到仓库：

| 配置 | 必需 | 说明 |
| --- | --- | --- |
| `DB_HOST/DB_PORT/DB_USER/DB_PASSWORD/DB_NAME` | 是 | PostgreSQL 连接 |
| `ORG_CODE/ISP_CODE/PLATFORM_CODE` | 是 | 省侧身份 |
| `UPSTREAM_BASE_URL` | 出站必需 | 部侧基础地址 |
| `UPSTREAM_ORDER_URL` | 是 | 默认 `/provinceAPI/provisionOrderMiit` |
| `UPSTREAM_FILE_URL` | 文件场景必需 | 默认 `/provinceAPI/fileMiit` |
| `UPSTREAM_STAT_URL` | 26/27 必需 | 默认 `/provinceAPI/businessStatistics` |
| `MINISTRY_SM2_PUBLIC_KEY` | 出站必需 | 部侧收件人公钥，128 位十六进制；可带 `04` 前缀 |
| `SM2_PUBLIC_KEY/SM2_PRIVATE_KEY` | 是 | 省侧密钥对 |
| `SM2_GROUP_PUBLIC_KEY` | 是 | 集团公钥 |
| `UPLOAD_DIR` | 是 | 文件和可审计制品目录，服务账户必须可写 |
| `MINISTRY_STATISTICS_MAX_TOTAL_BYTES` | 26/27 建议显式设置 | 统计归档目录总配额，默认 `10737418240` 字节（10 GiB） |

不要把本地 `.env.dev.local` 或任何测试 DSN 合入生产配置。项目约定 `.env.dev` 由团队维护测试环境值，本 feature 不携带本地覆盖。

出站预检：

```powershell
& '<venv>\Scripts\python.exe' -c "from app.integrations.ministry_conn.client2 import preflight_strict_transport; preflight_strict_transport(); print('ministry outbound preflight passed')"
```

预检失败时不得尝试接口 4/11/12/26/27。先修正地址、公钥格式、签名密钥和制品目录。

## 3. 数据库升级

当前项目没有 Alembic。旧库只执行本 feature 的运维脚本，禁止把整份 `backend/sql/vul.sql` 直接当升级脚本。

### 3.1 执行前

1. 在同一一致性点备份十张前置表：`work_order`、`sys_vulnerability`、`sys_vul_password_dict`、`task`、`report_file_record`、`file_transfer_record`、`test_data_interaction`、`command_statistics`、`tas_statistics`、`sys_vul_statistics`。
2. 恢复演练必须成对恢复 `sys_vulnerability` 与 `sys_vul_password_dict`，保留系统漏洞、口令字典 ID 和 `pwd_dict_id_row` 行号的关联。
3. 暂停写入这十张表，确认没有长事务。
4. 检查 `file_transfer_record(order_id,file_id,file_chunk_id)` 无重复。
5. 检查统计表非空 `sequence` 无重复。
6. 升级前记录 `v_work_order_detail` 和 `v_task_sys_vul` 的定义、owner、ACL、reloptions、comment，供升级后逐项比较。
7. 先在一次性克隆库执行两遍，第二遍必须无错误且数据不变化。

### 3.2 字段和约束

从 `vul` 仓库根执行：

```powershell
psql -v ON_ERROR_STOP=1 -f backend/sql/ops/zheng_protocol_interfaces_feature_upgrade.sql
```

脚本使用显式事务，启动时检查上述十张前置表，覆盖：

- 接口 3/4 工单与系统漏洞协议字段、工单关联和字段宽度；
- 接口 11/12 任务上传状态、租约和证据；
- 接口 17-22 interaction 状态、重试、制品、文件 revision；
- 接口 26/27 的 `sys_vul_password_dict.pwd_dict_id_row VARCHAR(64)`，以及统计快照、请求/响应、租约、fencing 和证据；
- 接口 32 共享文件记录字段及原子唯一约束迁移。

`pwd_dict_id_row` 对旧关联行保持可空；只盘点 NULL，不得编造行号回填。新建/更新系统漏洞的 API schema 要求 `password_dict_ids[].pwd_dict_id_row` 必填且最长 64。只有看到最终 `COMMIT` 才能进入索引阶段。

提交后核对新增列及历史空值：

```sql
SELECT data_type, character_maximum_length, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'sys_vul_password_dict'
  AND column_name = 'pwd_dict_id_row';

SELECT
    count(*) AS relation_rows,
    count(*) FILTER (WHERE pwd_dict_id_row IS NULL) AS legacy_rows_without_line_id
FROM sys_vul_password_dict;
```

第一条必须返回 `character varying`、`64`、`YES`。第二条只用于备份/恢复行数核对，NULL 数量不作为升级失败条件。

脚本在字段类型或宽度变更需要时会临时重建 `v_work_order_detail`、`v_task_sys_vul`，并恢复原定义、owner、非 owner grants（含 grant option）、reloptions 和 comment。升级后用下列查询与升级前基线逐项比较；发现差异时停止进入索引阶段，不得用默认 owner 或扩大授权修补：

```sql
SELECT
    c.relname,
    pg_get_viewdef(c.oid, true) AS view_definition,
    pg_get_userbyid(c.relowner) AS owner_name,
    c.relacl,
    c.reloptions,
    obj_description(c.oid, 'pg_class') AS view_comment
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND c.relname IN ('v_work_order_detail', 'v_task_sys_vul')
ORDER BY c.relname;
```

### 3.3 大表索引

```powershell
psql -v ON_ERROR_STOP=1 -f backend/sql/ops/outbound_statistics_26_27_indexes.sql
```

该脚本使用 `CREATE INDEX CONCURRENTLY`，不能包在手工 `BEGIN` 中。执行后确认六个索引 `indisvalid=true` 且 `indisready=true`。失败或留下 invalid 索引时，只删除对应索引后重跑，不回滚已提交字段数据。

完整 SQL 核对和回滚命令见 feature [ops.md](../../../ops.md)。

## 4. 数据落点

| 接口 | 主要表 | 关键证据 |
| --- | --- | --- |
| 3/4 | `work_order`、`work_order_sys_vul`、`sys_vulnerability` | 原始请求/响应、report 状态、尝试、租约、摘要 |
| 11/12 | `task`、`task_product_vul`、`task_password_dict`、`file_transfer_record` | 文件和业务阶段、回执、关联数据 |
| 17/18 | `test_data_interaction`、`file_transfer_record`、`warning_asset`、`sys_vulnerability` | 文件等待截止、导入结果、错误、revision |
| 19/21/22 | `test_data_interaction`、`file_transfer_record` | 查询条件、导出成员、SHA-256、上传阶段 |
| 26 | `tas_statistics` | 快照、请求/响应、attempt token、stage evidence |
| 27 | `sys_vul_statistics`、`sys_vul_password_dict`、关联统计源表 | ctx、口令字典行号、制品、前置任务、文件和业务阶段 |
| 全部 | `ministry_message_audit` | 外层、业务报文、ACK、路由和处理状态 |

本项目数据库时间约定为 **北京时间无时区时间**。本 feature 新增写入均按该约定处理；不要在 SQL 脚本中改为 UTC 默认值。

## 5. 运行时行为

### 5.1 ACK 与后台任务

- 接口 3 业务落库完成后才返回成功 ACK。
- 接口 17/18 允许 ACK 后 8 小时内补文件；后台 worker 等待文件并导入。
- 接口 19/21/22 先 ACK，随后后台冻结导出制品并上传文件。
- worker 状态持久化在数据库中，进程重启后会扫描 pending 和过期 running。

### 5.2 幂等与重试

- 重复 orderID、重复分片、重复完成通知不应重复业务行。
- `failed/rejected` 按业务规则重试；`uncertain` 禁止自动重发，必须人工对账。
- 有效租约期间并发上报返回 `409` 或 `423`。
- 工单页面不得覆盖接口 3 的目标状态，也不得填写接口 4 成功计数；成功计数由关联系统漏洞的实际状态派生。
- 任务页面只保存人工处置结果；协议身份、文件、状态和回执字段不可编辑，发送中、待对账或已完成任务返回 `409`。
- 运维不得直接把数据库状态改成 completed；使用受权限控制的 reconcile API 并保存部侧权威证据。

### 5.3 日志

项目组当前要求日志可用于问题重放，因此保留完整非敏感外层报文、解密后业务报文和响应报文。仍然禁止记录：

- `Authorization`、`Cookie`、`accessToken`；
- SM2 私钥、SM4 会话密钥；
- `X-Enc-Key`、`X-Enc-Key-G`、`X-Enc-Nonce`、认证标签的真实值。

测试证据中的这些头已做摘要化脱敏，不影响业务 payload 核对。

### 5.4 统计归档容量与清理

- 统计归档位于 `UPLOAD_DIR/ministry_statistics`；配额只统计名称为 `[0-9a-f]{64}.tar.gz` 的内容寻址归档。
- 默认上限为 10 GiB。建议按 70%、85%、95% 设置容量告警，并同时监控 `UPLOAD_DIR` 所在磁盘的剩余空间。
- 超限时接口 26/27 进入确定性失败，应用日志包含 `statistics archive directory byte limit ... exceeded`；不要把失败记录手工改成 completed。
- 并发生成时服务会创建 `.statistics-archive-<sha256>-<token>.pending` 预留标记。服务逻辑只清理超过 24 小时的失效标记；活跃标记存在时禁止人工删除对应归档。
- 任何被 `tas_statistics.snapshot_payload`、`sys_vul_statistics.snapshot_payload` 或 `command_statistics.snapshot_payload` 的 `archiveArtifact` 引用的归档都禁止删除。

清理前先用归档文件名中的 SHA-256 查询引用：

```sql
-- 将 :sha256 替换为 64 位小写十六进制摘要。
SELECT 'tas_statistics' AS source_table, id, sequence
FROM tas_statistics
WHERE snapshot_payload #>> '{archiveArtifact,sha256}' = :sha256
UNION ALL
SELECT 'sys_vul_statistics', id, sequence
FROM sys_vul_statistics
WHERE snapshot_payload #>> '{archiveArtifact,sha256}' = :sha256
UNION ALL
SELECT 'command_statistics', id, sequence
FROM command_statistics
WHERE snapshot_payload #>> '{archiveArtifact,sha256}' = :sha256;
```

只有查询返回 0 行、同 SHA-256 不存在 `.pending` 标记，并且已进入维护窗口或停止统计 worker 时，才允许删除该归档。删除后重新执行查询并保留文件清单、摘要、操作者和时间作为审计证据。

需要扩容时，先核算磁盘容量和保留周期，再提高 `MINISTRY_STATISTICS_MAX_TOTAL_BYTES` 并重启或按部署方式重新加载服务配置。不要通过改名文件绕过配额。

该行为由以下自动化用例约束：

- `test_statistics_archive_directory_total_quota_blocks_new_artifact`
- `test_sql_repository_deletes_only_controlled_unreferenced_statistics_archive`
- `test_pending_statistics_archive_reservation_blocks_concurrent_cleanup`

## 6. 上线后 smoke

1. 调用健康检查并确认后端已连接目标 PostgreSQL。
2. 执行出站预检。
3. 用部侧历史或批准的测试 orderID 发送一条接口 3；确认 ACK、工单、系统漏洞关联和审计记录。
4. 页面读取并保存该工单，触发接口 4；确认部侧回执及本地 report 状态。
5. 各创建一条接口 11、12 草稿，关联一条测试数据，确认文件先行和业务上报。
6. 发送接口 17/18 ACK 后延迟文件样例，确认 worker 完成且重复分片不重复导入。
7. 发送接口 19/21/22 查询，确认后台导出、文件映射和回执。
8. 各创建接口 26、27 草稿；接口 27 至少验证一个无文件 ctx 和一个文件 ctx。
9. 检查 `ministry_message_audit`、业务表、文件记录和应用日志可按 orderID 串联。

请求和响应样例位于本目录 [requests](requests/) 与 [responses](responses/)；系统级数据库观察位于 [evidence](evidence/)。

## 7. 本地复跑

使用 feature 共享 venv，不使用裸 `python`：

```powershell
$python = 'D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe'

# mock
Set-Location '...\cheng-mock-suite'
& $python -m pytest -q

# acceptance 离线合同
Set-Location '...\cheng-acceptance-tests'
& $python -m pytest -q

# 追加接口真实 HTTP + PG 矩阵
& $python tools\run_additional_ministry_system_matrix.py
```

系统矩阵环境和结果见 [system-matrix-summary.md](docs/system-matrix-summary.md)；各接口数据库观察位于 [evidence](evidence/)。

## 8. 回滚

1. 先停止新版本写入并保存本次新增字段中的请求、响应、快照、租约和制品证据。
2. 部署不读取新字段的旧应用。
3. 不缩短已扩展的字符串字段，不破坏性逆转时间字段，不直接删除证据列。
4. concurrent 索引可按 [ops.md](../../../ops.md) 中的精确 `DROP INDEX CONCURRENTLY` 单独回滚。
5. 文件唯一约束通常保留；若必须恢复旧约束，先证明没有跨 orderID 复用 fileID。
6. `sys_vul_password_dict.pwd_dict_id_row` 通常保留；如必须删除，先成对备份并演练恢复 `sys_vulnerability` 与 `sys_vul_password_dict`，否则会丢失配置类漏洞的口令字典行级关联。
7. 恢复或回滚后重新比较 `v_work_order_detail`、`v_task_sys_vul` 的定义、owner、ACL、reloptions 和 comment，不得降低原视图安全选项或授权边界。

本交付目录不生成 ZIP，由项目负责人按运维渠道手工打包。
