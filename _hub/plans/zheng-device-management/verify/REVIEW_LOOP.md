# Review Loop

## Round 1 - 2026-07-06

### Reviewer A - 协议/正确性

- P1：`tstType=3/5/6` 生成响应文件记录的 `data_type` 超过 `FileTransferRecord.data_type VARCHAR(16)`。
  - 处理：已改为 `td307-response`，并在 focused test 中断言长度不超过 16。
- P1：`fileInfoLst` 仅校验非空，缺 `fileID/fileName/fileMD5` 仍会成功。
  - 处理：已要求每个文件条目必须有 `fileID/fileId`、`fileName/name`、`fileMD5/fileMd5/md5`；缺失时返回 `tstProcRslt=1` 并落失败记录。
- P2：非法 307 请求在写业务记录前抛错。
  - 处理：已改为返回业务失败响应，并写入 `TestDataInteraction(status=2,tst_proc_rslt=1,file_data.error)`。

### Reviewer B - 安全/退化语义

- P2：`tstType=3/5/6` 响应文件 metadata 只落库，不回给部侧响应。
  - 处理：已把 `responseFileInfoLst` 和 `degradation` 放入响应 `tstResParams`。
- P2：非法 307 请求无业务失败记录。
  - 处理：同 Reviewer A。
- P2：设备管理 direct API 本地降级文案仍声称“已上报/上报成功”。
  - 处理：事件不再设置 `ReportStatus.reported`；监控/文件接口文案改为“本地上报记录”；新增静态测试禁止 `ReportStatus.reported`、`并已上报`、`文件上报成功` 回归。
- P2：direct API live DB 阻塞。
  - 处理：已创建专用 `dev_test_vul` 测试库，并用临时 `127.0.0.1:54321 -> 5432` 进程内代理跑通 direct API 套件。

### Reviewer C - 回归/测试完整性

- P1：T7 direct API 未跑通但任务已勾选。
  - 处理：direct API 套件已跑通，T7 勾选成立。
- P2：307 文件占位记录可能撞 `(file_id,file_chunk_id)` 唯一键。
  - 处理：入站占位 `file_id` 改为基于 `orderID + source file metadata + index` 的 32 位 hash，源 `fileID/fileMD5` 保存在 `reserved`；新增跨 order 重复源文件测试。
- P2：核心新增测试/fixture 未跟踪。
  - 处理：最终交付前将显式 stage service worktree 新增文件，避免遗漏。
- P3：ruff evidence 不够完整。
  - 处理：最终 evidence 将记录完整命令。
- P3：缺少真实统一入口 307 focused 回归。
  - 处理：保留为非阻断 P3；现有 dispatcher/contract template 覆盖统一入口路由和响应合同，focused service 覆盖业务语义。

### Round 1 Verdict

第一轮有 P1/P2，未达到 stop 条件。已修复后进入 Round 2。

## Round 2 - 2026-07-06

- Reviewer A：无 P0/P1/P2，满足 stop 条件；指出 OpenAPI 描述仍有“自动已上报”文案残留，标为 P3。
- Reviewer B：无 P0/P1/P2，满足 stop 条件；指出 OpenAPI/Schema 本地上报文案残留，标为 P3。
- Reviewer C：发现 P2，认为 `miit_report_device_management_api.py` 中“自动设置为已上报状态”“模拟上报工信部”和 `monitor_data.py` 中“最后上报成功时间”仍会误导 direct API 本地降级语义。

### Round 2 Fixes

- API 描述改为“本地待上报记录 / 本地上报记录时间 / 文件本地上报记录”。
- `MonitorDataResponse.last_report_time` 描述改为“本地上报记录时间”。
- `tests/test_device_management_local_reporting.py` 增加静态断言，禁止上述误导文案回归。
- 验证：`tests/test_device_management_local_reporting.py tests/test_ministry_test_data_307_service.py tests/test_ministry_contract_templates.py -q` 结果 `45 passed, 2 warnings`；scoped ruff 结果 `All checks passed!`。

### Round 2 Verdict

第二轮仍有 1 个 P2，未达到 stop 条件。已修复后进入 Round 3。

## Round 3 - 2026-07-06

- Reviewer C 复核 Round 2 的 direct API/OpenAPI/Schema 文案 P2，确认误导真实外联成功的文案已改为本地语义。
- Reviewer C 结论：无 P0/P1/P2，满足 stop 条件。

## Final Verdict

Review loop stop 条件已满足：Reviewer A、B、C 最新结论均无 P0/P1/P2。

## Round 4 - 2026-07-10 06:35

### Inputs
- Feature: `zheng-device-management`
- Services reviewed: `vul`, `cheng-acceptance-tests`, `_hub/plans/zheng-device-management`
- Diff range: committed feature state after `c861963`, `51b6cf6`, `6c161db`, `b797c812`
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, `ops.md`, `verify/EVIDENCE.md`, `verify/local-mock-interface-report/*`

### Reviewer Findings
- Reviewer A: 1 current-feature P2. The previous backend commit removed two vulnerability API regression tests.
- Reviewer B: 2 current-feature findings. P1/P2 around full-schema `vul.sql` handoff and P2 around duplicate `key_value_store` singleton rows causing `scalar_one_or_none()` failures.
- Reviewer C: 4 current-feature findings. P1 unsafe DDL handoff through full `vul.sql`; P2 `pytest.ini` default collection missing top-level `tests`; P2 live acceptance JWT helper silently using backend default secret; P3 summary still said no production DDL.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Full `vul.sql` referenced as feature DDL handoff | B/C | P1 | ACCEPT_CURRENT_FEATURE | Current handoff docs pointed ops at a full schema file containing unrelated destructive statements. |
| `pytest.ini` only collected `app/tests` | C | P2 | ACCEPT_CURRENT_FEATURE | Current feature tests under backend `tests/` must be part of default collection. |
| Live acceptance JWT defaulted to backend default secret | C | P2 | ACCEPT_CURRENT_FEATURE | Local frontend acceptance should prove explicit test configuration, not implicit production-like defaults. |
| `key_value_store` duplicate singleton rows can 500 | B | P2 | ACCEPT_CURRENT_FEATURE | Device info, monitor data, and policy keys are current frontend-facing device-management state. |
| Two vulnerability regression tests deleted | A | P2 | ACCEPT_CURRENT_FEATURE | Deleting unrelated regression coverage weakened the feature branch. Replaced with runnable same-endpoint regressions after restored blobs reproduced file-system Bad FD. |
| Summary says no production DDL | C | P3 | ACCEPT_CURRENT_FEATURE | Not a stop-condition issue, but misleading for new sessions and ops. |

### Code Changes
- Changed files:
  - `vul/backend/app/api/miit_report_device_management_api.py`
  - `vul/backend/app/models/key_value_store.py`
  - `vul/backend/app/tests/api/miit_report_device_management/test_key_value_singletons.py`
  - `vul/backend/app/tests/api/miit_report_device_management/test_query_policy_history.py`
  - `vul/backend/app/tests/api/vulnerability/test_delete_product_vulnerability.py`
  - `vul/backend/app/tests/api/vulnerability/test_get_product_vulnerability_full.py`
  - `vul/backend/pytest.ini`
  - `vul/backend/sql/operation.sql`
  - `vul/backend/sql/vul.sql`
  - `vul/backend/sql/zheng_device_management_handoff.sql`
  - `cheng-acceptance-tests/tests/common/device_management/live_api.py`
  - `cheng-acceptance-tests/tests/common/device_management/test_live_api.py`
  - `_hub/plans/zheng-device-management/*` handoff/evidence docs
- Summary:
  - Isolated feature DDL in `zheng_device_management_handoff.sql`, restored `vul.sql` as a non-handoff full schema, and documented ops prechecks.
  - Added `key_value_store.key` uniqueness plus API duplicate cleanup/serialization for legacy rows.
  - Made backend default pytest collect both `app/tests` and `tests`.
  - Required explicit `CHENG_ACCEPT_JWT_SECRET` for live frontend acceptance.
  - Replaced removed vulnerability regression files with small runnable endpoint regressions.

