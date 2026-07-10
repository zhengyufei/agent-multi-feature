# 设备管理与 307 测试数据交互验证证据

## 2026-07-10 Review Loop Fix Verification

- Backend scoped ruff:
  - `python -m ruff check app/api/miit_report_device_management_api.py app/models/key_value_store.py app/tests/api/miit_report_device_management/test_key_value_singletons.py`
  - Result: `All checks passed!`
- Acceptance scoped ruff:
  - `python -m ruff check tests/common/device_management/live_api.py tests/common/device_management/test_live_api.py`
  - Result: `All checks passed!`
- SQL handoff safety:
  - `rg "\bDROP\b|DROP TABLE|DROP COLUMN|DROP CONSTRAINT" sql/zheng_device_management_handoff.sql`
  - Result: no matches.
  - `sql/zheng_device_management_handoff.sql` applied twice to `127.0.0.1:5432/dev_test_vul`; both runs returned `migration run 1: ok`, `migration run 2: ok`.
- Backend default collection:
  - `python -m pytest --collect-only -q`
  - Result: `testpaths: app/tests, tests`; `711 tests collected`.
- Device-management direct API:
  - `python -m pytest app/tests/api/miit_report_device_management -q`
  - Result: `97 passed, 3 skipped, 2 warnings`.
  - Skips are expected after `uk_key_value_store_key` exists; the three legacy-duplicate tests were run before the migration and passed (`3 passed, 2 warnings`).
- Restored/replaced vulnerability regression coverage:
  - `python -m pytest app/tests/api/vulnerability/test_delete_product_vulnerability.py app/tests/api/vulnerability/test_get_product_vulnerability_full.py -q`
  - Result: `6 passed, 2 warnings`.
- 307/gate focused backend tests:
  - `python -m pytest tests/test_ministry_audit_replay.py tests/test_ministry_file_endpoint.py tests/test_ministry_test_data_307_service.py -q`
  - Result: `131 passed, 2 warnings`.
- Live frontend acceptance with explicit JWT secret:
  - Backend service: `http://127.0.0.1:8000`, PID `47812`, `JWT_SECRET_KEY=[redacted]`.
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
  - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, `CHENG_ACCEPT_JWT_SECRET=[redacted]`, `CHENG_ACCEPT_PGHOST=127.0.0.1`, `CHENG_ACCEPT_PGPORT=5432`, `CHENG_ACCEPT_PGUSER=postgres`, `CHENG_ACCEPT_PGPASSWORD=[redacted]`, `CHENG_ACCEPT_PGDATABASE=dev_test_vul`.
  - Result: `5 passed in 0.94s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/20260710_063007/summary.md`.

## 2026-07-10 Review Loop Round 5 Fix Verification

- Targeted review-loop regressions:
  - Initial red run failed on duplicate KV read-side deletion, missing 307 request `fileInfoLst`, loose `tstType` coercion, and audit unique-race recovery.
  - Fixed run: `python -m pytest app/tests/api/miit_report_device_management/test_key_value_singletons.py::test_singleton_lookup_reports_duplicates_without_deleting_rows tests/test_ministry_contract_templates.py::test_ministry_contract_test_data_routes_cover_tst_types tests/test_ministry_test_data_307_service.py::test_test_data_307_rejects_non_integer_tst_type tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_audit_replay.py::test_received_audit_unique_race_rechecks_existing_audit -q`
  - Result: `13 passed, 2 warnings`.
- Backend scoped ruff:
  - `python -m ruff check app/api/miit_report_device_management_api.py app/services/data_transfer_service.py app/integrations/ministry_conn/services/audit.py app/tests/api/miit_report_device_management/test_key_value_singletons.py tests/test_ministry_test_data_307_service.py tests/test_ministry_contract_templates.py tests/test_ministry_audit_replay.py tests/ministry_contract_templates.py`
  - Result: `All checks passed!`
- 307, file, dispatcher, and audit focused backend set:
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py -q`
  - Result: `240 passed, 2 warnings`.
- Device-management direct API:
  - `python -m pytest app/tests/api/miit_report_device_management -q`
  - Result: `98 passed, 3 skipped, 2 warnings`.
  - Skip reason: current local PG already has `uk_key_value_store_key`, so three legacy duplicate-insert tests skip; the helper regression still verifies read paths report duplicates without deleting rows.

## 2026-07-10 Review Loop Round 6 Fix Verification

- Targeted review-loop regressions:
  - Initial red checks failed on `svc_type=307`, loose DB-bound metadata validation, `dataType` coercion/truncation, default chunk `2/1`, and token refresh `MultipleResultsFound`.
  - Fixed run: `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_types_create_file_transfer_placeholders tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_defaults_each_entry_to_single_chunk tests/test_ministry_token_manager.py::test_refresh_token_reports_duplicate_device_info_without_upstream_call -q`
  - Result: `19 passed, 2 warnings`.
- Backend scoped ruff:
  - `python -m ruff check app/services/data_transfer_service.py app/integrations/ministry_conn/token_manager.py tests/test_ministry_test_data_307_service.py tests/test_ministry_token_manager.py tests/ministry_contract_templates.py`
  - Result: `All checks passed!`
- 307, file, dispatcher, audit, and token focused backend set:
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py -q`
  - Result: `249 passed, 2 warnings`.
