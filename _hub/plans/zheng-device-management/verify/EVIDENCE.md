# 设备管理与 307 测试数据交互验证证据

日期：2026-07-06

## 实现范围

- `vul/backend`：补齐 `dataSubType=307` 的 `tstReqParams.tstType=1..6` 合同、服务校验、`tstResParams.tstProcRslt` 响应、文件 metadata 追踪、本地设备管理上报占位清理与可追踪本地 `order_id`。
- `cheng-mock-suite`：补齐 307 六类 fixture，并将 manifest 的 307 入口从单 fixture 扩展为六类 case。
- `cheng-acceptance-tests`：补齐 307 六类 acceptance contract 元数据；默认环境下 integration/PG 用例按既有开关跳过。

## TDD 红灯记录

- `vul/backend/tests/test_ministry_contract_templates.py`：新增 T5 接口矩阵和 307 六类合同断言后失败，暴露原合同仅覆盖 `tstType=1`。
- `cheng-mock-suite/tests/test_fixtures.py tests/test_cases.py tests/test_protocol_ministry_platform_manifest.py`：新增 307 六类 fixture/manifest 断言后失败，暴露 fixture 仅有 type 1 且 manifest 307 仍是单字符串。
- `vul/backend/tests/test_ministry_test_data_307_service.py`：新增服务行为断言后失败，暴露服务没有嵌套 `tstResParams`、没有缺字段校验、没有文件占位记录。
- `cheng-acceptance-tests/tests/blackbox/ministry/test_receive_contract.py`：新增 307 六类 acceptance 合同断言后失败，暴露 acceptance 仅有旧版 type 1 平铺样例。
- `vul/backend/tests/test_device_management_local_reporting.py`：新增无 TODO/占位、本地 `order_id`、不误报外联成功的断言后失败，暴露设备管理 API 内存在 `todo`、`xxx`、`xxxx` 占位和“已上报/上报成功”误导文案。
- Review Round 1 后新增红灯：
  - 文件类 307 metadata 缺字段必须业务失败并落 `TestDataInteraction(status=2)`。
  - `tstType=3/5/6` 响应必须携带 `responseFileInfoLst` 与 `degradation`。
  - 入站文件占位 `file_id` 必须避免跨 order 唯一键冲突。

## 当前通过项

- `vul/backend`: `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q`
  - 结果：`173 passed, 2 warnings`
  - 警告：依赖库 `sqlmodel`/Pydantic V2 deprecation，非本 feature 新增失败。
- `vul/backend` direct API: `conda run --no-capture-output -n vul-backend-py311 python -m pytest app/tests/api/miit_report_device_management -q`
  - 运行方式：先创建专用测试库 `dev_test_vul`，再用进程内临时 TCP 代理 `127.0.0.1:54321 -> 127.0.0.1:5432` 匹配 `app/tests/.env.local`；未跑在真实 `vul` 库上。
  - 结果：`97 passed, 2 warnings`
- `vul/backend` lint: `conda run --no-capture-output -n vul-backend-py311 python -m ruff check ...`
  - scoped 变更文件结果：`All checks passed!`
  - 全量 `python -m ruff check app tests` 结果：失败，当前仓库存在大量既有 lint 问题（本次输出 728 errors，主要在未触达的 `app/__init__.py`、`app/api/*`、`app/tests/api/vulnerability/*`、`app/tests/conftest.py` 等）。本 feature 未尝试批量修复全仓既存 lint。
- `cheng-mock-suite`: `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q`
  - 最近结果：`45 passed`
- `cheng-mock-suite`: `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/test_fixtures.py tests/test_cases.py tests/test_protocol_ministry_platform_manifest.py`
  - scoped 变更文件结果：`All checks passed!`
  - 全量 `python -m ruff check tests mock_ministry tools` 结果：失败，既有 `tools/*.py` 通过 `sys.path.insert` 后导入导致 5 个 E402；本 feature 未触达这些工具入口。
- `cheng-acceptance-tests`: `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q`
  - 结果：`17 passed, 4 skipped`
  - skip 原因：既有 `CHENG_ACCEPT_RUN_INTEGRATION` / `CHENG_ACCEPT_RUN_PG` 开关未启用。
- `cheng-acceptance-tests`: `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/common/ministry/cases.py tests/blackbox/ministry/test_receive_contract.py`
  - scoped 变更文件结果：`All checks passed!`
  - 全量 `python -m ruff check tests` 结果：`All checks passed!`
- `conflict-lint` 口径只读扫描：
  - 结论：`zheng-device-management` 未出现 migration、endpoint、contract tag 撞点。
  - 全局工作区另有 2 条非本 feature 冲突：`gate-ministry-entry-contract` 与 `zheng-protocol-interfaces-5-8-15-24-29-32` 同时声明 `POST /api/ministry/receive` 和 `POST /api/ministry/file`；本 feature 未修改该外部 feature。

## Review Loop 处理结论

- Round 1 发现 P1/P2，均已修复或转为已验证环境项，详见 `REVIEW_LOOP.md`。
- Round 2 仍发现 1 个 P2：direct API/OpenAPI/Schema 文案残留会误导为真实外联成功；已修复为本地语义并新增静态断言。
- Round 3 复核无 P0/P1/P2，满足 review loop stop 条件。
- 最终结论：PASS。