### Verification
- Commands run:
  - `python -m py_compile app/api/miit_report_device_management_api.py app/models/key_value_store.py app/tests/api/miit_report_device_management/test_key_value_singletons.py`
  - `python -m ruff check app/api/miit_report_device_management_api.py app/models/key_value_store.py app/tests/api/miit_report_device_management/test_key_value_singletons.py`
  - `python -m ruff check tests/common/device_management/live_api.py tests/common/device_management/test_live_api.py`
  - `rg "\bDROP\b|DROP TABLE|DROP COLUMN|DROP CONSTRAINT" sql/zheng_device_management_handoff.sql`
  - Apply `sql/zheng_device_management_handoff.sql` twice to `127.0.0.1:5432/dev_test_vul`
  - `python -m pytest --collect-only -q`
  - `python -m pytest app/tests/api/miit_report_device_management/test_key_value_singletons.py -q`
  - `python -m pytest app/tests/api/vulnerability/test_delete_product_vulnerability.py app/tests/api/vulnerability/test_get_product_vulnerability_full.py -q`
  - `python -m pytest app/tests/api/miit_report_device_management -q`
  - `python -m pytest tests/test_ministry_audit_replay.py tests/test_ministry_file_endpoint.py tests/test_ministry_test_data_307_service.py -q`
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
- Result:
  - Scoped ruff: pass.
  - DDL DROP scan: no matches.
  - DDL idempotency: run 1 ok, run 2 ok.
  - Collect-only: `711 tests collected`, `testpaths: app/tests, tests`.
  - Legacy duplicate pre-migration tests: `3 passed`.
  - Device-management direct API after migration: `97 passed, 3 skipped, 2 warnings`.
  - Vulnerability endpoint regressions: `6 passed, 2 warnings`.
  - 307/gate focused backend tests: `131 passed, 2 warnings`.
  - Live frontend acceptance with explicit JWT and PG: `5 passed`.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 5: ask three reviewers for a fresh full review of the updated feature.

## Round 5 - 2026-07-10 07:35

### Inputs
- Feature: `zheng-device-management`
- Services reviewed: `vul`, `_hub/plans/zheng-device-management`
- Diff range: committed feature state after backend `81c26b7`, acceptance `bd37497`, mock `6c161db`, root `d317b4da`
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, `ops.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 2 current-feature P2 findings. File-type 307 contract templates for interfaces 17/18/20 omitted request `data.fileInfoLst`, and `tstType` coercion accepted non-integer values such as strings/floats/bools.
- Reviewer B: 2 current-feature P2 findings. `ministry_message_audit.uk_mma_order` insert races could fail instead of replaying the winning audit, and the 307 file-template issue duplicated Reviewer A.
- Reviewer C: 2 current-feature P2 findings. Device-management read paths silently deleted duplicate `key_value_store` rows, and 307 file metadata validation did not protect DB-typed/length-limited `FileTransferRecord` fields.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 307 file-type success templates omit request `fileInfoLst` | A/B | P2 | ACCEPT_CURRENT_FEATURE | Interfaces 17/18/20 are current delivery matrix items, and the service correctly requires file metadata for those `tstType` values. |
| 307 `tstType` accepts non-integer values through coercion | A | P2 | ACCEPT_CURRENT_FEATURE | Protocol contract should reject non-integer wire values instead of silently treating `"2"` or `1.9` as valid. |
| Audit unique race on `order_id` can return write failure | B | P2 | ACCEPT_CURRENT_FEATURE | Current feature depends on `uk_mma_order` idempotency; losing insert races must re-read the winning audit. |
| Device-management GET paths silently delete duplicate KV rows | C | P2 | ACCEPT_CURRENT_FEATURE | Round 4 introduced duplicate handling, but read-side data deletion conflicts with ops fail-fast handoff. |
| 307 file metadata only validates required names, not DB-typed fields | C | P2 | ACCEPT_CURRENT_FEATURE | Current feature writes metadata into typed/length-limited DB columns and must reject unsafe values before creating placeholders. |

### Code Changes
- Changed files:
  - `vul/backend/app/api/miit_report_device_management_api.py`
  - `vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/app/tests/api/miit_report_device_management/test_key_value_singletons.py`
  - `vul/backend/tests/ministry_contract_templates.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_ministry_contract_templates.py`
  - `vul/backend/tests/test_ministry_test_data_307_service.py`
- Summary:
  - Device-management singleton helpers now report duplicate `key_value_store` rows and API handlers return explicit `409` operational errors; read paths no longer delete data.
  - 307 handling now rejects non-int `tstType` values, validates file metadata integer/string types and length/range boundaries, and keeps DB placeholder writes bounded.
  - 307 contract success templates for file-based cases now include request-side `fileInfoLst` metadata using existing protocol constants.
  - Ministry audit received writes now recover from unique insert races by re-reading the existing audit before returning failure.

### Verification
- Commands run:
  - Red check before implementation: targeted review tests failed on duplicate deletion, missing 307 `fileInfoLst`, and loose `tstType` coercion.
  - `python -m pytest app/tests/api/miit_report_device_management/test_key_value_singletons.py::test_singleton_lookup_reports_duplicates_without_deleting_rows tests/test_ministry_contract_templates.py::test_ministry_contract_test_data_routes_cover_tst_types tests/test_ministry_test_data_307_service.py::test_test_data_307_rejects_non_integer_tst_type tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_audit_replay.py::test_received_audit_unique_race_rechecks_existing_audit -q`
  - `python -m ruff check app/api/miit_report_device_management_api.py app/services/data_transfer_service.py app/integrations/ministry_conn/services/audit.py app/tests/api/miit_report_device_management/test_key_value_singletons.py tests/test_ministry_test_data_307_service.py tests/test_ministry_contract_templates.py tests/test_ministry_audit_replay.py tests/ministry_contract_templates.py`
  - `python -m pytest tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py -q`
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py -q`
  - `python -m pytest app/tests/api/miit_report_device_management -q`
- Result:
  - Targeted review tests: `13 passed, 2 warnings`.
  - Scoped ruff: `All checks passed!`.
  - 307/contract/audit focused set: `122 passed, 2 warnings`.
  - Protocol response/dispatcher/file/307/audit set: `240 passed, 2 warnings`.
  - Device-management direct API: `98 passed, 3 skipped, 2 warnings`; skips are expected where current PG already has `uk_key_value_store_key`, while the helper test still verifies duplicate rows are not deleted.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 6: ask three reviewers for a fresh full review of the updated feature.

## Round 6 - 2026-07-10 08:20

### Inputs
- Feature: `zheng-device-management`
- Services reviewed: `vul`, `cheng-acceptance-tests`, `_hub/plans/zheng-device-management`
- Diff range: committed feature state after backend `8f52979`, root `d470c1a4`, acceptance `bd37497`, mock `6c161db`
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, `ops.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 2 current-feature P2 findings. 307 file metadata used data subtype `307` as `svcType`, and integer fields lacked PostgreSQL range bounds.
- Reviewer B: 2 current-feature P2 findings. Missing `fileChunkID` defaulted to the fileInfo list index, creating chunk `2/1`; token refresh still used duplicate-unsafe `device_info` lookup.
- Reviewer C: 1 current-feature P2 finding. 307 file metadata still allowed DB-overflow/lossy values, including oversized integers and truncated/coerced `dataType`.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 307 file metadata uses subtype `307` as file `svcType` | A | P2 | ACCEPT_CURRENT_FEATURE | `svcType` is a file business type (`SvcType`), not the 307 data subtype. Current 307 placeholders should default to `SvcType.OTHER` and reject invalid explicit values. |
| 307 file integer metadata lacks DB range bounds | A/C | P2 | ACCEPT_CURRENT_FEATURE | Current feature writes these fields into PostgreSQL `INTEGER`/`BIGINT`; oversized JSON integers must fail as 307 business errors before DB flush. |
| 307 file `dataType` is coerced/truncated | C | P2 | ACCEPT_CURRENT_FEATURE | Silent truncation weakens contract evidence; invalid or overlong `dataType` should be rejected before placeholder creation. |
| Missing 307 `fileChunkID` defaults to list index | B | P2 | ACCEPT_CURRENT_FEATURE | Multiple independent fileInfo entries without chunk fields should each represent a single chunk, not impossible `2/1` state. |
| Token refresh uses duplicate-unsafe `device_info` lookup | B | P2 | ACCEPT_CURRENT_FEATURE | The feature made `device_info` a singleton key and added duplicate prechecks; outbound token refresh must fail with the same explicit operational duplicate message instead of `MultipleResultsFound`. |

### Code Changes
- Changed files:
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/app/integrations/ministry_conn/token_manager.py`
  - `vul/backend/tests/ministry_contract_templates.py`
  - `vul/backend/tests/test_ministry_test_data_307_service.py`
  - `vul/backend/tests/test_ministry_token_manager.py`