- Device-management direct API:
  - `python -m pytest app/tests/api/miit_report_device_management -q`
  - Result: `98 passed, 3 skipped, 2 warnings`.
- Live frontend acceptance:
  - Backend service restarted on `http://127.0.0.1:8000`, PID `5712`, with local PG `127.0.0.1:5432/dev_test_vul`, local Redis host override, scheduler disabled, and explicit `JWT_SECRET_KEY=[redacted]`.
  - Live DB prepared with `SQLModel.metadata.create_all()` plus `sql/zheng_device_management_handoff.sql`; verified `uk_file_chunk`, `uk_key_value_store_key`, and `uk_mma_order`.
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
  - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, `CHENG_ACCEPT_JWT_SECRET=[redacted]`, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`, `CHENG_ACCEPT_PGHOST=127.0.0.1`, `CHENG_ACCEPT_PGPORT=5432`, `CHENG_ACCEPT_PGUSER=postgres`, `CHENG_ACCEPT_PGPASSWORD=[redacted]`, `CHENG_ACCEPT_PGDATABASE=dev_test_vul`.
  - Result: `5 passed in 0.97s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/20260710_081819/summary.md`.

## 2026-07-10 Review Loop Round 7 Fix Verification

- Targeted review-loop regressions:
  - Initial red checks failed on partial `fileChunkID=2` metadata creating `2/1`, explicit nulls bypassing `svcType/fileTotalChunk/fileChunkID` defaults, and live receive integration not listing 307 smoke cases.
  - Fixed backend run: `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_normalizes_null_chunk_defaults -q`
  - Result: `16 passed, 2 warnings`.
  - Fixed acceptance meta run: `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_live_integration_cases_include_307_smoke -q`
  - Result: `1 passed`.
- Scoped ruff:
  - Backend: `python -m ruff check app/services/data_transfer_service.py tests/test_ministry_test_data_307_service.py`
  - Acceptance: `python -m ruff check tests/blackbox/ministry/test_receive_contract.py`
  - Result: both `All checks passed!`
- Backend focused sets:
  - `python -m pytest tests/test_ministry_test_data_307_service.py tests/test_ministry_contract_templates.py -q`
  - Result: `69 passed, 2 warnings`.
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py -q`
  - Result: `251 passed, 2 warnings`.
- Acceptance receive contract:
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
  - Result: `29 passed, 3 skipped`.
- Live receive 307 smoke:
  - Backend service restarted on `http://127.0.0.1:8000`, PID `39604`, with local PG/Redis overrides and scheduler disabled.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_integration -q`
  - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_JWT_SECRET=[redacted]`, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`.
  - Result: `3 passed`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/20260710_084357/summary.md`.
- Device-management direct and live frontend:
  - `python -m pytest app/tests/api/miit_report_device_management -q`
  - Result: `98 passed, 3 skipped, 2 warnings`.

## 2026-07-10 Review Loop Round 8 Fix Verification

- Accepted reviewer issues:
  - Live 307 smoke only proved the encrypted outer ACK, not the inner 307 business result.
  - 307 file metadata accepted unbounded `fileInfoLst` fan-out and oversized source `fileID/fileMD5` values before DB placeholder writes.
- Backend changes:
  - `DataTransferService` now rejects `fileInfoLst` longer than `settings.MINISTRY_FILE_MAX_CHUNKS`.
  - 307 source `fileID` and `fileMD5` are bounded to 64 chars before `FileTransferRecord` creation.
- Acceptance changes:
  - Added PG-backed `assert_test_data_307_persistence_contract(...)` for live receive verification.
  - Added 307 live business integration checks for `tstType=1` and `tstType=3`; these assert `test_data_interaction.tst_proc_rslt=0`, `status=1`, expected `tst_type`, and type-specific file metadata.
- Red checks:
  - Backend 307 fan-out/source identity tests failed before implementation by creating placeholder rows.
  - Acceptance 307 persistence helper test failed before implementation because the helper did not exist.
