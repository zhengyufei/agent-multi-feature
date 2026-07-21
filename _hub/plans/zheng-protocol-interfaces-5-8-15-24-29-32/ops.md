# 运维 - zheng-protocol-interfaces-5-8-15-24-29-32

记录必须在常规 code review 之外检查或执行的部署相关变更。

## 需要部署或重启的 Services

- `vul/backend`
- `cheng-mock-suite`（仅联调/验收环境）
- `cheng-acceptance-tests`（仅验收执行环境）

## 配置变更

`MINISTRY_SM2_PUBLIC_KEY` is required for interfaces 26/27 outbound reporting. It is
the ministry recipient public key used to wrap the per-request SM4 key; it is not the
provincial `SM2_PUBLIC_KEY`, `SM2_PRIVATE_KEY`, or the group key.

Configuration contract:

- Source the value from the ministry key-management channel and verify its fingerprint
  with the ministry through a separate approved channel before deployment.
- Supply an uncompressed SM2 public key as exactly 128 hexadecimal characters (`X || Y`).
  A standard optional `04` prefix is accepted, for 130 hexadecimal characters in total.
- Although this is a public key, its authenticity is security-sensitive. Store it in the
  deployment secret/configuration manager, restrict changes, and do not commit or log the
  value. Do not place the actual key in this handoff document.
- Inject it into the backend service environment as `MINISTRY_SM2_PUBLIC_KEY`. Restart all
  backend workers after changing it.

Example deployment assignment using a placeholder only:

```powershell
$env:MINISTRY_SM2_PUBLIC_KEY = '<ministry-issued-uncompressed-sm2-public-key>'
```

Run this check inside the deployed backend environment after all normal outbound settings,
including `UPSTREAM_BASE_URL` and the provincial signing key, have been injected:

```powershell
& '<feature-venv>\Scripts\python.exe' -c "from app.integrations.ministry_conn.client2 import preflight_strict_transport; preflight_strict_transport(); print('ministry outbound preflight passed')"
```

`preflight_strict_transport` validates presence, hexadecimal format, normalized length, the
other required outbound settings, and the writable artifact directory before a statistics
row is claimed. A missing or malformed key produces a deterministic `failed`, `sent=false`
result, issues no ministry HTTP request, and the report API returns HTTP 503. Correct the
configuration and retry the report; reconciliation is not required because nothing was sent.

## 数据变更

当前项目没有 Alembic migration 目录。`backend/sql/vul.sql` 以**空库完整安装**为主要用途；
不要把整份 `vul.sql` 直接当作旧库升级脚本。旧库唯一执行入口是
`backend/sql/ops/zheng_protocol_interfaces_feature_upgrade.sql`。该脚本用一个显式事务覆盖
接口 3/4、11/12、17-22、26/27 和 32 的字段、回填、小表索引及约束迁移；任一语句失败时
整次字段升级回滚。统计大表的 online index 不在该事务内，字段升级提交后再执行
`backend/sql/ops/outbound_statistics_26_27_indexes.sql`。先在一次性数据库演练并核对验证 SQL，
再进入目标环境；执行记录、执行人、数据库和结果必须写入 verify evidence。

### 旧库执行前检查

1. 在同一一致性点备份下列十张受影响表的结构和数据：`work_order`、`sys_vulnerability`、
   `sys_vul_password_dict`、`task`、`report_file_record`、`file_transfer_record`、
   `test_data_interaction`、`command_statistics`、`tas_statistics`、`sys_vul_statistics`。
   恢复演练必须把 `sys_vulnerability` 与 `sys_vul_password_dict` 成对恢复，避免丢失系统漏洞、
   口令字典 ID 和字典行号之间的关联。
2. 确认应用版本尚未开始写新字段；涉及字段类型调整时先停止写入。
3. 在一次性数据库用目标库结构和脱敏数据执行两遍
   `zheng_protocol_interfaces_feature_upgrade.sql`，确认第二遍无错误且数据未变化。
4. 检查 `file_transfer_record(order_id, file_id, file_chunk_id)` 无重复，检查统计表
   `sequence` 的非空值无重复。
5. 升级前导出 `v_work_order_detail` 和 `v_task_sys_vul` 的定义、owner、ACL、reloptions 和 comment；
   升级后逐项比较，不得用手工重建或只恢复表数据的方式覆盖这些对象属性。