- Summary:
  - 307 file placeholders now default `svc_type` to `SvcType.OTHER`, reject invalid explicit `svcType`, and use single-chunk defaults for each independent fileInfo entry.
  - 307 file metadata validation now enforces PostgreSQL integer/bigint bounds and validates `dataType` as a non-truncated string with max length 16.
  - Generated 307 response file placeholders also use `SvcType.OTHER`.
  - Token refresh now reads `DEVICE_INFO_KEY` with duplicate detection and raises an explicit operational duplicate message before calling upstream auth.

### Verification
- Commands run:
  - Red checks before implementation:
    - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_types_create_file_transfer_placeholders tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_defaults_each_entry_to_single_chunk tests/test_ministry_token_manager.py::test_refresh_token_reports_duplicate_device_info_without_upstream_call -q`
    - Follow-up isolated red checks for chunk defaults, metadata overflow/dataType, and token duplicate lookup.
  - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_types_create_file_transfer_placeholders tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_defaults_each_entry_to_single_chunk tests/test_ministry_token_manager.py::test_refresh_token_reports_duplicate_device_info_without_upstream_call -q`
  - `python -m ruff check app/services/data_transfer_service.py app/integrations/ministry_conn/token_manager.py tests/test_ministry_test_data_307_service.py tests/test_ministry_token_manager.py tests/ministry_contract_templates.py`
  - `python -m pytest tests/test_ministry_test_data_307_service.py tests/test_ministry_contract_templates.py tests/test_ministry_token_manager.py -q`
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py -q`
  - `python -m pytest app/tests/api/miit_report_device_management -q`
  - Restarted local backend service with `DB_HOST=127.0.0.1`, `DB_PORT=5432`, `DB_NAME=dev_test_vul`, `REDIS_HOST=127.0.0.1`, `SCHEDULER_ENABLED=false`, `JWT_SECRET_KEY=[redacted]`.
  - Prepared live DB with `SQLModel.metadata.create_all()` and `sql/zheng_device_management_handoff.sql`; verified `uk_file_chunk`, `uk_key_value_store_key`, and `uk_mma_order`.
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
- Result:
  - Red checks failed for the expected reasons before implementation: `svc_type=307`, `dataType` accepted/truncated, chunk `[1,2]`, oversized metadata accepted, and token duplicate lookup raised `MultipleResultsFound`.
  - Targeted green review tests: `19 passed, 2 warnings`.
  - Scoped ruff: `All checks passed!`.
  - 307/contract/token focused set: `68 passed, 2 warnings`.
  - Protocol response/dispatcher/file/307/audit/token set: `249 passed, 2 warnings`.
  - Device-management direct API: `98 passed, 3 skipped, 2 warnings`.
  - Live frontend acceptance after DB preparation: `5 passed in 0.97s`; report: `features/zheng-device-management/cheng-acceptance-tests/reports/20260710_081819/summary.md`.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 7: ask three reviewers for a fresh full review of the updated feature.

## Round 7 - 2026-07-10 08:48

### Inputs
- Feature: `zheng-device-management`
- Services reviewed: `vul`, `cheng-acceptance-tests`, `_hub/plans/zheng-device-management`
- Diff range: committed feature state after backend `f3c0714`, root `85666555`, acceptance `bd37497`, mock `6c161db`
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, `ops.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 current-feature P2. Partial 307 chunk metadata with `fileChunkID=2` and missing `fileTotalChunk` still creates impossible `2/1` placeholders.
- Reviewer B: 2 current-feature P2 findings. Explicit null optional chunk metadata bypasses defaults, and live receive integration still posts only `policy_302`.
- Reviewer C: 1 current-feature P2. Duplicate of Reviewer A plus explicit-null persistence risk for `svcType/fileTotalChunk/fileChunkID`.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Partial 307 chunk metadata can create `fileChunkID=2,fileTotalChunk=1` | A/C | P2 | ACCEPT_CURRENT_FEATURE | Round 6 fixed missing chunk defaults, but validation must run after applying defaults so partial metadata cannot persist impossible chunk state. |
| Explicit null optional metadata bypasses 307 defaults | B/C | P2 | ACCEPT_CURRENT_FEATURE | Null `svcType/fileTotalChunk/fileChunkID` weakens evidence rows and unique chunk protection; null should normalize like missing for optional defaults. |
| Live receive integration only posts `policy_302` | B | P2 | ACCEPT_CURRENT_FEATURE | T8 requires runnable 307 smoke when live integration is enabled; metadata-only 307 coverage is not enough for dispatcher/handler wiring. |

### Code Changes
- Changed files:
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/test_ministry_test_data_307_service.py`
  - `cheng-acceptance-tests/tests/blackbox/ministry/test_receive_contract.py`
- Summary:
  - 307 metadata validation now compares chunk values after applying missing/null defaults, preventing partial `2/1` placeholders.
  - 307 placeholder writes use the same null-normalized default values for `svcType`, `fileTotalChunk`, and `fileChunkID`.
  - Live receive integration now runs `policy_302`, `test_data_307_tst_type_1`, and `test_data_307_tst_type_3`.

### Verification
- Commands run:
  - Red checks before implementation:
    - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_normalizes_null_chunk_defaults -q`
    - `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_live_integration_cases_include_307_smoke -q`
  - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_normalizes_null_chunk_defaults -q`
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_live_integration_cases_include_307_smoke -q`
  - `python -m ruff check app/services/data_transfer_service.py tests/test_ministry_test_data_307_service.py`
  - `python -m ruff check tests/blackbox/ministry/test_receive_contract.py`
  - `python -m pytest tests/test_ministry_test_data_307_service.py tests/test_ministry_contract_templates.py -q`
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
  - Restarted local backend service with local PG/Redis overrides and scheduler disabled.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_integration -q`
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py -q`
  - `python -m pytest app/tests/api/miit_report_device_management -q`
- Result:
  - Red checks failed for the expected reasons before implementation: partial chunk metadata accepted, explicit null default fields persisted as null, and live receive case set lacked 307 cases.
  - Targeted backend review tests: `16 passed, 2 warnings`.
  - Targeted acceptance meta test: `1 passed`.
  - Scoped ruff: backend and acceptance both `All checks passed!`.
  - 307/contract backend focused set: `69 passed, 2 warnings`.
  - Acceptance receive contract: `29 passed, 3 skipped`.
  - Live receive integration with 307 smoke: `3 passed`; report `features/zheng-device-management/cheng-acceptance-tests/reports/20260710_084357/summary.md`.
  - Live frontend acceptance: `5 passed in 1.12s`; report `features/zheng-device-management/cheng-acceptance-tests/reports/20260710_084410/summary.md`.
  - Protocol response/dispatcher/file/307/audit/token set: `251 passed, 2 warnings`.
  - Device-management direct API: `98 passed, 3 skipped, 2 warnings`.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 8: ask three reviewers for a fresh full review of the updated feature.

## Round 8 - 2026-07-10 09:50

### Inputs
- Feature: `zheng-device-management`
- Services reviewed: `vul`, `cheng-acceptance-tests`, `_hub/plans/zheng-device-management`
- Diff range: committed feature state after backend `11abb30`, acceptance `d1269f2`, root `a40e1d4d`, mock `6c161db`
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, `ops.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 current-feature P2. Live 307 receive smoke only validated the outer ACK envelope and did not prove inner 307 business success.
- Reviewer B: No findings requiring code changes.
- Reviewer C: 1 current-feature P2. 307 `fileInfoLst` accepted unbounded item counts and oversized source `fileID/fileMD5` metadata before placeholder writes.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Live 307 smoke does not validate the inner business ACK | A | P2 | ACCEPT_CURRENT_FEATURE | Real `/api/ministry/receive` responses encrypt `rspMsgCnt`, so outer `statusCode=0` alone does not prove `TestDataInteraction.status=1` and `tst_proc_rslt=0`. Current delivery needs live PG-backed 307 business evidence. |
| Unbounded 307 file metadata fan-out | C | P2 | ACCEPT_CURRENT_FEATURE | Current feature writes one `FileTransferRecord` per 307 file metadata item; count and source identity lengths must be bounded before DB writes. |

### Code Changes
- Changed files:
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/test_ministry_test_data_307_service.py`
  - `cheng-acceptance-tests/tests/common/ministry/live_requests.py`
  - `cheng-acceptance-tests/tests/blackbox/ministry/test_receive_contract.py`