- Verification:
  - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_rejects_too_many_file_infos tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_rejects_oversized_source_identity -q`
    - Result: `3 passed, 2 warnings`.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_rejects_inner_business_failure tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_requires_response_file_for_query_type -q`
    - Result: `2 passed`.
  - `python -m ruff check app/services/data_transfer_service.py tests/test_ministry_test_data_307_service.py`
    - Result: `All checks passed!`.
  - `python -m ruff check tests/common/ministry/live_requests.py tests/blackbox/ministry/test_receive_contract.py`
    - Result: `All checks passed!`.
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py -q`
    - Result: `254 passed, 2 warnings`.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
    - Default result: `31 passed, 5 skipped`.
    - With `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, local PG env, and report dir `reports/round8_receive_307_business_final`: `36 passed in 1.13s`.
  - `python -m pytest tests -q` in `cheng-acceptance-tests`
    - Result: `67 passed, 11 skipped`.
  - `python -m pytest app/tests/api/miit_report_device_management -q`
    - Result: `98 passed, 3 skipped, 2 warnings`.
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
    - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`, explicit local PG env, `CHENG_ACCEPT_JWT_SECRET=[redacted]`, report dir `reports/round8_live_frontend_final`.
    - Result: `5 passed in 1.06s`.
- Live service and DB:
  - Backend restarted on `http://127.0.0.1:8000`, PID `14132`.
  - DB prepared with `cheng-acceptance-tests/tools/prepare_device_management_local_pg.py` plus `vul/backend/sql/zheng_device_management_handoff.sql`.
  - Verified tables: `platform`, `ministry_message_audit`, `key_value_store`, `platform_event`, `test_data_interaction`.
  - Verified constraints: `uk_file_chunk`, `uk_key_value_store_key`, `uk_mma_order`.
- Environment note:
  - `vul/backend/app/tests/conftest.py` drops all SQLModel tables at direct API session teardown. When direct API and live service tests share `dev_test_vul`, run direct API first, then re-prepare PG and restart the live service before final live acceptance.
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
  - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, `CHENG_ACCEPT_JWT_SECRET=[redacted]`, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`, `CHENG_ACCEPT_PGHOST=127.0.0.1`, `CHENG_ACCEPT_PGPORT=5432`, `CHENG_ACCEPT_PGUSER=postgres`, `CHENG_ACCEPT_PGPASSWORD=[redacted]`, `CHENG_ACCEPT_PGDATABASE=dev_test_vul`.
  - Result: `5 passed in 1.12s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/20260710_084410/summary.md`.

## 2026-07-09 本地服务前端联调验收增量

- 执行计划：`_hub/plans/zheng-device-management/local-service-frontend-acceptance-plan.md`。
- 详细证据：`_hub/plans/zheng-device-management/verify/local-mock-interface-report/docs/local-service-frontend-acceptance-20260709.md`。
- 本地服务：`http://127.0.0.1:8000`，PID `30196`，使用 PostgreSQL `127.0.0.1:5432/dev_test_vul`，关闭 scheduler。
- DB 准备：`tools/prepare_device_management_local_pg.py` 已确保 SQLModel 表、gate/file audit 唯一约束、`received_chunks` JSONB 和 replay seed。
- 正式 DDL：`features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql` 已补充对应旧库增量 ALTER/DO block，`ops.md` 已记录运维执行和回滚说明；全量 `vul.sql` 不作为本 feature 运维执行交付件。
- PG placeholder 探针准备后结果：`2 passed in 1.01s`。
- Live-only 前端黑盒验收：`tests/blackbox/device_management/test_live_frontend_api.py`，结果 `3 passed in 1.41s`。
- 开启 live 与 PG 的完整 acceptance：`70 passed, 1 skipped in 2.45s`。
- 剩余 skip：既有 ministry 加密文件集成路径需要真实 `CHENG_ACCEPT_FILE_REQ_MSG_CNT` 与 `CHENG_ACCEPT_X_ENC_*` fixture，不属于设备管理 direct API 通过条件。
- 前端结论：现有 `/api/miit-report/device-management/*` 接口足够本次模拟前端场景，本 feature 不需要新增前端-facing 接口。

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
- `vul/backend/tests/test_device_management_local_reporting.py`：新增无占位词、本地 `order_id`、不误报外联成功的断言后失败，暴露设备管理 API 内存在占位词和“已上报/上报成功”误导文案。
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

## 2026-07-09 交付包与复核增量

- 新增当前 feature 交付包：`_hub/plans/zheng-device-management/verify/local-mock-interface-report/`。
- 新增流程计划与执行记录：`_hub/plans/zheng-device-management/local-mock-interface-report-plan.md`。
- 将 307 六类测试数据交互从历史回归矩阵提升为当前交付矩阵：
  - `cheng-mock-suite/fixtures/protocol_ministry_platform/manifest.json` 中 `test_data_307_tst_type_1..6` 已移入 `delivery_send_cases`。
  - `cheng-acceptance-tests/tests/common/ministry/cases.py` 中接口 17-22 已标为 `delivery` / `L3 business evidence`。
  - TDD 红灯：mock manifest 1 failed，acceptance 分类 2 failed，失败原因均为 307 仍在 regression。
  - TDD 绿灯：mock manifest 1 passed，acceptance 分类 2 passed。
- 最新验证结果：
  - `vul/backend` focused：`128 passed, 2 warnings`。
  - `vul/backend` full：`410 passed, 2 warnings`。
  - `cheng-mock-suite` full：`58 passed`。
  - `cheng-acceptance-tests` full：`64 passed, 4 skipped`。
  - scoped ruff：backend、mock-suite、acceptance-tests 均 `All checks passed!`。