### 应用顺序和 SQL 摘要

先停止 feature 涉及表的写入，从 `vul` 仓库根目录执行字段升级：

```powershell
psql -v ON_ERROR_STOP=1 -f backend/sql/ops/zheng_protocol_interfaces_feature_upgrade.sql
```

脚本启动时检查上述十张前置表（包括 `sys_vul_password_dict`）；缺表、非法历史
`discover_time`、唯一键冲突或锁超时都会使事务失败。只有看到最终 `COMMIT` 后才能进入
concurrent index 阶段。

1. **接口 3/4**：执行 `vul.sql` 中“接口3/4系统漏洞协议快照字段”块。
   它调整 `work_order` 的 `trans_id/src_tkt_procer/src_tkt_procer_dept` 长度，新增
   `eng_lst` 和上报状态/租约/回执字段；调整 `sys_vulnerability` 的协议标识、
   `transfer_time` 长度，并新增资产、地址、系统、设备、责任人和处置优先级字段。
   `discover_time` 的历史 epoch 转换必须先通过非法值检查，转换结果为北京时间无时区时间。
2. **接口 32**：脚本先增加 `report_file_record` 的业务 orderID、协议 fileID、状态、次数、
   摘要、错误、JSONB 回执、租约和更新时间字段，再执行下方 `uk_file_chunk` 原子迁移。
   不允许手工分成“先提交 DROP、再提交 ADD”两步。
3. **接口 11/12**：执行 `task.ministry_upload_status`、`ministry_upload_lease_token`、
   `ministry_upload_lease_until` 的幂等 DDL，再执行从历史 `file_data.ministry_upload.status`
   回填状态的受限 UPDATE。
4. **接口 17-22**：执行 `sys_vulnerability.protocol_remed_time`；
   `file_transfer_record.content_sha256/revision/revision_history`；以及
   `test_data_interaction` 的 sequence、尝试次数、租约、重试时间、文件等待截止、错误、
   `result_data JSONB`、更新时间、索引和 `(order_id,tst_type)` 唯一索引。所有新增无时区
   默认值使用 `CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai'`。
5. **接口 26/27**：执行 `OUTBOUND_STATISTICS_26_27_BEGIN/END` 块，先为
   `sys_vul_password_dict` 增加可空 `pwd_dict_id_row VARCHAR(64)`，再为
   `command_statistics`、`tas_statistics`、`sys_vul_statistics` 增加 sequence、上下文、
   状态、JSONB 请求/响应/快照/阶段证据、尝试 fencing、租约和上报时间字段；
   `sys_vul_statistics` 另增加冻结文件字段。旧关联行允许 `pwd_dict_id_row IS NULL`，不得编造
   行号回填；新建/更新系统漏洞的 API schema 要求关联项提交该字段且长度不超过 64。
   字段迁移成功后，再按本文件后半部分单独执行 concurrent 索引脚本。

### 三个高优先级 Tab 枚举数据升级

“下级平台日志上报、测试数据交互、业务统计上报”三个 Tab 的数字枚举由现有
`GET /api/enum-options` 统一提供。该接口读取 `enum_category` 和 `enum_option`，按分类
`code` 返回选项；前端启动后获取一次并按分类 `code` 缓存。通用选项字段 `code` 的响应
类型是字符串，例如 `"1020"`、`"25"`，前端向业务接口提交 `log_type`、`test_type`、
`interface_no` 等 integer 参数时必须转换为 number。

本 feature 使用独立的旧库增量脚本：

`backend/sql/ops/priority_tabs_enum_options_upgrade.sql`

脚本覆盖以下十个分类：

| 分类 code | 页面用途 | 目标码值 |
|---|---|---|
| `platform_log_type` | 平台日志类型、测试数据查询日志类型 | `1000..1090`，步长 `10` |
| `audit_action` | 日志执行动作、测试数据查询执行动作 | `1..15`、`101`、`102`、`201` |
| `platform_log_level` | 平台日志等级 | `1`、`2`、`3`、`255` |
| `platform_log_result` | 平台日志执行结果 | `0`、`1` |
| `tst_type` | 测试类型 | `1..6` |
| `test_data_status` | 测试数据处理状态 | `0..3` |
| `sys_vuln_status` | 系统漏洞状态 A.8 | `0`、`1`、`2`、`3`、`5`、`6`、`7`、`8`、`9`、`10` |
| `product_vuln_level` | 脆弱性级别 A.7 | `0..5` |
| `unscreened_reason` | 未排查原因 A.22 | `0..6`、`99` |
| `business_statistics_interface` | 业务统计子 Tab | `25`、`26` |