- Summary:
  - 307 file metadata now rejects `fileInfoLst` longer than `settings.MINISTRY_FILE_MAX_CHUNKS` and rejects source `fileID/fileMD5` longer than 64 chars before creating placeholders.
  - Acceptance live receive now has a PG-backed 307 business helper that asserts one `test_data_interaction` row, expected `tst_type`, `tst_proc_rslt=0`, `status=1`, and type-specific file metadata.
  - Live receive suite now includes two 307 business integration cases with unique order IDs, in addition to the existing outer-envelope smoke.

### Verification
- Commands run:
  - Red checks before implementation:
    - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_rejects_too_many_file_infos tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_rejects_oversized_source_identity -q`
    - `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_rejects_inner_business_failure -q`
  - Targeted green checks:
    - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_rejects_too_many_file_infos tests/test_ministry_test_data_307_service.py::test_test_data_307_file_metadata_rejects_oversized_source_identity -q`
    - `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_rejects_inner_business_failure tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_requires_response_file_for_query_type -q`
  - Scoped ruff:
    - `python -m ruff check app/services/data_transfer_service.py tests/test_ministry_test_data_307_service.py`
    - `python -m ruff check tests/common/ministry/live_requests.py tests/blackbox/ministry/test_receive_contract.py`
  - Backend focused set:
    - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py -q`
  - Acceptance:
    - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
    - `python -m pytest tests -q`
  - Direct API:
    - `python -m pytest app/tests/api/miit_report_device_management -q`
  - Live service:
    - Prepared `127.0.0.1:5432/dev_test_vul` with `tools/prepare_device_management_local_pg.py` plus `vul/backend/sql/zheng_device_management_handoff.sql`.
    - Restarted backend on `http://127.0.0.1:8000`, PID `14132`, with explicit local PG/Redis/JWT env and scheduler disabled.
    - Verified live DB tables `platform`, `ministry_message_audit`, `key_value_store`, `platform_event`, `test_data_interaction`.
    - Verified constraints `uk_file_chunk`, `uk_key_value_store_key`, `uk_mma_order`.
    - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
    - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
- Result:
  - Red checks failed for the expected reasons: excessive 307 file entries and oversized source identity created placeholder rows; acceptance helper was missing before implementation.
  - Targeted backend green: `3 passed, 2 warnings`.
  - Targeted acceptance green: `2 passed`.
  - Scoped ruff: both `All checks passed!`.
  - Backend focused set: `254 passed, 2 warnings`.
  - Acceptance receive contract default: `31 passed, 5 skipped`.
  - Acceptance default full: `67 passed, 11 skipped`.
  - Device-management direct API: `98 passed, 3 skipped, 2 warnings`.
  - Live receive with integration and PG: `36 passed in 1.13s`; report `features/zheng-device-management/cheng-acceptance-tests/reports/round8_receive_307_business_final/summary.md`.
  - Live frontend acceptance with integration and PG: `5 passed in 1.06s`; report `features/zheng-device-management/cheng-acceptance-tests/reports/round8_live_frontend_final/summary.md`.
  - Environment note: `app/tests/conftest.py` runs `SQLModel.metadata.drop_all()` at direct API session teardown, so live service verification must prepare PG again after direct API tests if both use `dev_test_vul`.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 9: ask three reviewers for a fresh full review of the updated feature.

## Round 9 - 2026-07-10 10:38

### Inputs
- Feature: `zheng-device-management`
- Services reviewed: `vul`, `cheng-acceptance-tests`, `_hub/plans/zheng-device-management`
- Diff range: committed feature state after backend `30dc425`, acceptance `0ec9345`, root `59764f63`, mock `6c161db`
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, `ops.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: No findings requiring code changes.
- Reviewer B: No findings requiring code changes.
- Reviewer C: 2 current-feature P2 findings and 1 current-feature P3 finding:
  - P2: mock upstream endpoint `/api/ministry/upload` was exposed in normal runtime and JWT-exempt.
  - P2: 307 persisted raw unknown metadata into `file_data` and `data_content`.
  - P3: token refresh debug logging included upstream response bodies that can contain `accessToken`.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Mock upstream endpoint exposed in runtime | C | P2 | ACCEPT_CURRENT_FEATURE | Current feature added the mock receiver under production app routing and made it JWT-exempt; production runtime should fail closed unless `TEST_MODE=true`. |
| 307 persists raw unknown metadata | C | P2 | ACCEPT_CURRENT_FEATURE | Current feature writes 307 payload audit rows; unknown and oversized metadata should not be copied wholesale into JSON columns. |
| Token refresh logs upstream token bodies | C | P3 | ACCEPT_CURRENT_FEATURE | Non-blocking for loop stop, but current code logged response text containing `accessToken`; fixed because the change is narrow and improves ops safety. |

### Code Changes
- Changed files:
  - `vul/backend/app/config.py`
  - `vul/backend/app/integrations/ministry_conn/routers/inbound.py`
  - `vul/backend/app/integrations/ministry_conn/token_manager.py`
  - `vul/backend/app/middleware/jwt_middleware.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `vul/backend/tests/test_ministry_test_data_307_service.py`
  - `vul/backend/tests/test_ministry_token_manager.py`
- Summary:
  - `/api/ministry/upload` is no longer in static JWT exemptions and returns 404 unless `settings.TEST_MODE` is true.
  - Default `UPSTREAM_BASE_URL` now fails closed with an empty value instead of silently targeting localhost.
  - 307 persistence now stores normalized file metadata, drops unknown source keys, truncates only the known `reserved` field audit value, and records bounded error context on business failures.
  - Token refresh debug logs now omit request and response bodies.

### Verification
- Commands run:
  - Red checks before implementation:
    - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_persists_normalized_metadata_without_unknown_keys tests/test_ministry_test_data_307_service.py::test_test_data_307_failure_persists_bounded_error_context_without_unknown_payload -q`
    - `python -m pytest tests/test_ministry_dispatcher_routing.py::test_ministry_upload_mock_is_not_public_when_test_mode_false tests/test_ministry_dispatcher_routing.py::test_ministry_upload_mock_endpoint_disabled_when_test_mode_false -q`
    - `python -m pytest tests/test_ministry_token_manager.py::test_refresh_token_debug_log_omits_upstream_access_token -q`
  - Targeted green checks:
    - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_persists_normalized_metadata_without_unknown_keys tests/test_ministry_test_data_307_service.py::test_test_data_307_failure_persists_bounded_error_context_without_unknown_payload -q`
    - `python -m pytest tests/test_ministry_dispatcher_routing.py::test_ministry_upload_mock_is_not_public_when_test_mode_false tests/test_ministry_dispatcher_routing.py::test_ministry_upload_mock_endpoint_disabled_when_test_mode_false -q`
    - `python -m pytest tests/test_ministry_token_manager.py -q`
  - `python -m pytest tests/test_ministry_test_data_307_service.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_token_manager.py -q`
  - `python -m ruff check app/config.py app/middleware/jwt_middleware.py app/integrations/ministry_conn/routers/inbound.py app/integrations/ministry_conn/token_manager.py app/services/data_transfer_service.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_test_data_307_service.py tests/test_ministry_token_manager.py`
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py -q`
  - `python -m pytest app/tests/api/miit_report_device_management -q`
  - Prepared live DB with `tools/prepare_device_management_local_pg.py` and applied `vul/backend/sql/zheng_device_management_handoff.sql`.
  - Restarted backend on `http://127.0.0.1:8000`, PID `33124`, with local PG/Redis overrides, scheduler disabled, and `JWT_SECRET_KEY=[redacted]`.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
