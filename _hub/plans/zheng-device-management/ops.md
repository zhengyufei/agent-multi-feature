# 运维 - zheng-device-management

记录必须在常规 code review 之外检查或执行的部署相关变更。

## 需要部署或重启的 Services

- `vul`：如实现阶段修改后端 service、API、models 或 tests，需要重启后端进程验证。
- `cheng-mock-suite`：无需部署，作为外部 contract/mock 验证仓运行。
- `cheng-acceptance-tests`：无需部署，作为外部验收骨架运行。

## 配置变更

无新增配置。

需要沿用前置 gate 已验证的本地配置：

- PostgreSQL 可用。
- Redis 可用。
- 工信部加解密相关 settings 与 `gate-ministry-entry-contract` 保持一致。
- `ministry_message_audit` DDL 已按前置 feature 的 `ops.md` 应用到目标环境。

## 数据变更

默认无新增生产 DDL。

如果 T1/T2 证明 `TestDataInteraction`、`FileTransferRecord` 或设备管理模型缺少必要字段，必须先补充本文件，写明：

```sql
-- 当前无计划内 DDL。
-- 如后续补充，需包含 apply SQL、rollback SQL、影响表、幂等检查方式。
SELECT 1;
```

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

- [ ] 确认无新增 DDL；如新增过 DDL，执行本文件后续补充的 rollback SQL。
- [ ] 回滚 `vul` feature branch 代码即可撤销 307 和设备管理语义变更。
- [ ] 回滚 `cheng-mock-suite` fixtures/runner 只影响验证，不影响生产。
- [ ] 回滚 `cheng-acceptance-tests` skeleton 只影响验收，不影响生产。