其中 `audit_action`、`tst_type`、`sys_vuln_status`、`product_vuln_level`、
`unscreened_reason` 是复用分类；其余五个是本页面新增分类。脚本只 UPSERT 目标码值，
不删除 `tst_type=99` 等其他页面可能使用的历史扩展选项。页面工作流字符串
`availableActions`、`completed`、`uncertain`、`failed` 不属于部委数字协议枚举，本次不入库。

日志等级的中文名称以本 feature 已确认的前后端目标文档为准：`1=监测告警`、
`2=运行事件`、`3=漏洞管理`、`255=其他/未知`。

#### 执行顺序

1. 先完成 `zheng_protocol_interfaces_feature_upgrade.sql` 并确认最终 `COMMIT`。
2. 按本文件后文要求完成必要的 concurrent index，并确认索引有效。
3. 在部署新后端代码前执行枚举升级：

```powershell
psql -v ON_ERROR_STOP=1 -f backend/sql/ops/priority_tabs_enum_options_upgrade.sql
```

4. 看到枚举脚本最终 `COMMIT` 后再更新代码并重启后端。
5. 携带正常登录态调用 `GET /api/enum-options`，确认响应中存在上述十个分类和中文选项。

`backend/sql/enum_data.sql` 和 `backend/sql/enum_data_1.sql` 是全量初始化资料，不是本 feature
的旧库升级入口；测试环境和生产环境都不得用它们替代上述独立增量脚本。

枚举脚本使用显式事务、表锁和唯一约束做幂等 UPSERT，并在提交前检查 10 个分类、70 个
目标选项及全部中文名称和排序。脚本还会兼容历史初始化脚本显式写入 ID 后序列未前移的情况，
但只允许向前推进序列，不会降低现有序列值。

#### 验证 SQL

先查看目标分类和选项；允许存在脚本未删除的历史扩展选项：

```sql
SELECT
    category.code AS category_code,
    category.name AS category_name,
    option.code AS option_code,
    option.name AS option_name,
    option.sort_order
FROM enum_category AS category
JOIN enum_option AS option ON option.category_id = category.id
WHERE category.code IN (
    'platform_log_type',
    'audit_action',
    'platform_log_level',
    'platform_log_result',
    'tst_type',
    'test_data_status',
    'sys_vuln_status',
    'product_vuln_level',
    'unscreened_reason',
    'business_statistics_interface'
)
ORDER BY category.code, option.sort_order, option.code;
```

确认没有重复分类或重复选项；以下两条查询都必须返回 0 行：

```sql
SELECT code, COUNT(*)
FROM enum_category
GROUP BY code
HAVING COUNT(*) > 1;

SELECT category_id, code, COUNT(*)
FROM enum_option
GROUP BY category_id, code
HAVING COUNT(*) > 1;
```

同一目标库连续执行两遍枚举升级脚本。每次执行后运行以下摘要查询，两次 `enum_digest`
必须一致：

```sql
SELECT md5(string_agg(
    concat_ws('|', category.code, category.name, option.code, option.name, option.sort_order),
    E'\n' ORDER BY category.code, option.sort_order, option.code
)) AS enum_digest
FROM enum_category AS category
JOIN enum_option AS option ON option.category_id = category.id
WHERE category.code IN (
    'platform_log_type',
    'audit_action',
    'platform_log_level',
    'platform_log_result',
    'tst_type',
    'test_data_status',
    'sys_vuln_status',
    'product_vuln_level',
    'unscreened_reason',
    'business_statistics_interface'
);
```

任一步报错、事务未提交、分类缺失、中文名称不一致或两次摘要不同，都必须停止代码部署。
保留数据库错误和验证结果，修复缺失约束、历史冲突或权限问题后从头重跑；不得手工跳过脚本
内部断言后继续上线。

#### 本地演练证据