- Result:
  - Red checks failed for the expected reasons before implementation: raw 307 sentinel keys persisted, `/api/ministry/upload` was public/enabled with `TEST_MODE=false`, and token debug logs contained the upstream `accessToken`.
  - Targeted 307 green: `2 passed, 2 warnings`.
  - Targeted mock upload green: `2 passed, 2 warnings`.
  - Token manager green: `2 passed, 2 warnings`.
  - Combined Round 9 backend tests: `84 passed, 2 warnings`.
  - Scoped ruff: `All checks passed!`.
  - Protocol response/dispatcher/file/contract/307/audit/token set: `259 passed, 2 warnings`.
  - Device-management direct API: `98 passed, 3 skipped, 2 warnings`.
  - Live receive with integration and PG: `36 passed in 1.08s`; report `features/zheng-device-management/cheng-acceptance-tests/reports/round9_receive_final/summary.md`.
  - Live frontend acceptance with integration and PG: `5 passed in 0.92s`; report `features/zheng-device-management/cheng-acceptance-tests/reports/round9_live_frontend_final/summary.md`.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 10: accepted current-feature P2 findings were fixed and verified, so the loop needs one fresh round with no unresolved P0/P1/P2 before stopping.

## Round 10 - 2026-07-10 11:14

### Inputs
- Feature: `zheng-device-management`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`, `_hub/plans/zheng-device-management`
- Diff range: committed feature state after backend `8a1ae4f`, acceptance `0ec9345`, mock `6c161db`, root evidence `0a290b13`
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, `ops.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 current-feature P2 and 1 current-feature P3.
  - P2: 307 accepted conflicting top-level `tstType` and nested `tstReqParams.tstType`.
  - P3: 307 negative contract/mock coverage was incomplete.
- Reviewer B: 1 current-feature P2.
  - P2: checked-in dev/test env routed upstream ministry calls to `/api/ministry/upload`, which Round 9 disabled unless `TEST_MODE=true`.
- Reviewer C: 2 current-feature P2 findings and 1 current-feature P3.
  - P2: duplicate of Reviewer B, default dev env still targeted local mock upload.
  - P2: 307 `reserved` metadata allowed non-string object/list payloads to persist into JSON columns.
  - P3: rollback docs omitted `uk_key_value_store_key`.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Conflicting 307 `tstType` fields are accepted | A | P2 | ACCEPT_CURRENT_FEATURE | Contract fixtures carry both top-level and nested `tstType`; if both are present they must agree or the request can advertise one interface and execute another. |
| Default dev/test env targets disabled mock upload | B/C | P2 | ACCEPT_CURRENT_FEATURE | Round 9 intentionally disabled the in-app mock unless `TEST_MODE=true`; checked-in `.env.dev` and `app/tests/.env.local` must not silently point normal startup at that disabled path. |
| 307 `reserved` metadata remains unbounded for non-string values | C | P2 | ACCEPT_CURRENT_FEATURE | The current feature persists normalized 307 metadata; `reserved` must be bounded and typed before JSON persistence. |
| 307 negative contract/mock coverage is incomplete | A | P3 | ACCEPT_CURRENT_FEATURE | Non-blocking, but narrow to add 307 negative mock and backend contract evidence. |
| Rollback docs omit key-value constraint | C | P3 | ACCEPT_CURRENT_FEATURE | Non-blocking, but ops rollback should list every feature-added named constraint. |

### Code Changes
- Changed files:
  - `vul/backend/.env.dev`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/app/tests/.env.local`
  - `vul/backend/tests/test_ministry_config.py`
  - `vul/backend/tests/test_ministry_contract_templates.py`
  - `vul/backend/tests/test_ministry_test_data_307_service.py`
  - `cheng-mock-suite/mock_ministry/negative_cases.py`
  - `cheng-mock-suite/tests/test_cases.py`
  - `_hub/plans/zheng-device-management/ops.md`
- Summary:
  - 307 now rejects top-level `tstType` when it is non-integer or conflicts with nested `tstReqParams.tstType`.
  - 307 file metadata validation now requires `reserved` to be a string of at most 256 chars before persistence.
  - `.env.dev` and `app/tests/.env.local` no longer point upstream calls at `http://localhost:8001/api/ministry/upload`; they use fail-closed empty base URL plus real upstream path defaults.
  - Added backend config tests for fail-closed env behavior and backend contract/mock negative 307 evidence.
  - Ops rollback snippet now includes `uk_key_value_store_key`.

### Verification
- Commands run:
  - Red checks before implementation:
    - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_rejects_conflicting_top_level_tst_type tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_config.py -q`
    - `python -m pytest tests/test_cases.py::test_negative_mutations_cover_feature_interface_groups tests/test_cases.py::test_build_test_data_307_negative_cases -q`
  - Targeted green:
    - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_rejects_conflicting_top_level_tst_type tests/test_ministry_test_data_307_service.py::test_test_data_307_file_type_rejects_db_typed_metadata tests/test_ministry_config.py -q`
    - `python -m pytest tests/test_cases.py::test_negative_mutations_cover_feature_interface_groups tests/test_cases.py::test_build_test_data_307_negative_cases -q`
  - `python -m pytest tests/test_ministry_test_data_307_service.py tests/test_ministry_config.py tests/test_ministry_contract_templates.py -q`
  - `python -m pytest tests/test_cases.py -q`
  - `python -m ruff check app/services/data_transfer_service.py tests/test_ministry_test_data_307_service.py tests/test_ministry_config.py tests/test_ministry_contract_templates.py`
  - `python -m ruff check mock_ministry/negative_cases.py tests/test_cases.py`
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py tests/test_ministry_config.py -q`
  - `python -m pytest tests -q` in `cheng-mock-suite`
  - `python -m pytest app/tests/api/miit_report_device_management -q`
  - Prepared live DB with `tools/prepare_device_management_local_pg.py` and applied `vul/backend/sql/zheng_device_management_handoff.sql`.
  - Restarted backend on `http://127.0.0.1:8000`, PID `38852`, with local PG/Redis overrides, scheduler disabled, and `JWT_SECRET_KEY=[redacted]`.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q`
- Result:
  - Backend red checks failed for expected reasons: conflict `tstType` created a file placeholder, `reserved` object/string overflow was accepted, and env files still targeted disabled mock upload.
  - Mock red checks failed because 307 negative mutations were missing.
  - Backend targeted green: `20 passed, 2 warnings`.
  - Mock 307 negative green: `2 passed`.
  - Backend 307/config/contract set: `80 passed, 2 warnings`.
  - Mock-suite `tests/test_cases.py`: `6 passed`.
  - Scoped ruff: backend and mock-suite both `All checks passed!`.
  - Backend protocol focused set: `265 passed, 2 warnings`.
  - Mock-suite full: `59 passed`.
  - Device-management direct API: `98 passed, 3 skipped, 2 warnings`.
  - Live receive with integration and PG: `36 passed in 1.23s`; report `features/zheng-device-management/cheng-acceptance-tests/reports/round10_receive_final/summary.md`.
  - Live frontend acceptance with integration and PG: `5 passed in 1.31s`; report `features/zheng-device-management/cheng-acceptance-tests/reports/round10_live_frontend_final/summary.md`.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 11: accepted current-feature P2 findings were fixed and verified, so the loop needs one fresh round with no unresolved P0/P1/P2 before stopping.

## Round 11 - 2026-07-10 11:40

### Inputs
- Feature: `zheng-device-management`
- Services reviewed: `vul`, `cheng-acceptance-tests`, `_hub/plans/zheng-device-management`
- Diff range: committed feature state after backend `d3ee211`, mock `bb235f7`, acceptance `0ec9345`, root evidence `244411f2`
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, `ops.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: No findings requiring code changes.
- Reviewer B: 1 current-feature P2 and 1 current-feature P3.
  - P2: 307 optional params `logType`, `opCode`, and `timeStamp` could bypass validation and fail at DB persistence.
  - P3: live 307 acceptance did not check `file_transfer_record` placeholders.
- Reviewer C: 1 current-feature P2 and 1 unclear/current-feature P3.
  - P2: duplicate/expanded optional metadata issue covering `logType`, `orderIDLst`, `opCode`, `timeStamp`, and `sign`.
  - P3: outbound `client2` debug logs referenced raw/decrypted ministry response bodies.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 307 optional metadata can bypass validation before persistence | B/C | P2 | ACCEPT_CURRENT_FEATURE | Current feature persists 307 rows; known optional metadata must be typed and bounded before ORM/DB writes, including failure rows and audit JSON. |
| Live 307 acceptance misses file placeholder persistence | B | P3 | ACCEPT_CURRENT_FEATURE | Non-blocking, but it is narrow and strengthens the live evidence required for 307 file-backed/generated-response flows. |
| Outbound client logs decrypted ministry responses | C | P3 | ACCEPT_CURRENT_FEATURE | `client2.py` is in current feature diff and logging raw/decrypted bodies is a data-safety risk if wired later; fixed narrowly. |

### Code Changes
- Changed files:
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/app/integrations/ministry_conn/client2.py`
  - `vul/backend/tests/test_ministry_test_data_307_service.py`
  - `vul/backend/tests/test_ministry_client_logging.py`
  - `cheng-acceptance-tests/tests/common/ministry/live_requests.py`
  - `cheng-acceptance-tests/tests/blackbox/ministry/test_receive_contract.py`
