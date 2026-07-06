# 运维 - zheng-protocol-interfaces-5-8-15-24-29-32

记录必须在常规 code review 之外检查或执行的部署相关变更。

## 需要部署或重启的 Services

- `vul/backend`
- `cheng-mock-suite`（仅联调/验收环境）
- `cheng-acceptance-tests`（仅验收执行环境）

## 配置变更

当前计划不新增必需配置。implementation 阶段如果需要本地策略阈值，优先使用已有 settings；若新增配置，必须在本文件补充：

```yaml
ministry_policy_min_rept_perd: <seconds-or-hours>
ministry_policy_max_rept_num: <count>
```

## 数据变更

当前项目没有 Alembic migration 目录。implementation 阶段如果新增或修改表/字段，必须：

1. 更新 `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/sql/vul.sql`。
2. 在本节写出需要手工执行的 SQL 摘要。
3. 在 verify evidence 中记录目标环境是否已应用。

当前计划优先复用现有表：

- `work_order`
- `task` / detection task 相关表
- `policy_negotiation`
- `detection_tool`
- `platform_event`
- `device_status`
- `ledger_log` 及日志内容表
- `file_transfer_record`
- `ministry_message_audit`

Interface32/33 file correlation needs `file_transfer_record` chunk uniqueness scoped by `(order_id, file_id, file_chunk_id)`, so different orders may reuse the same protocol `fileID`. `backend/sql/vul.sql` updates `uk_file_chunk`. If a target environment already has the old constraint, apply equivalent DDL manually:

```sql
ALTER TABLE file_transfer_record DROP CONSTRAINT IF EXISTS uk_file_chunk;
ALTER TABLE file_transfer_record
  ADD CONSTRAINT uk_file_chunk UNIQUE (order_id, file_id, file_chunk_id);
```

## 文件和目录

- 接口32/33 文件通道复用 gate 已实现的 `/api/ministry/file` 存储、分片和解包目录。
- 测试生成的 request/response/evidence 写入 `verify/` 或 mock suite 自有 report 目录；不要提交临时二进制文件。

## Jobs / Schedules

本 feature 不要求新增周期性调度。接口29/30/31/32 的周期性上报如果后续需要，应另开运行调度 feature；本期只保留手动触发/fixture/mock-backed evidence。

| Job | 变更 | 备注 |
|---|---|---|
| 无 | 无 | 不新增定时任务 |

## 验证命令

`vul/backend`：

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
conda run --no-capture-output -n vul-backend-py311 ruff check <changed app/tests files>
```

`cheng-mock-suite`：

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
conda run --no-capture-output -n vul-backend-py311 ruff check <changed mock/test files>
```

`cheng-acceptance-tests`：

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only
conda run --no-capture-output -n vul-backend-py311 python -m pytest -q
```

## 回滚清单

- [ ] 回滚 `vul` 中新增/修改的接口字段校验、业务落库、文件关联逻辑。
- [ ] 回滚 `cheng-mock-suite` 新增 fixtures、runner cases、合同校验。
- [ ] 回滚 `cheng-acceptance-tests` 新增 suites 或 markers。
- [ ] 若修改 `backend/sql/vul.sql`，手工回滚目标环境 DDL，并在 verify evidence 中记录。