2026-07-21 在本地 PostgreSQL 18.4 的 `dev_test_vul` 执行验证。执行前
`enum_category`、`enum_option` 均为空，但主键、分类 code 唯一约束、分类内选项 code
唯一约束和外键完整。枚举脚本连续执行两遍均提交成功；两次目标数据摘要均为
`dcdab24e5e2163073bbdd918ced6e02a`，最终为 10 个目标分类、70 个目标选项，重复分类和
重复选项均为 0。使用真实异步数据库 session 直接调用现有枚举服务函数后返回
`code=200`，十个分类全部存在，选项字段为 `id/category_id/code/name`，其中 `code` 为字符串。
验证只使用当前进程的本地配置覆盖，没有修改或写入任何密钥配置文件。

#### 回滚

应用回滚时默认保留这些枚举数据，因为它们是兼容性字典，且可能已经被其他页面缓存或引用。
五个复用分类不得整类删除。只有在前端和后端均已回滚、完成 `enum_category` 和 `enum_option`
备份、确认没有其他消费者后，才能对五个新增分类的删除操作另行评审；本 feature 不提供默认
破坏性删除脚本。

### 接口 32 原子唯一约束迁移

不同 orderID 可以复用同一个协议 `fileID`，唯一范围必须是
`(order_id, file_id, file_chunk_id)`。下面整个 `DO` 是一个事务；任一步失败都会回滚，
不会留下无唯一约束的已提交状态。以下逻辑已原样纳入
`zheng_protocol_interfaces_feature_upgrade.sql`，不要另行手工执行或拆分：

```sql
DO $$
DECLARE
    current_columns TEXT;
BEGIN
    SELECT string_agg(a.attname, ',' ORDER BY u.ordinality)
    INTO current_columns
    FROM pg_constraint c
    JOIN pg_class t ON t.oid = c.conrelid
    JOIN pg_namespace n ON n.oid = t.relnamespace
    JOIN unnest(c.conkey) WITH ORDINALITY AS u(attnum, ordinality) ON TRUE
    JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = u.attnum
    WHERE n.nspname = 'public'
      AND t.relname = 'file_transfer_record'
      AND c.conname = 'uk_file_chunk'
      AND c.contype = 'u';

    IF current_columns IS DISTINCT FROM 'order_id,file_id,file_chunk_id' THEN
        IF current_columns IS NOT NULL THEN
            ALTER TABLE file_transfer_record DROP CONSTRAINT uk_file_chunk;
        END IF;
        ALTER TABLE file_transfer_record
            ADD CONSTRAINT uk_file_chunk
            UNIQUE (order_id, file_id, file_chunk_id);
    END IF;
END $$;
```

### 验证 SQL

```sql
SELECT table_name, column_name, data_type, column_default
FROM information_schema.columns
WHERE table_schema = 'public'
  AND (
      (table_name = 'work_order' AND column_name IN ('eng_lst', 'report_status', 'report_receipt'))
      OR (table_name = 'sys_vulnerability' AND column_name IN ('protocol_remed_time', 'transfer_time', 'log_id_lst'))
      OR (table_name = 'sys_vul_password_dict' AND column_name = 'pwd_dict_id_row')
      OR (table_name = 'task' AND column_name LIKE 'ministry_upload_%')
      OR (table_name = 'report_file_record' AND column_name IN ('business_order_id', 'protocol_file_id', 'report_status', 'file_response_payload', 'metadata_response_payload'))
      OR (table_name = 'file_transfer_record' AND column_name IN ('content_sha256', 'revision', 'revision_history'))
      OR (table_name = 'test_data_interaction' AND column_name IN ('sequence', 'attempt_count', 'result_data', 'update_time'))
      OR (table_name IN ('command_statistics', 'tas_statistics', 'sys_vul_statistics') AND column_name IN ('sequence', 'status', 'request_payload', 'snapshot_payload', 'attempt_token', 'lease_until', 'update_time'))
  )
ORDER BY table_name, column_name;

SELECT string_agg(a.attname, ',' ORDER BY u.ordinality) AS uk_file_chunk_columns
FROM pg_constraint c
JOIN pg_class t ON t.oid = c.conrelid
JOIN pg_namespace n ON n.oid = t.relnamespace
JOIN unnest(c.conkey) WITH ORDINALITY AS u(attnum, ordinality) ON TRUE
JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = u.attnum
WHERE n.nspname = 'public'
  AND t.relname = 'file_transfer_record'
  AND c.conname = 'uk_file_chunk'
  AND c.contype = 'u';
```