- Summary:
  - 307 optional metadata now rejects non-int/out-of-range `logType` and `opCode`, non-string/overlong `orderIDLst`, non-string/overlong `timeStamp`, and non-string/overlong `sign`.
  - Success and failure `TestDataInteraction` rows now use sanitized optional metadata only; audit JSON omits invalid raw known fields.
  - Live 307 PG helper now checks corresponding `file_transfer_record` rows for order ID, direction, pending status, and file/generated-response metadata.
  - `client2` debug logging no longer references `resp.text` or decrypted `rb.rspMsgCnt`.

### Verification
- Commands run:
  - Red checks before implementation:
    - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_rejects_unsafe_optional_metadata tests/test_ministry_test_data_307_service.py::test_test_data_307_persists_sanitized_optional_metadata -q`
    - `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_requires_file_transfer_placeholder -q`
    - `python -m pytest tests/test_ministry_client_logging.py -q`
  - Targeted green:
    - `python -m pytest tests/test_ministry_test_data_307_service.py::test_test_data_307_rejects_unsafe_optional_metadata tests/test_ministry_test_data_307_service.py::test_test_data_307_persists_sanitized_optional_metadata -q`
    - `python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_requires_file_transfer_placeholder -q`
    - `python -m pytest tests/test_ministry_client_logging.py -q`
  - `python -m ruff check app/services/data_transfer_service.py app/integrations/ministry_conn/client2.py tests/test_ministry_test_data_307_service.py tests/test_ministry_client_logging.py`
  - `python -m ruff check tests/common/ministry/live_requests.py tests/blackbox/ministry/test_receive_contract.py`
  - `python -m pytest tests/test_ministry_test_data_307_service.py tests/test_ministry_client_logging.py -q`
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
  - `python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py tests/test_ministry_config.py tests/test_ministry_client_logging.py -q`
  - `python -m pytest app/tests/api/miit_report_device_management -q`
  - Prepared live DB with `tools/prepare_device_management_local_pg.py` and applied `vul/backend/sql/zheng_device_management_handoff.sql`.
  - Restarted backend on `http://127.0.0.1:8000`, PID `8688`, with local PG/Redis overrides, scheduler disabled, and `JWT_SECRET_KEY=[redacted]`.
  - `python -m pytest tests/blackbox/ministry/test_receive_contract.py -q` with integration/PG.
  - `python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q` with integration/PG.
  - `python -m pytest tests -q` in `cheng-acceptance-tests`.
- Result:
  - Backend red checks failed for expected reasons: unsafe optional metadata was accepted and created file placeholders.
  - Acceptance red check failed because the live helper did not require a `file_transfer_record` row.
  - Client logging red check failed because debug lines referenced `resp.text` and decrypted `rb.rspMsgCnt`.
  - Targeted 307 optional metadata green: `11 passed, 2 warnings`.
  - Targeted acceptance helper green: `1 passed`.
  - Client logging green: `1 passed`.
  - Scoped ruff: backend and acceptance both `All checks passed!`.
  - Backend 307/client targeted: `59 passed, 2 warnings`.
  - Acceptance receive default: `32 passed, 5 skipped`.
  - Backend protocol focused set: `277 passed, 2 warnings`.
  - Device-management direct API: `98 passed, 3 skipped, 2 warnings`.
  - Live receive with integration and PG: initial stricter helper run exposed an over-specific `object_id` expectation; after correcting helper to match real source metadata, retry result `37 passed in 0.91s`; report `features/zheng-device-management/cheng-acceptance-tests/reports/round11_receive_final_retry/summary.md`.
  - Live frontend acceptance with integration and PG: `5 passed in 0.99s`; report `features/zheng-device-management/cheng-acceptance-tests/reports/round11_live_frontend_final/summary.md`.
  - Acceptance default full: `68 passed, 11 skipped`.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 12: accepted current-feature P2 findings were fixed and verified, so the loop needs one fresh round with no unresolved P0/P1/P2 before stopping.

## Round 12 - 2026-07-10 12:03

### Inputs
- Feature: `zheng-device-management`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`, `_hub/plans/zheng-device-management`
- Diff range: committed feature state after backend `c5d928b`, acceptance `9f4d017`, mock `bb235f7`, root evidence `c4dbbead`
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, `contract.md`, `ops.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 current-feature P3.
  - P3: mock 307 negative cases recorded expected inner business failure but runner only validated outer `statusCode`.
- Reviewer B: 1 current-feature P3.
  - P3: acceptance PG prep helper omitted `file_transfer_record.reserved`, while live 307 helper queries that column.
- Reviewer C: No findings requiring code changes.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Mock 307 negatives do not validate inner business failure | A | P3 | ACCEPT_CURRENT_FEATURE | Non-blocking for stop condition, but narrow and directly improves 307 negative evidence quality. |
| Acceptance PG prep omits `reserved` column | B | P3 | ACCEPT_CURRENT_FEATURE | Non-blocking because handoff SQL already covers it, but the local prep helper should match the live helper and handoff SQL. |

