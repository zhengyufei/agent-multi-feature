# 本地验收执行结果

- **Feature**：`zheng-device-management`
- **验证日期**：`2026-07-10`
- **解释规则**：不同套件的通过数独立记录，不能相加为同一套件结果。命令中的英文路径、环境变量和测试名保持不变，便于复现。

## 307 专项验证

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\test_ministry_contract_templates.py -q
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\test_ministry_test_data_307_service.py -q
```

实测结果：

```text
test_ministry_contract_templates.py: 38 passed, 2 warnings
test_ministry_test_data_307_service.py: 100 passed, 2 warnings
```

告警来自既有 SQLModel/Pydantic 弃用提示，不是本 feature 的失败。该组覆盖 307 六类 type、文件 metadata、别名冲突、失败审计、完整文件传输关联和持久化边界。

## 协议接收与回归验证

本地服务地址为 `http://127.0.0.1:8000`，使用隔离 PostgreSQL 验收环境。

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
$env:CHENG_ACCEPT_RUN_INTEGRATION='1'
$env:CHENG_ACCEPT_RUN_PG='1'
$env:CHENG_ACCEPT_BASE_URL='http://127.0.0.1:8000'
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\blackbox\ministry\test_receive_contract.py -q
```

实测结果：`47 passed`。原始逐用例结果见 [接收验收](docs/acceptance-round17-receive/summary.md)。其中包括 307 的六类协议契约与本地 PostgreSQL 持久化验证。

## 真实文件到 307 链路

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\blackbox\ministry\test_file_to_307_linkage.py -q
```

实测结果：`1 passed`。该用例真实发送加密 multipart 到 `/api/ministry/file`，确认 RECEIVE 文件记录和解压落盘后，再发送匹配的 307 请求并检查关联结果。完整证据见 [Round 18 文件关联](docs/acceptance-round18-file-to-307/summary.md)。

## 设备管理调用方契约

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
$env:CHENG_ACCEPT_RUN_INTEGRATION='1'
$env:CHENG_ACCEPT_RUN_PG='1'
$env:CHENG_ACCEPT_BASE_URL='http://127.0.0.1:8000'
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\common\device_management\test_live_api.py tests\blackbox\device_management\test_live_frontend_api.py -q
```

实测结果：`5 passed`。覆盖缺失 token、设备登记、策略、监控、事件和文件记录边界。该验证仅证明后端 API 调用方契约，不证明前端 UI。

## 数据库 DDL 验证

- 执行文件：[device_management_handoff.sql](sql/device_management_handoff.sql)
- 验证方式：在本地 PostgreSQL `dev_test_vul` 连续执行两次。
- 实测结果：两次均成功；`uk_mma_order`、`uk_file_chunk`、`uk_key_value_store_key` 均可查询到。
- 执行前应先按 feature 运维说明中的查询检查重复 orderID、重复分片键和重复 key。

## 静态检查与范围

- 变更范围的 ruff 检查通过。
- `git diff --check` 通过。
- 全量 ruff 的既有仓库问题另有基线记录，不作为本 feature 的失败项。
- 本报告不声明生产部委联调、真实业务文件导入、真实查询导出或前端 UI 验收。
