# 运维 - zheng-device-management

记录必须在常规 code review 之外检查或执行的部署相关变更。

## 需要部署或重启的 Services

- `vul`：如实现阶段修改后端 service、API、models 或 tests，需要重启后端进程验证。
- `cheng-mock-suite`：无需部署，作为外部 contract/mock 验证仓运行。
- `cheng-acceptance-tests`：无需部署，作为外部验收骨架运行。

## 配置变更

生产服务无新增配置键。设备管理 direct API 已收敛为本地事实操作，不触发部委外联；任何保留的部委 outbound 流程都必须显式配置已有的 `UPSTREAM_BASE_URL`，空值会在发请求前明确失败。验收工具对所有 PostgreSQL SQL（包括查询）执行目标保护：默认只允许 loopback 测试库；物理隔离的其他目标需要显式设置 `CHENG_ACCEPT_ALLOW_PG_WRITES=1`。该开关不属于生产服务配置。

需要沿用前置 gate 已验证的本地配置：

- PostgreSQL 可用。
- Redis 可用。
- 工信部加解密相关 settings 与 `gate-ministry-entry-contract` 保持一致。
- `ministry_message_audit`、`file_transfer_record`、`key_value_store` 的本 feature 必要增量 DDL 已固化到 `features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql`，由运维按目标环境流程执行；不要把全量 `vul.sql` 当作本 feature 运维交付件执行。

## 数据变更

本 feature 需要交付生产 DDL，已写入：

```text
features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql
```

影响表：

- `ministry_message_audit`
  - 补齐旧库可能缺失的审计/幂等字段。
  - 设置 `endpoint`、`status`、`replay_count`、`created_at`、`updated_at` 默认值。
  - 确保 `uk_mma_order(order_id)`，用于统一入口 orderID 幂等/重放审计。
- `file_transfer_record`
  - 补齐旧库可能缺失的 307/文件通道追踪字段。
  - 确保 `received_chunks` 为 `JSONB`。
  - 将 `object_id` 扩展为 `VARCHAR(1024)`，并确保 `file_id/order_id/file_name` 非空；存在空身份行时 SQL 会失败并要求运维先处理。
  - 确保 `uk_file_chunk(order_id, file_id, file_chunk_id)`，避免不同 orderID 的同名分片互相冲突。

运维执行前置检查：

```sql
-- 若返回记录，需先清洗重复 order_id，否则 uk_mma_order 会拒绝添加。
SELECT order_id, count(*)
FROM ministry_message_audit
WHERE order_id IS NOT NULL
GROUP BY order_id
HAVING count(*) > 1;

-- 若返回记录，需先清洗重复分片键，否则 uk_file_chunk 会拒绝添加。
SELECT order_id, file_id, file_chunk_id, count(*)
FROM file_transfer_record
WHERE order_id IS NOT NULL
  AND file_id IS NOT NULL
  AND file_chunk_id IS NOT NULL
GROUP BY order_id, file_id, file_chunk_id
HAVING count(*) > 1;

-- 若返回记录，需先补齐或清理文件身份，否则 NOT NULL 收紧会拒绝执行。
SELECT id, file_id, order_id, file_name
FROM file_transfer_record
WHERE file_id IS NULL OR order_id IS NULL OR file_name IS NULL;

-- If rows are returned, clean duplicate singleton keys before adding uk_key_value_store_key.
SELECT key, count(*)
FROM key_value_store
GROUP BY key
HAVING count(*) > 1;
```

幂等验证：

```sql
SELECT
    c.conname,
    t.relname AS table_name,
    string_agg(a.attname, ',' ORDER BY u.ordinality) AS columns
FROM pg_constraint c
JOIN pg_class t ON t.oid = c.conrelid
JOIN pg_namespace n ON n.oid = t.relnamespace
JOIN unnest(c.conkey) WITH ORDINALITY AS u(attnum, ordinality) ON TRUE
JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = u.attnum
WHERE n.nspname = 'public'
  AND c.conname IN ('uk_mma_order', 'uk_file_chunk', 'uk_key_value_store_key')
GROUP BY c.conname, t.relname
ORDER BY c.conname;

SELECT column_name, data_type, character_maximum_length, is_nullable
FROM information_schema.columns
WHERE table_name = 'file_transfer_record'
  AND column_name IN ('received_chunks', 'object_id', 'file_id', 'order_id', 'file_name');
```

本地验证结果：上述增量迁移片段已在 `localhost:54321/dev_test_vul` 连续执行两次，均成功。

## Jobs / Schedules

无新增定时任务。

| Job | 变更 | 备注 |
|---|---|---|
| `app/tasks/scheduler.py` | 只做现状盘点和必要测试，不默认改调度策略 | 原 handoff 中的 `scheduler_service.py` 路径不正确 |

## 验证命令

在 `features/zheng-device-management/vul/backend`：

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
conda run --no-capture-output -n vul-backend-py311 ruff check app tests
```

在 `features/zheng-device-management/cheng-mock-suite`：

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry tests tools
```

在 `features/zheng-device-management/cheng-acceptance-tests`：

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only
conda run --no-capture-output -n vul-backend-py311 python -m pytest -q
```

## 回滚清单

- [ ] 如需回滚本 feature DDL，先确认业务是否已依赖 orderID 幂等和文件分片追踪字段；默认建议通过代码回滚后保留兼容字段与唯一约束。
- [ ] 若运维确认必须回滚约束，可执行：

```sql
ALTER TABLE file_transfer_record DROP CONSTRAINT IF EXISTS uk_file_chunk;
ALTER TABLE ministry_message_audit DROP CONSTRAINT IF EXISTS uk_mma_order;
ALTER TABLE key_value_store DROP CONSTRAINT IF EXISTS uk_key_value_store_key;
```

- [ ] 字段级回滚不建议自动执行，避免删除已产生的审计与文件追踪数据；如必须回滚字段，需由 DBA 基于备份单独评估。
- [ ] 回滚 `vul` feature branch 代码即可撤销 307 和设备管理语义变更。
- [ ] 回滚 `cheng-mock-suite` fixtures/runner 只影响验证，不影响生产。
- [ ] 回滚 `cheng-acceptance-tests` skeleton 只影响验收，不影响生产。