### Code Changes
- Changed files:
  - `cheng-mock-suite/mock_ministry/negative_cases.py`
  - `cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
  - `cheng-mock-suite/tests/test_protocol_refactor_runner.py`
  - `cheng-acceptance-tests/tools/prepare_device_management_local_pg.py`
  - `cheng-acceptance-tests/tests/whitebox/ministry/test_prepare_device_management_pg.py`
- Summary:
  - Negative 307 mock cases now preserve `expected_business_result` and the contract runner validates plain JSON `rspMsgCnt.tstResParams.tstProcRslt` when that expectation is present.
  - Local acceptance PG preparation now adds `file_transfer_record.reserved varchar(256)` idempotently, matching the 307 live assertion and handoff SQL.

### Verification
- Commands run:
  - Red checks before implementation:
    - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_protocol_refactor_runner.py::test_contract_runner_rejects_307_negative_inner_business_success -q`
    - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/whitebox/ministry/test_prepare_device_management_pg.py -q`
  - Targeted green:
    - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_protocol_refactor_runner.py::test_contract_runner_rejects_307_negative_inner_business_success tests/test_cases.py::test_build_test_data_307_negative_cases -q`
    - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/whitebox/ministry/test_prepare_device_management_pg.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check mock_ministry/negative_cases.py mock_ministry/mocks/protocol_ministry_platform/runner.py tests/test_protocol_refactor_runner.py tests/test_cases.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tools/prepare_device_management_local_pg.py tests/whitebox/ministry/test_prepare_device_management_pg.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_file_endpoint.py tests/test_ministry_contract_templates.py tests/test_ministry_test_data_307_service.py tests/test_ministry_audit_replay.py tests/test_ministry_token_manager.py tests/test_ministry_config.py tests/test_ministry_client_logging.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python tools/prepare_device_management_local_pg.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/blackbox/ministry/test_receive_contract.py -q` with integration/PG.
- Result:
  - Mock red check failed for expected reason: the report stayed OK when a 307 negative case returned inner `tstProcRslt=0`.
  - Acceptance red check failed for expected reason: PG prep statements did not include `reserved`.
  - Mock targeted green: `2 passed`.
  - Acceptance prep targeted green: `1 passed`.
  - Scoped ruff: mock-suite and acceptance both `All checks passed!`.
  - Backend protocol focused set: `277 passed, 2 warnings`.
  - Mock-suite full: `60 passed`.
  - Acceptance default full: `69 passed, 11 skipped`.
  - Local PG prep: verified `uk_file_chunk`, `uk_mma_order`, `seeded_replay_rows=1`, `file_transfer_record=true`, `ministry_message_audit=true`.
  - Live receive with integration and PG: `37 passed in 0.90s`; report `features/zheng-device-management/cheng-acceptance-tests/reports/round12_receive_final/summary.md`.
  - Full mock-suite ruff including existing `tools/*.py` still reports 5 E402 issues in legacy tool entrypoints; scoped changed-file ruff is clean and the existing full-ruff issue is tracked separately as repository lint debt.

### Deferred / Rejected
- Deferred: full mock-suite ruff legacy `tools/*.py` E402 issues, not introduced by this feature.
- Rejected: none.
- Escalated: none.

### Next Step
- Stop: no unresolved P0/P1/P2 issues in Round 12. P3 findings were fixed and verified; no further review round is required by the loop stop condition.

## Round 13 - 2026-07-10 14:22

### Inputs
- Feature: `zheng-device-management`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`, `_hub/plans/zheng-device-management`
- Diff bases: `vul/master`, `cheng-mock-suite/main`, `cheng-acceptance-tests/main`
- Reviewers: exactly three independent read-only reviewers covering protocol/product semantics, persistence/regression, and security/operations.

### Reviewer Findings And Adjudication
| Finding | Severity | Scope | Decision |
| --- | --- | --- | --- |
| Interfaces 17/18/20 rejected protocol examples without `fileID/fileMD5` | P1 | current feature | ACCEPT; make channel IDs optional extensions and use protocol fields in delivery contracts. |
| Frontend claimed registration, negotiation, or report success for local-only writes | P1 | current feature | ACCEPT; rename affected actions, timestamps, and messages as local saves/marks/records. |
| Delivery package retained obsolete query-type synthetic success files | P1 | current feature | ACCEPT; regenerate 3/5/6 evidence as explicit unavailable failures. |
| 307 did not require the `tstType -> svcType` mapping `1->9, 2->10, 4->5` | P2 | current feature | ACCEPT; enforce one shared mapping. |
| Backend still classified interfaces 17-22 as refactor regression | P2 | current feature | ACCEPT; promote all six to delivery. |
| Manifest did not record post-rebase per-service comparison bases | P2 | current feature | ACCEPT; preserve creation `base` and add `verification_bases`. |
| Placeholder insertion had a select-then-insert unique-key race | P2 | current feature | ACCEPT; use a savepoint, catch `IntegrityError`, re-query, and merge. |
| 307 accepted chunk and size limits the file endpoint could not receive | P2 | current feature | ACCEPT; share configured file-channel bounds. |
| Existing file records silently accepted immutable metadata conflicts | P2 | current feature | ACCEPT; reject direction, total-chunk, service-type, and object conflicts. |
| PG preparation script bypassed the acceptance write-target guard | P2 | current feature | ACCEPT; expose one shared guard and call it before engine creation. |
| Device-management upload reads an unbounded file into memory | P2 | baseline | DEFER_OUT_OF_SCOPE; unchanged baseline endpoint, not introduced by this feature. |
| Middleware returns raw internal exception text | P2 | baseline | DEFER_OUT_OF_SCOPE; shared baseline middleware, not introduced by this feature. |
| ORM omitted `uk_file_chunk`; ops/API-prefix/status docs were inconsistent | P3 | current feature | ACCEPT; align ORM, docs, and status metadata. |
| Encrypted mock business result is delegated rather than locally decrypted | P3 | current feature | ACCEPT_AS_DISCLOSED_LIMIT; report warning and require linked live PG evidence. |

### Remediation
- Backend accepts protocol `name/dataType/objectID/svcType/reserved`; `fileID/fileMD5` are optional channel extensions.
- Backend delivery contract, mock fixtures, and report requests use the protocol example shape; live acceptance retains optional IDs to prove file-channel linkage.
- Query types 3/5/6 persist bounded criteria and return `tstProcRslt=1` with `test data query export is unavailable`, without synthetic SEND files.
- File placeholder merge now uses savepoint conflict recovery, channel-compatible bounds, strict service mapping, and immutable metadata conflict checks.
- Frontend and FastAPI descriptions explicitly distinguish local records from external ministry success.
- PG preparation and `PsqlProbe` share the same loopback-test/explicit-isolation write guard.
- Delivery report package, API prefix, per-service bases, and DDL/ORM metadata were aligned.

### Verification
- Backend protocol focused: `295 passed, 2 warnings`.
- Device-management direct API: `98 passed, 3 skipped, 2 warnings`.
- Vulnerability relation regression: `8 passed, 2 warnings`.
- Mock full: `61 passed`.
- Acceptance default full: `99 passed, 19 skipped`.
- PG/frontend focused acceptance: `31 passed`.
- Live receive + PostgreSQL: `45 passed`; `reports/round13_final_receive/summary.md`.
- Live frontend API: `5 passed`; `reports/round13_final_frontend/summary.md`.
- A frontend build was run during an earlier boundary-crossing check, but it is excluded from this feature's evidence and no frontend change is delivered.
- Handoff SQL: two consecutive successful executions on `localhost:54321/dev_test_vul`.
- Scoped Ruff and all worktree `git diff --check` commands: passed.
- Broad `backend/tests`: `472 passed`; four legacy live-command failures were narrowed to one inactive default port and three random non-empty signatures without a registered caller public key. They are outside this feature's interfaces and do not reproduce in the current protocol/live acceptance gates.

### Next Step
- Round 13 does not stop because it originally contained current-feature P1/P2 findings. Start a fresh Round 14 with exactly three read-only reviewers over the remediated diff.

## 2026-07-10 Review Loop Round 14

### Reviewers
- Reviewer A: 307 protocol/file-channel correctness and evidence consistency.
- Reviewer B: validation limits, transaction atomicity, and DDL/ORM alignment.
- Reviewer C: direct API compatibility, configuration safety, and operations handoff.

### Findings
- P1: file-backed 307 used the business orderID to create or update a PENDING placeholder instead of linking the already completed `/api/ministry/file` record whose orderID has the same 19-digit sequence.
- P1: protocol field limits and required file envelope counts diverged from the schema (`orderIDLst`, `procTime`, `name`, `dataType`, `objectID`, `reserved`, `numFiles`, `numTgzs`).
- P2: multi-file validation could mutate earlier records before a later conflict was found.
- P2: 307 did not enforce the file channel's configured chunk-count product bound.
- P2: PostgreSQL target protection inspected only obvious mutating SQL and could be bypassed by side-effecting SELECT expressions.
- P2: the direct API's intentional local-only behavior was still documented as backward compatible, and an empty `UPSTREAM_BASE_URL` produced an invalid relative outbound URL instead of a clear failure.
- P3: handoff DDL nullability/object length, evidence levels, contract paths, and local PG port documentation were stale.

### Remediation
- File-backed 307 now requires a completed RECEIVE file record with the same 19-digit order sequence and matching file identity/name. It enriches that record without changing its file orderID, completion state, path, or chunk evidence and never creates a PENDING business placeholder.
- All candidate files are queried and validated before a single nested savepoint applies metadata updates, so a later conflict leaves earlier records unchanged.
- Protocol counts and field bounds are strict and normalized into persisted `file_data`; file-channel total-size bounds are shared.
- `FileTransferRecord.object_id` and handoff SQL use length 1024; file identity columns are non-null with fail-fast operator checks.
- Acceptance guards every PostgreSQL statement on unsafe targets, including SELECT; isolated non-default targets still require the explicit override.
- Device-management direct APIs are documented as intentionally local-only. Retained outbound helpers require a non-empty `UPSTREAM_BASE_URL` and fail clearly before network I/O.
- Backend, mock, acceptance, feature manifest, contract, ops guide, and report evidence levels were aligned.

### Verification
- Backend protocol suite: `311 passed, 2 warnings`.
- Device-management direct API: `98 passed, 3 skipped, 2 warnings`.
- Vulnerability relation regression: `8 passed, 2 warnings`.
- Mock full: `61 passed`.
- Acceptance default full: `101 passed, 19 skipped`; all relevant live/PG skips were separately enabled.
- Live receive + PostgreSQL: `46 passed`; `reports/round14_final_receive/summary.md`.
- Live frontend direct API: `5 passed`; `reports/round14_final_frontend/summary.md`.
- Handoff SQL ran twice consecutively on `localhost:54321/dev_test_vul`.
- Scoped Ruff and all affected worktree `git diff --check` commands passed. A frontend build from an earlier boundary-crossing check is excluded from this feature evidence.

### Result
- Round 14 found current-feature P1/P2 issues and therefore does not satisfy the stop condition. Start a fresh Round 15 with exactly three independent read-only reviewers over the remediated diff.

## 2026-07-10 Review Loop Round 15

### Reviewers
- Reviewer A: 307 protocol correctness, file correlation, and validation limits.
- Reviewer B: persistence durability, query behavior, event/API semantics, and operations safety.
- Reviewer C: mock/acceptance/report consistency and delivery evidence levels.

### Findings
- P1: 307 business failures used `tstProcRslt=1`, while the authoritative protocol schema and enum SQL define `-1` as failure and allow only `-1..0`.
- P2: file-backed 307 accepted a weak completed flag without requiring a RECEIVE direction, complete chunk set, durable path, and successful unpack state.
- P2: file correlation performed one suffix query per metadata item and could update ambiguous records from unrelated file transactions sharing a sequence.
- P2: conflicting aliases such as `name/fileName`, `fileID/fileId`, and MD5 aliases were silently resolved instead of rejected.
- P2: optional protocol metadata did not enforce the schema bounds for `timeStamp` and `sign`, and `opCode` accepted values outside `AuditAction`.
- P2: locally created platform events left `report_time` null even though the frontend displays and filters the accepted event time.
- P2: direct APIs are intentionally local-only, but router tags, OpenAPI descriptions, schema labels, and top-level frontend tabs still used registration/negotiation/report wording.
- P2: acceptance classified query cases 3/5/6 as successful business evidence instead of explicit-unavailable evidence.
- P3: generic 307 acceptance IDs could collide across the six cases; local PG prep retained `object_id VARCHAR(256)`; empty upstream configuration was checked only after token/encryption side effects.

### Remediation
- Production, mock, acceptance, and report evidence now use `0` for success and `-1` for every 307 business failure.
- File-backed 307 performs one exact locked query for `0-0-<19-digit sequence>`, then matches in memory. It requires all expected chunks, completed RECEIVE state, non-empty durable path, successful unpack, and complete received-chunk evidence before any metadata update.
- Conflicting file aliases, overlong timestamp/sign values, and non-enum audit actions are rejected before persistence.
- Platform event creation records one accepted timestamp in `report_time`; event filtering and ordering use that field, and live frontend acceptance asserts it is present.
- Direct API router/OpenAPI/schema wording now consistently describes local saves, records, strategies, and information views. Frontend wording is outside this feature and was reverted.
- Query cases 3/5/6 are `L3 explicit-unavailable evidence`; acceptance IDs include the source order ID; PG prep and handoff DDL align on `object_id VARCHAR(1024)`.
- Empty `UPSTREAM_BASE_URL` now fails before token lookup, encryption, database lookup for token refresh, or network I/O. The team-owned `.env.dev` file itself is unchanged.

### Verification
- Backend 307/contract/config/direct API focused: `246 passed, 3 skipped, 2 dependency warnings`.
- Mock full: `61 passed`.
- Acceptance default full: `102 passed, 19 environment-gated skips`.
- Local PG preparation verified the expected tables and constraints on `127.0.0.1:54321/dev_test_vul`.
- Live receive + PostgreSQL: `47 passed`; `reports/round15_fixed_receive/summary.md`.
- Live frontend direct API: `5 passed`; `reports/round15_fixed_frontend/summary.md`.
- Handoff SQL executed twice consecutively on `localhost:54321/dev_test_vul`.
- Changed Python files in all three worktrees pass Ruff check and Ruff format check.
- No frontend build, UI change, or UI acceptance is claimed by this feature; frontend source is retained only as a read-only consumer-contract reference.

### Result
- Round 15 found current-feature P1/P2 issues and therefore does not satisfy the stop condition. Start a fresh Round 16 with exactly three independent read-only reviewers over the remediated diff.

## 2026-07-10 Review Loop Round 16

### Reviewers
- Reviewer A: protocol/business correctness and authoritative schema alignment.
- Reviewer B: persistence durability, ordering, SQL alignment, and operations safety.
- Reviewer C: frontend compatibility and handoff evidence integrity.

### Findings And Adjudication
| Finding | Severity | Decision |
| --- | --- | --- |
| A non-empty synthetic `file_path` satisfied the completed-file gate | P2 | ACCEPT; require an existing extracted directory under the configured file storage root and use real temporary artifacts in live acceptance. |
| Blank canonical aliases could discard a valid legacy alias value | P2 | ACCEPT; resolve one normalized non-empty value per alias family and reuse it everywhere. |
| Public 307 request/response schema retained `orderType/orderSubType` and flat `tstProcRslt` | P2/P3 | ACCEPT; align the exported schema and authoritative model with `dataType/dataSubType/tstResParams`. |
| Authoritative `FileInfo.svcType` used A.27 instead of A.20 `FileType` | P2 | ACCEPT; use `FileType` and model all six delivery fixtures through the authoritative request schema. |
| File outbound checked empty upstream configuration after archive/OSS/encryption side effects | P2 | ACCEPT; fail at `compress_and_upload()` entry and add a no-side-effect regression. |
| Frontend local-event display wording used legacy external status | P2 | DEFER_OUT_OF_SCOPE; frontend is not owned by this feature and the temporary UI change was reverted. Backend query ordering remains covered here. |
| Legacy null `report_time` rows sort before new events under PostgreSQL descending order | P2 | ACCEPT; filter/order by `coalesce(report_time, create_time)`, use NULLS LAST and stable ID ordering. |
| Latest live reports were linked from an ignored reports directory and run-results called Round 13 current | P2 | ACCEPT; copy the final fresh summaries/manifests/case evidence into the tracked report package and make the latest round current. |
| New safety tests were untracked | P2 process observation | ACCEPT_AS_HANDOFF_STEP; stage new test files before the next review so they are part of the visible feature diff. |
| Bootstrap `vul.sql` retained `object_id VARCHAR(256)` | P3 | ACCEPT; align it to 1024 and test bootstrap plus handoff SQL. |
| Read-side policy wording retained negotiation semantics | P3 | ACCEPT; rename API and ops descriptions to local policy configuration/history. |

### Remediation
- Added real filesystem durability and storage-root containment checks for file-backed 307 linkage.
- Acceptance creates and later removes real extracted-artifact directories under the backend file storage root; persistence assertions verify the path exists during the request.
- Alias families now share one normalized resolver, preventing blank-primary alias fallback errors.
- Public and authoritative 307 schemas now model `dataType/dataSubType` and nested `tstResParams`; `FileInfo.svcType` uses `FileType`.
- File outbound configuration is checked before reading, archiving, OSS upload, or encryption.
- Event queries use effective local record time for legacy compatibility. Frontend presentation is not modified or certified by this feature.
- Bootstrap and handoff SQL agree on `object_id VARCHAR(1024)`; policy wording is local-only throughout API/ops surfaces.

### Result
- Round 16 contains current-feature P2 findings and does not satisfy the stop condition. Complete verification/evidence packaging, then start a fresh Round 17 with exactly three independent read-only reviewers.

## 2026-07-10 Review Loop Round 18

### Inputs
- Feature: `zheng-device-management`.
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`, and tracked verification evidence.
- Diff bases: `vul/master`, `cheng-mock-suite/main`, `cheng-acceptance-tests/main`.
- Boundary: backend, SQL handoff, mock, acceptance, and evidence only; frontend source is read-only consumer context.

### Prior Findings Remediated
- The authoritative 307 `FileInfo` model now retains and validates file-channel IDs and MD5 aliases.
- `/api/ministry/file` now supports the unified encrypted payload format with legacy-compatible fallback, and a live encrypted `/file -> 307` acceptance case proves the completed file record is linked.
- Evidence is redacted and states that frontend UI was neither changed nor certified by this feature.

### Verification
- Backend file/307/schema suite: `188 passed, 2 dependency warnings`.
- Default acceptance: `100 passed, 20 expected environment-gated skips`.
- Live encrypted `/api/ministry/file -> 307`: `1 passed`.
- Tracked verification evidence sensitive-value scan: clean.
- Scoped Ruff and staged diff whitespace checks: passed.

### Reviewer Findings And Adjudication
| Reviewer | Lens | Result |
| --- | --- | --- |
| A | protocol/schema/file linkage | No findings requiring code changes. |
| B | persistence/crypto/regression | No findings requiring code changes. |
| C | security/operations/evidence | No findings requiring code changes. |

### Result
- Stop: no unresolved current-feature P0/P1/P2 issues.