- direct API 复核：
  - 首次运行时 `app/tests/.env.local` 指向 `localhost:54321/dev_test_vul`，而本机 PostgreSQL 监听在 `localhost:5432`，因此 setup 阶段连接拒绝。
  - 确认 `dev_test_vul` 在 `localhost:5432` 可用后，启动临时 `127.0.0.1:54321 -> 127.0.0.1:5432` 代理复跑。
  - 复跑结果：`97 passed, 2 warnings`。
  - 代码评审结论：现有 `/miit-report/device-management/*` direct API 足够当前前端对接；本 feature 不需要新增前端接口。
- acceptance PG placeholder 复核：
  - 默认 `64 passed, 4 skipped` 中有 2 个 `requires_pg` 白盒探针，需显式 `CHENG_ACCEPT_RUN_PG=1` 才会运行。
  - 首次显式运行时探针按默认发现逻辑指向 `192.168.1.201:5432` 并超时。
  - 显式覆盖到本地 `127.0.0.1:5432/dev_test_vul` 后能连接，但 2 个用例失败：本地库缺少 `ministry_message_audit.uk_mma_order(order_id)` 与 `file_transfer_record.uk_file_chunk(order_id,file_id,file_chunk_id)` 前置 DDL 约束。
  - 该失败属于前置 gate/file DDL 准备问题，不是本次 direct API 97 个测试的问题。
- 功能边界：
  - 307 的 `tstType=1..6` 已完成协议/本地 contract/mock/acceptance 覆盖。
  - 307 尚未声明真实文件解析、真实漏洞数据导入、真实日志查询导出、真实系统漏洞导出或生产部委联调闭环。

## 2026-07-10 Review Loop Round 9 Fix Verification

- Accepted reviewer issues:
  - `/api/ministry/upload` mock receiver was exposed in normal runtime and JWT-exempt.
  - 307 persisted raw unknown metadata into `file_data` and `data_content`.
  - Token refresh debug logs included upstream response bodies that may contain `accessToken` (P3, fixed as narrow safety cleanup).
- Backend changes:
  - Removed `/api/ministry/upload` from static exempt URL config and made JWT exemption conditional on `TEST_MODE`.
  - Mock upload endpoint now returns 404 unless `settings.TEST_MODE` is true.
  - `UPSTREAM_BASE_URL` default now fails closed with an empty value instead of localhost.
  - 307 persistence now stores normalized file metadata and bounded audit/error context instead of raw unknown payload keys.
  - Token refresh debug logging omits request and response bodies.
- Red checks:
  - 307 unknown sentinel metadata persisted before implementation.
  - Mock upload endpoint was public and callable with `TEST_MODE=false` before implementation.
  - Token debug log contained `super-secret-access-token` before implementation.
- Verification:
  - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_persists_normalized_metadata_without_unknown_keys tests/test_ministry_test_data_307_service.py::test_test_data_307_failure_persists_bounded_error_context_without_unknown_payload -q`
    - Result: `2 passed, 2 warnings`.
  - `python -m pytest tests/test_ministry_dispatcher_routing.py::test_ministry_upload_mock_is_not_public_when_test_mode_false tests/test_ministry_dispatcher_routing.py::test_ministry_upload_mock_endpoint_disabled_when_test_mode_false -q`
    - Result: `2 passed, 2 warnings`.
  - `python -m pytest tests/test_ministry_token_manager.py -q`
    - Result: `2 passed, 2 warnings`.
  - `python -m pytest tests/test_ministry_test_data_307_service.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_token_manager.py -q`
    - Result: `84 passed, 2 warnings`.
  - `python -m ruff check app/config.py app/middleware/jwt_middleware.py app/integrations/ministry_conn/routers/inbound.py app/integrations/ministry_conn/token_manager.py app/services/data_transfer_service.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_test_data_307_service.py tests/test_ministry_token_manager.py`
    - Result: `All checks passed!`.
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py -q`
    - Result: `259 passed, 2 warnings`.
  - `python -m pytest app/tests/api/miit_report_device_management -q`
    - Result: `98 passed, 3 skipped, 2 warnings`.
  - Live DB preparation:
    - `python tools/prepare_device_management_local_pg.py` with local PG env: `uk_file_chunk`, `uk_mma_order`, and replay seed verified.
    - Applied `vul/backend/sql/zheng_device_management_handoff.sql` to `127.0.0.1:5432/dev_test_vul`.
  - Live service:
    - Backend restarted on `http://127.0.0.1:8000`, PID `33124`, with local PG/Redis overrides, scheduler disabled, and `JWT_SECRET_KEY=[redacted]`.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
    - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, local PG env, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`, report dir `reports/round9_receive_final`.
    - Result: `36 passed in 1.08s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/round9_receive_final/summary.md`.
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
    - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, local PG env, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`, report dir `reports/round9_live_frontend_final`.
    - Result: `5 passed in 0.92s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/round9_live_frontend_final/summary.md`.

## 2026-07-10 Review Loop Round 10 Fix Verification

- Accepted reviewer issues:
  - Conflicting top-level `tstType` and nested `tstReqParams.tstType` were accepted for 307.
  - `.env.dev` and `app/tests/.env.local` still routed upstream ministry calls to the now-disabled in-app mock upload endpoint.
  - 307 `reserved` metadata accepted non-string object/list values and could persist unbounded JSON.
  - 307 negative contract/mock evidence was incomplete (P3, fixed).
  - Ops rollback docs omitted `uk_key_value_store_key` (P3, fixed).