第一条结果中的 `sys_vul_password_dict.pwd_dict_id_row` 必须是
`character varying`、最大长度 `64`、允许为空；证据字段必须是 `jsonb`，所有本 feature
新增无时区默认值必须包含 `Asia/Shanghai`。第二条必须返回
`order_id,file_id,file_chunk_id`。
`command_statistics` 还必须核对 `id=bigint`、`ctx_code=smallint`、`status_text=text`，以及
`work_order_data_obj/ex_rsn_lst/ex_rsn_num_lst` 均为 `jsonb`。ORM 使用相同 PostgreSQL 类型；
本 feature 的统计、设备状态、文件传输和测试数据 JSON 字段不得退回通用 `json`。

`pwd_dict_id_row` 的历史空值只做盘点，不作为脚本失败条件：

```sql
SELECT
    count(*) AS relation_rows,
    count(*) FILTER (WHERE pwd_dict_id_row IS NULL) AS legacy_rows_without_line_id
FROM sys_vul_password_dict;
```

记录查询结果用于恢复核对；不得把 NULL 批量替换成猜测的行号。

### 视图 owner / ACL 保护

字段宽度或类型需要调整时，升级脚本会临时重建 `v_work_order_detail` 或 `v_task_sys_vul`，并恢复
原定义、owner、非 owner grants（含 grant option）、reloptions 和 comment。升级前后分别保存
下列查询结果并逐项比较；发现差异时停止后续索引阶段，不要用默认 owner 或宽泛授权补齐：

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

## 文件和目录

- 接口32/33 文件通道复用 gate 已实现的 `/api/ministry/file` 存储、分片和解包目录。
- 测试生成的 request/response/evidence 写入 `verify/` 或 mock suite 自有 report 目录；不要提交临时二进制文件。

## 接口 16/28/29/30/31 出站状态机升级

旧库在部署本轮全量复核代码前，需从 `vul` 仓库根目录执行：

```powershell
psql -v ON_ERROR_STOP=1 -f backend/sql/ops/ministry_outbound_attempt_upgrade.sql
```

脚本在一个事务中创建 `ministry_outbound_attempt` 和
`ministry_outbound_attempt_item`，可重复执行。时间字段统一为北京时间无时区；
`(interface_no, idempotency_key)`、稳定 `order_id` 和活动资源均有唯一约束。

执行后验证：

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN ('ministry_outbound_attempt', 'ministry_outbound_attempt_item')
ORDER BY table_name;

SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename IN ('ministry_outbound_attempt', 'ministry_outbound_attempt_item')
ORDER BY indexname;
```

回滚应用版本时默认保留这两张证据表。只有确认不存在待发送、结果不确定或待对账记录，
并完成数据备份后，才允许依次删除 item 表和 attempt 表；不得在应用仍运行时直接删表。

## 生产密钥注入

生产环境必须通过部署平台或受控环境变量注入 `JWT_SECRET_KEY`、`PORTAL_SECRET`、`DB_PASSWORD` 和 `SM2_PRIVATE_KEY`。代码不再提供可用于生产的默认秘密；`APP_ENV=production` 时缺失任一必填项会拒绝启动。`SM2_GROUP_PRIVATE_KEY` 仅在本部署承担集团密文解密且持有对应私钥时配置。禁止把这些值写入仓库、启动命令历史、应用日志或验收证据，上线后按项目密钥托管流程执行轮换。

## Jobs / Schedules


本 feature 不要求新增周期性上报调度。接口29/30/31/32 的周期性上报如果后续需要，应另开运行调度 feature；本期只保留手动触发/fixture/mock-backed evidence。

接口17-22复用应用内测试数据后台 worker。worker 必须随 backend 启动，负责把已接收文件或已冻结查询任务从 `pending` 推进到 `running/completed/failed`；它不是周期性业务上报。部署后需检查启动日志，并分别验证“业务报文先到”和“文件先到”两种顺序均能完成。`SCHEDULER_ENABLED=false` 只关闭常规 scheduler，不能禁用该 worker。

本地系统矩阵默认只允许连接 loopback 且库名以 `codex_` 开头的专用克隆库，并在运行时关闭常规 scheduler。共享库或远程库必须显式设置 `CHENG_ACCEPT_ALLOW_SHARED_DB=1`，该开关只供人工确认后的受控环境使用，不能作为默认 CI 配置。

| Job | 变更 | 备注 |
|---|---|---|
| 测试数据交互 worker | 复用应用启动生命周期 | 处理接口17-22文件导入、查询导出和重试，不承担周期性上报 |

## 验证命令与最终结果

可复跑命令、专用数据库约束、最终计数和 run ID 统一以 [verify/EVIDENCE.md](verify/EVIDENCE.md#commands) 为准。所有 Python 测试使用 feature 共享 `.venv`；backend 全量通过 `_hub/scripts/run-feature-backend-pytest.ps1` 注入隔离数据库配置，不再使用早期 conda 环境。

最终 gate：Backend `1811 passed, 14 skipped`；Mock `373 passed`；Acceptance `345 passed, 49 skipped`；追加/原接口系统矩阵 `90/22 passed`；历史解析/系统重放 `7/14 passed`。

## 回滚清单

- [ ] 回滚 `vul` 中新增/修改的接口字段校验、业务落库、文件关联逻辑。
- [ ] 回滚 `cheng-mock-suite` 新增 fixtures、runner cases、合同校验。
- [ ] 回滚 `cheng-acceptance-tests` 新增 suites 或 markers。
- [ ] 数据库回滚遵循数据保留原则：先停止写入并备份新增字段，再部署不读取新字段的旧应用；
      只有确认不再需要回执、快照、租约、revision 和错误证据后，才允许单独评审 `DROP COLUMN`。
- [ ] `sys_vul_password_dict.pwd_dict_id_row` 保存配置类系统漏洞关联到口令字典具体行的证据。
      回滚旧应用时保留该列；如经单独评审必须删除，先成对备份并验证可恢复
      `sys_vulnerability` 与 `sys_vul_password_dict`，否则会永久丢失行级关联信息。
- [ ] 字符长度扩展不做缩短回滚；`discover_time` 类型转换不做破坏性逆转换，应从备份恢复。
- [ ] 数据恢复或回滚后重新比较 `v_work_order_detail`、`v_task_sys_vul` 的定义、owner、ACL、
      reloptions 和 comment；不得因表级恢复而降级原视图安全选项或授权边界。
- [ ] 接口 32 的新唯一约束通常保留；如必须恢复旧约束，先证明跨 orderID 没有复用 fileID，
      再在一个事务内替换约束。
- [ ] 统计索引可按后文 concurrent 命令独立回滚，不回滚字段数据。
- [ ] 所有执行、验证和回滚结果写入 verify evidence。
## 接口 26/27 统计索引

接口 26/27 的字段迁移继续使用 `backend/sql/vul.sql` 中
`OUTBOUND_STATISTICS_26_27` 段。大表索引独立使用
`backend/sql/ops/outbound_statistics_26_27_indexes.sql`，不得包在事务中。

执行前检查：

1. 查询 `tas_statistics.sequence` 和 `sys_vul_statistics.sequence` 的非空重复值，存在重复时先停止执行。
2. 检查 `pg_stat_activity` 中的长事务，确认并发建索引窗口。
3. 使用具备目标表索引权限的账号，并确认磁盘有足够临时空间。

执行方式：

1. 使用 `psql -v ON_ERROR_STOP=1 -f backend/sql/ops/outbound_statistics_26_27_indexes.sql`。
2. 脚本内每条 `CREATE INDEX CONCURRENTLY` 由自动提交会话独立执行，不能使用 `BEGIN`。
3. 脚本设置 `lock_timeout=5s`、`statement_timeout=30min`，超时后处理阻塞再重复执行。

执行后在 `pg_indexes` 核对 6 个索引，并在 `pg_index` 确认 `indisvalid=true`。
若并发创建中断留下 invalid 索引，使用 `DROP INDEX CONCURRENTLY` 删除对应 invalid
索引后重跑脚本。字段 DDL 与索引脚本均可重复执行。

`idx_sys_vulnerability_statistics_epoch_period` 是与接口 27 当前 `CASE + BIGINT`
过滤完全一致的表达式 partial index。若环境中存在旧
`idx_sys_vulnerability_statistics_period` 原始字符串索引，先保留它，待新索引通过
`EXPLAIN` 验证后再单独安排 concurrent 清理，避免升级期间出现性能空窗。

使用接口 27 相同的秒/毫秒双区间 `CASE` 查询执行 `EXPLAIN (COSTS OFF)`；计划必须包含
`idx_sys_vulnerability_statistics_epoch_period` 和 `Index Cond`，不能只出现对该表达式
的 `Filter`。同时用 `pg_get_indexdef` 核对定义中保留数字正则、`BIGINT` 转换和
表达式 `IS NOT NULL` partial predicate。

2026-07-15 本地一次性数据库实测（PostgreSQL `127.0.0.1:54321`，5000 条秒值、1 条毫秒值、
1 条非法字符串和 1 条 NULL）：计划为 `Bitmap Heap Scan -> BitmapOr -> 2 x Bitmap Index Scan
on idx_sys_vulnerability_statistics_epoch_period`；两个分支均显示 `Index Cond`，没有表达式
`Filter`。秒区间返回 100 行、毫秒区间返回 0 行，`Execution Time: 0.078 ms`。测试库随后
已删除；该耗时仅是本地证据，不作为生产性能承诺。

## Outbound Statistics Index Validation And Rollback

Dry-run the field migration, index creation, validation, rollback, and recreation in a
disposable PostgreSQL database before using the commands in a shared environment. Run
each concurrent index statement in its own autocommit operation; do not wrap these
commands in `BEGIN`.

Validate all six indexes after creation. `indisvalid` and `indisready` must both be true.
The two sequence indexes must remain partial unique indexes with the exact
`sequence IS NOT NULL` predicate, and the ledger period index must retain its
`is_deleted = false` predicate.

```sql
SELECT
    c.relname AS index_name,
    i.indisunique,
    i.indisvalid,
    i.indisready,
    pg_get_expr(i.indpred, i.indrelid) AS predicate
