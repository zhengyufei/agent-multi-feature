# 本地验收执行结果

- **Feature**：`zheng-device-management`
- **更新日期**：`2026-07-11`
- **口径**：不同测试套件独立记录，不能相加为同一套件结果；本地 mock、合同和 PostgreSQL 验收不等同生产部委联调。

## 后端协议与 307

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\test_ministry_contract_templates.py -q
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\test_ministry_test_data_307_service.py -q
```

实测结果：`38 passed`、`100 passed`。覆盖 307 六类 `tstType`、文件 metadata、别名冲突、失败审计、完整文件关联和持久化边界。

## 三仓回归

| 仓库 | 命令 | 结果 |
| --- | --- | --- |
| `vul/backend` | `python -m pytest tests -q` | `795 passed, 8 skipped` |
| `cheng-mock-suite` | `python -m pytest tests -q` | `61 passed` |
| `cheng-acceptance-tests` | `python -m pytest -q` | `100 passed, 20 skipped` |

`vul` 的 8 项 skip 是需要已启动服务的任务指令集成测试；验收仓的 20 项 skip 受显式 integration/PG 开关和外部夹具约束。它们不被计入通过数。

## 本地服务与 PostgreSQL

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
$env:CHENG_ACCEPT_RUN_INTEGRATION='1'
$env:CHENG_ACCEPT_RUN_PG='1'
$env:CHENG_ACCEPT_BASE_URL='http://127.0.0.1:8000'
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\blackbox\ministry\test_receive_contract.py tests\blackbox\ministry\test_file_to_307_linkage.py tests\common\device_management\test_live_api.py tests\blackbox\device_management\test_live_frontend_api.py -q
```

历史本地服务验收结果：`53 passed`，覆盖 307 收包、加密 multipart `/file -> 307` 文件关联，以及设备管理调用方 API 场景。该结果只证明本地服务和隔离 PostgreSQL 的验收闭环。

## 增量 DDL

- 执行文件：[device_management_handoff.sql](sql/device_management_handoff.sql)
- 当前脚本只包含两项 feature DDL：扩容 `object_id`，以及增加 `uk_key_value_store_key`。
- 不再将旧版“三表 bootstrap、补历史列、基线约束检测”的执行结果作为当前 feature 的 DDL 证据。
- 该操作应由运维在受控目标环境执行。

## 静态检查

- 变更范围的 ruff 检查通过。
- `git diff --check` 通过。
- 全量 ruff 的既有仓库问题另有基线记录，不作为本 feature 的失败项。