- Backend changes:
  - 307 rejects non-integer top-level `tstType` and rejects conflicts with nested `tstReqParams.tstType`.
  - 307 validates `reserved` as a string with max length 256 before persistence.
  - `.env.dev` and `app/tests/.env.local` use empty `UPSTREAM_BASE_URL` plus real upstream path defaults instead of `http://localhost:8001/api/ministry/upload`.
  - Added config tests for checked-in env fail-closed behavior.
  - Added backend 307 negative contract boundary evidence.
- Mock/ops changes:
  - Added 307 negative mock mutations for missing `tstReqParams.tstType`, invalid `tstType`, and missing file metadata.
  - Added `ALTER TABLE key_value_store DROP CONSTRAINT IF EXISTS uk_key_value_store_key;` to the rollback snippet.
- Red checks:
  - Backend red run failed on conflicting `tstType`, `reserved` object/overlong string, and env files targeting disabled mock upload.
  - Mock red run failed because 307 negative mutations were missing.
- Verification:
  - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_rejects_conflicting_top_level_tst_type tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_config.py -q`
    - Result: `20 passed, 2 warnings`.
  - `python -m pytest tests/test_cases.py::test_negative_mutations_cover_feature_interface_groups tests/test_cases.py::test_build_test_data_307_negative_cases -q`
    - Result: `2 passed`.
  - `python -m pytest tests/test_ministry_test_data_307_service.py tests/test_ministry_config.py tests/test_ministry_contract_templates.py -q`
    - Result: `80 passed, 2 warnings`.
  - `python -m pytest tests/test_cases.py -q` in `cheng-mock-suite`
    - Result: `6 passed`.
  - `python -m ruff check app/services/data_transfer_service.py tests/test_ministry_test_data_307_service.py tests/test_ministry_config.py tests/test_ministry_contract_templates.py`
    - Result: `All checks passed!`.
  - `python -m ruff check mock_ministry/negative_cases.py tests/test_cases.py`
    - Result: `All checks passed!`.
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py tests/test_ministry_config.py -q`
    - Result: `265 passed, 2 warnings`.
  - `python -m pytest tests -q` in `cheng-mock-suite`
    - Result: `59 passed`.
  - `python -m pytest app/tests/api/miit_report_device_management -q`
    - Result: `98 passed, 3 skipped, 2 warnings`.
  - Live DB preparation:
    - `python tools/prepare_device_management_local_pg.py` with local PG env: `uk_file_chunk`, `uk_mma_order`, and replay seed verified.
    - Applied `vul/backend/sql/zheng_device_management_handoff.sql` to `127.0.0.1:5432/dev_test_vul`.
  - Live service:
    - Backend restarted on `http://127.0.0.1:8000`, PID `38852`, with local PG/Redis overrides, scheduler disabled, and `JWT_SECRET_KEY=[redacted]`.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
    - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, local PG env, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`, report dir `reports/round10_receive_final`.
    - Result: `36 passed in 1.23s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/round10_receive_final/summary.md`.
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
    - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, local PG env, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`, report dir `reports/round10_live_frontend_final`.
    - Result: `5 passed in 1.31s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/round10_live_frontend_final/summary.md`.

## 2026-07-10 Review Loop Round 11 Fix Verification

- Accepted reviewer issues:
  - 307 optional metadata (`logType`, `orderIDLst`, `opCode`, `timeStamp`, `sign`) could bypass validation and reach ORM/DB persistence.
  - Live 307 acceptance checked `test_data_interaction` rows but did not assert linked `file_transfer_record` placeholders.
  - `client2` debug logs referenced raw HTTP response text and decrypted ministry response bodies.
- Backend changes:
  - 307 now validates optional metadata before success or failure persistence.
  - `TestDataInteraction` success and failure rows use sanitized optional metadata only.
  - 307 audit JSON omits invalid raw known optional fields and keeps only sanitized values.
  - `client2` debug logging records status/protocol status without raw or decrypted bodies.
- Acceptance changes:
  - 307 live PG persistence helper now checks `file_transfer_record` rows for file-backed and generated-response flows.
  - Added a contract guard that fails when a 307 success row has no corresponding file-transfer placeholder.
- Red checks:
  - Backend optional metadata red run failed because unsafe optional metadata was accepted and created file placeholders.
  - Acceptance red run failed because the live helper did not require a `file_transfer_record` row.
  - Client logging red run failed because debug lines referenced `resp.text` and decrypted `rb.rspMsgCnt`.