FROM pg_index AS i
JOIN pg_class AS c ON c.oid = i.indexrelid
WHERE c.relname IN (
    'idx_tas_statistics_status',
    'uq_tas_statistics_sequence',
    'idx_sys_vul_statistics_status',
    'uq_sys_vul_statistics_sequence',
    'idx_sys_vulnerability_statistics_epoch_period',
    'idx_ledger_log_statistics_period'
)
ORDER BY c.relname;
```

If validation finds a partial, invalid, or not-ready index, remove only the affected
index with the corresponding command below, then rerun the creation script. These are
also the exact index rollback commands:

```sql
DROP INDEX CONCURRENTLY IF EXISTS idx_tas_statistics_status;
DROP INDEX CONCURRENTLY IF EXISTS uq_tas_statistics_sequence;
DROP INDEX CONCURRENTLY IF EXISTS idx_sys_vul_statistics_status;
DROP INDEX CONCURRENTLY IF EXISTS uq_sys_vul_statistics_sequence;
DROP INDEX CONCURRENTLY IF EXISTS idx_sys_vulnerability_statistics_epoch_period;
DROP INDEX CONCURRENTLY IF EXISTS idx_ledger_log_statistics_period;
```

Index rollback does not roll back the `OUTBOUND_STATISTICS_26_27` field DDL. Removing
those columns can cause data loss for frozen snapshots, attempt fencing, evidence, and
report receipts. Treat field DDL rollback as a restore/migration operation: stop writers,
back up affected columns, deploy application code that no longer reads them, and only
then issue separately reviewed column drops. The legacy `file_payload` column remains
for historical rows but production list/detail/report paths do not load or write it.

## Interface 32 Historical Record Precheck

升级前检查历史 `report_file_record`。新上传文件名最长255字符；所有历史记录在上报前也会按当前接口32规则校验，非法记录返回422并标记 `invalid_local_state`，不会发送网络请求。

```sql
SELECT id, file_name, svc_type, data_type, object_id, reserved
FROM report_file_record
WHERE char_length(file_name) > 255
   OR (svc_type IN (1, 3, 4, 5, 6, 8, 9, 11, 12, 13)
       AND NULLIF(btrim(object_id), '') IS NULL)
   OR (svc_type <> -1 AND NULLIF(btrim(reserved), '') IS NOT NULL)
ORDER BY id;
```

上线前由业务人员补齐或作废命中记录，不直接批量猜测 `object_id`、`data_type` 或 `reserved`。