- Verification:
  - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_rejects_unsafe_optional_metadata tests/test_ministry_test_data_307_service.py::test_test_data_307_persists_sanitized_optional_metadata -q`
    - Result: `11 passed, 2 warnings`.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_requires_file_transfer_placeholder -q`
    - Result: `1 passed`.
  - `python -m pytest tests/test_ministry_client_logging.py -q`
    - Result: `1 passed`.
  - `python -m ruff check app/services/data_transfer_service.py app/integrations/ministry_conn/client2.py tests/test_ministry_test_data_307_service.py tests/test_ministry_client_logging.py`
    - Result: `All checks passed!`.
  - `python -m ruff check tests/common/ministry/live_requests.py tests/blackbox/ministry/test_receive_contract.py`
    - Result: `All checks passed!`.
  - `python -m pytest tests/test_ministry_test_data_307_service.py tests/test_ministry_client_logging.py -q`
    - Result: `59 passed, 2 warnings`.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
    - Default result: `32 passed, 5 skipped`.
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py tests/test_ministry_config.py tests/test_ministry_client_logging.py -q`
    - Result: `277 passed, 2 warnings`.
  - `python -m pytest app/tests/api/miit_report_device_management -q`
    - Result: `98 passed, 3 skipped, 2 warnings`.
  - Live DB preparation:
    - `python tools/prepare_device_management_local_pg.py` with local PG env verified `uk_file_chunk`, `uk_mma_order`, and replay seed.
    - Applied `vul/backend/sql/zheng_device_management_handoff.sql` to `127.0.0.1:5432/dev_test_vul`.
  - Live service:
    - Backend restarted on `http://127.0.0.1:8000`, PID `8688`, with local PG/Redis overrides, scheduler disabled, and `JWT_SECRET_KEY=[redacted]`.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
    - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, local PG env, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`, report dir `reports/round11_receive_final_retry`.
    - Result: `37 passed in 0.91s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/round11_receive_final_retry/summary.md`.
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
    - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, local PG env, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`, report dir `reports/round11_live_frontend_final`.
    - Result: `5 passed in 0.99s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/round11_live_frontend_final/summary.md`.
  - `python -m pytest tests -q` in `cheng-acceptance-tests`
    - Result: `68 passed, 11 skipped`.

## 2026-07-10 Review Loop Round 12 Fix Verification

- Reviewer outcome:
  - Reviewer A reported 1 current-feature P3: mock 307 negative cases did not validate inner `tstResParams.tstProcRslt`.
  - Reviewer B reported 1 current-feature P3: acceptance PG prep helper omitted `file_transfer_record.reserved`.
  - Reviewer C reported no findings requiring code changes.
  - No reviewer reported P0/P1/P2.
- Mock-suite changes:
  - `build_negative_case()` now preserves `expected_business_result` for 307 negative cases.
  - Protocol refactor runner validates plain JSON `rspMsgCnt.tstResParams.tstProcRslt` when a negative case declares `expected_business_result`.
  - Added a regression test proving contract mode fails when a 307 negative case returns outer ACK success but inner business success.
- Acceptance changes:
  - `tools/prepare_device_management_local_pg.py` now adds `file_transfer_record.reserved varchar(256)` idempotently.
  - Added a unit test proving the local PG prep helper emits the `reserved` DDL.
- Red checks:
  - Mock red check failed because contract report remained OK when inner `tstProcRslt` was `0` instead of expected `1`.
  - Acceptance red check failed because PG prep statements did not include `reserved`.
- Verification:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_protocol_refactor_runner.py::test_contract_runner_rejects_307_negative_inner_business_success tests/test_cases.py::test_build_test_data_307_negative_cases -q`
    - Result: `2 passed`.
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/whitebox/ministry/test_prepare_device_management_pg.py -q`
    - Result: `1 passed`.
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check mock_ministry/negative_cases.py mock_ministry/mocks/protocol_ministry_platform/runner.py tests/test_protocol_refactor_runner.py tests/test_cases.py`
    - Result: `All checks passed!`.
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tools/prepare_device_management_local_pg.py tests/whitebox/ministry/test_prepare_device_management_pg.py`
    - Result: `All checks passed!`.
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py tests/test_ministry_config.py tests/test_ministry_client_logging.py -q`
    - Result: `277 passed, 2 warnings`.
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
    - Result: `60 passed`.
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
    - Result: `69 passed, 11 skipped`.
  - `conda run --no-capture-output -n vul-backend-py311 python tools/prepare_device_management_local_pg.py`
    - Result: verified `uk_file_chunk`, `uk_mma_order`, `seeded_replay_rows=1`, `file_transfer_record=true`, `ministry_message_audit=true` on `127.0.0.1:5432/dev_test_vul`.
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
    - Env: `CHENG_ACCEPT_RUN_INTEGRATION=1`, `CHENG_ACCEPT_RUN_PG=1`, local PG env, `CHENG_ACCEPT_BASE_URL=http://127.0.0.1:8000`, report dir `reports/round12_receive_final`.
    - Result: `37 passed in 0.90s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/round12_receive_final/summary.md`.
- Known non-blocking lint debt:
  - Full mock-suite ruff including legacy `tools/*.py` still reports 5 existing E402 import-order issues in tool entrypoints.
  - Scoped changed-file ruff is clean, and this repository-level lint debt is tracked separately for a future feature.
- Review loop result:
  - Stop condition met: Round 12 has no unresolved P0/P1/P2 issues.

## 2026-07-10 Round 13 Remediation Verification

- Protocol compatibility:
  - Interfaces 17-22 are current delivery cases in backend, mock, acceptance, and report metadata.
  - File-backed 307 accepts protocol `name/dataType/objectID/svcType/reserved`; optional `fileID/fileMD5` is separately covered as a file-channel linkage extension.
  - Strict `svcType` mapping is `1->9`, `2->10`, `4->5`.
- Persistence and query semantics:
  - Placeholder insertion uses savepoint race recovery and rejects immutable transfer metadata conflicts.
  - Chunk count and total size use the same configured limits as the file endpoint.
  - Query types 3/5/6 persist bounded `procTime/vulInfoRange`, return `tstProcRslt=1`, and create no synthetic SEND records.
- Product/API semantics:
  - Existing `/api/miit-report/device-management/*` endpoints remain sufficient; no new frontend API was added.
  - API descriptions now state local save or record behavior where no external ministry call occurs. Frontend presentation is not part of this feature.
- Database safety and handoff:
  - Shared acceptance write guard rejects remote/non-test targets unless `CHENG_ACCEPT_ALLOW_PG_WRITES=1` explicitly declares physical isolation.
  - PG preparation calls the guard before engine creation.
  - `zheng_device_management_handoff.sql` ran twice consecutively on `localhost:54321/dev_test_vul` with `ON_ERROR_STOP=1`.
- Fresh verification results:
  - Backend protocol focused: `295 passed, 2 warnings`.
  - Device-management direct API: `98 passed, 3 skipped, 2 warnings`.
  - Vulnerability relation regression: `8 passed, 2 warnings`.
  - Mock full: `61 passed`.
  - Acceptance default full: `99 passed, 19 skipped`.
  - PG guard/prep and frontend copy: `31 passed`.
  - Live receive/PG: `45 passed`; `features/zheng-device-management/cheng-acceptance-tests/reports/round13_final_receive/summary.md`.
  - Live frontend API: `5 passed`; `features/zheng-device-management/cheng-acceptance-tests/reports/round13_final_frontend/summary.md`.
  - Frontend `npm run build`: passed, `1916 modules transformed`.
  - Scoped Ruff and `git diff --check`: passed in every affected worktree.
- Broad-suite note:
  - `backend/tests` produced `472 passed` and four failures in legacy `test_task_commands.py`; one was its inactive default port `8001`, and three use random non-empty signatures without a registered caller public key, which the hardened receive path rejects with `statusCode=133`.
  - Those legacy interfaces are outside this feature. Current 307/device-management protocol, PG, direct API, mock, and live acceptance gates are green.

## 2026-07-10 Round 14 Remediation Evidence

- File-backed 307 delivery:
  - Requires `numFiles`, `numTgzs`, and `fileInfoLst`, with protocol-aligned type, range, and length limits.
  - Requires a completed RECEIVE `FileTransferRecord` whose orderID has the same 19-digit sequence and whose file identity/name matches the business metadata.
  - Preserves file orderID, completion state, file path, and chunks; no PENDING placeholder is created under the 307 business orderID.
  - Validates all files before one nested savepoint updates metadata, preventing partial mutation on later conflicts.
- Safety and operations:
  - PostgreSQL acceptance probes guard every SQL statement on unsafe targets, including side-effecting SELECT expressions.
  - Outbound ministry helpers fail clearly when `UPSTREAM_BASE_URL` is empty.
  - ORM and handoff DDL align on `object_id VARCHAR(1024)` and non-null file identity columns; the SQL fails loudly if legacy null identity rows exist.
- Fresh verification:
  - Backend protocol focused: `311 passed, 2 warnings`.
  - Device-management direct API: `98 passed, 3 skipped, 2 warnings`.
  - Vulnerability relation regression: `8 passed, 2 warnings`.
  - Mock full: `61 passed`.
  - Acceptance default full: `101 passed, 19 skipped`.
  - Live receive/PG: `46 passed`; `features/zheng-device-management/cheng-acceptance-tests/reports/round14_final_receive/summary.md`.
  - Live frontend direct API: `5 passed`; `features/zheng-device-management/cheng-acceptance-tests/reports/round14_final_frontend/summary.md`.
  - Handoff SQL executed twice consecutively on `localhost:54321/dev_test_vul`.
  - Scoped Ruff passed in all three worktrees; all affected worktree `git diff --check` commands passed. Frontend source was read only as a consumer-contract reference.
- Running local service:
  - `http://127.0.0.1:8000`, PID `51840`, local PG `localhost:54321/dev_test_vul`, local Redis, scheduler disabled, and explicit acceptance JWT secret.

## 2026-07-10 Round 15 Remediation Evidence

- 307 protocol result semantics:
  - Authoritative schema `TstResParams.tstProcRslt` allows `-1..0`; enum SQL maps `0` to success and `-1` to failure.
  - Backend persistence/response, mock fixtures/negative cases, acceptance probes, and report JSON now use `-1` for failure.
- Durable and unambiguous file linkage:
  - One exact query targets `0-0-<business order 19-digit sequence>` instead of broad suffix scans.
  - A successful link requires a complete chunk set, completed RECEIVE state, successful unpack, durable path, and complete `received_chunks` evidence.
  - Conflicting protocol/channel aliases are rejected before mutation.
- Local API semantics:
  - Platform event `report_time` is set to the accepted local timestamp and used for filtering/ordering.
  - Router and OpenAPI/schema describe local facts and do not imply ministry registration, negotiation, or reporting success. Frontend source is only a read-only consumer-contract reference.
- Configuration and DDL safety:
  - Empty `UPSTREAM_BASE_URL` fails before token lookup, encryption, token-refresh database access, or HTTP calls.
  - The team-owned `.env.dev` file was not modified.
  - PG prep and production handoff SQL align on `file_transfer_record.object_id VARCHAR(1024)`.
- Fresh verification:
  - Backend 307/contract/config/direct API focused: `246 passed, 3 skipped, 2 warnings`.
  - Mock full: `61 passed`.
  - Acceptance default full: `102 passed, 19 skipped`.
  - Live receive/PG: `47 passed`; `features/zheng-device-management/cheng-acceptance-tests/reports/round15_fixed_receive/summary.md`.
  - Live frontend direct API: `5 passed`; `features/zheng-device-management/cheng-acceptance-tests/reports/round15_fixed_frontend/summary.md`.
  - Handoff SQL executed twice consecutively on `localhost:54321/dev_test_vul`.
  - Changed Python files pass Ruff check/format check in all three worktrees.
  - Frontend source remains a read-only consumer-contract reference. No frontend build, UI change, or UI acceptance belongs to this feature.
- Running local service for the live evidence:
  - `http://127.0.0.1:8000`, PID `22852`, local PG `localhost:54321/dev_test_vul`, local Redis, scheduler disabled, and explicit acceptance JWT secret.

## 2026-07-10 Round 16 Remediation Verification

- File-backed 307 durability:
  - A completed DB flag is insufficient: the extracted artifact path must be an existing directory contained by the backend file storage root.
  - Live acceptance creates real temporary extracted-artifact directories under that root, checks them through HTTP/PostgreSQL, and cleans them after each case.
  - One normalized non-empty value is reused for each alias family, including blank-primary/valid-legacy alias combinations.
- Protocol schema alignment:
  - Authoritative `FileInfo.svcType` uses A.20 `FileType`, including test-data values `5/9/10`.
  - Authoritative and exported 307 models use `dataType/dataSubType` and nested `tstResParams.tstProcRslt`.
  - All six delivery contract fixtures instantiate through the authoritative request model.
- Local/API/operations behavior:
  - `compress_and_upload()` rejects empty `UPSTREAM_BASE_URL` before reading files, creating archives, calling OSS, or encrypting.
  - Event queries use `coalesce(report_time, create_time)`, NULLS LAST, and stable ID ordering. No frontend display behavior is modified or certified by this feature.
  - Bootstrap and handoff SQL both use `file_transfer_record.object_id VARCHAR(1024)`.
  - Policy read routes and operations docs describe local configuration/history rather than negotiation success.
- Fresh verification:
  - Backend protocol/307/event/DDL focused: `364 passed, 2 dependency warnings`.
  - Acceptance default full: `102 passed, 19 environment-gated skips`.
  - Live receive/PG with real artifacts: `47 passed`; tracked [summary](local-mock-interface-report/docs/acceptance-round17-receive/summary.md), manifest, and per-case JSON.
  - Live device-management API consumer scenarios: `3 passed`; tracked [summary](local-mock-interface-report/docs/acceptance-round17-frontend/summary.md), manifest, and per-case JSON.
  - Handoff SQL executed twice consecutively on `localhost:54321/dev_test_vul`.
  - Real encrypted multipart `/api/ministry/file -> 307` linkage: `1 passed`; tracked [summary](local-mock-interface-report/docs/acceptance-round17-file-to-307/summary.md), manifest, and per-case JSON.
- Running local service:
  - `http://127.0.0.1:8000`, PID `27476`, local PG `localhost:54321/dev_test_vul`, local Redis, scheduler disabled, and explicit acceptance JWT secret.

## 2026-07-10 Round 18 Verification

- The authoritative 307 `FileInfo` schema preserves `fileID`/`fileId` and `fileMD5`/`fileMd5`/`md5` extensions and rejects conflicting non-empty aliases.
- The file entrypoint accepts the unified encrypted payload format and retains the legacy file-format fallback.
- Live encrypted `/api/ministry/file -> 307` acceptance passed: `1 passed`; tracked report: `local-mock-interface-report/docs/acceptance-round18-file-to-307/summary.md`.
- Backend file/307/schema regression: `188 passed, 2 dependency warnings`.
- Default acceptance: `100 passed, 20 environment-gated skips`; the new file-to-307 test is explicitly enabled in the live command.
- Verification evidence contains no concrete JWT or PostgreSQL password values. Frontend source remains read-only consumer-contract context; this feature does not certify frontend UI behavior.
