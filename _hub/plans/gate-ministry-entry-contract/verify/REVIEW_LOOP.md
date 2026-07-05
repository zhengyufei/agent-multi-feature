# Review Loop

## Round 1 - 2026-07-05 00:20

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: local worktree diff for T1 routing follow-up
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`

### Reviewer Findings

- Reviewer A: local main-agent review only. No current-feature blocker found for T1 routing.
- Reviewer B: local main-agent review only. Previously failing real-DB `ministry_ctx_code` persistence issue is fixed.
- Reviewer C: local main-agent review only. No new security/ops blocker found in T1; plaintext mock path remains guarded by `DEBUG`.

Note: the full skill workflow calls for three subagents. This run did not spawn subagents because the active tool rules require explicit user permission for subagent/parallel-agent work. A formal three-reviewer loop can be run later if requested.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Success-response `rspMsgCnt` source still belongs to response-envelope work | Local | P2 | DEFER_OUT_OF_SCOPE | T2 explicitly owns unified response encryption/envelope. T1 scope is routing gate and unknown-subtype behavior. |
| 302/307/309/303 mock cases return `statusCode=133` | Local | P2 | DEFER_OUT_OF_SCOPE | Requests reach handlers; remaining failures are handler/service payload mapping, not dispatcher routing. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/formatters/to_detection_task.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/models/detection_task.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_task_commands.py`
- Summary:
  - Added DEBUG-only plaintext mock routing support.
  - Added encrypted decode fallback for current ministry crypto test helpers.
  - Removed fallback routing for unknown subtype.
  - Aligned `ministry_ctx_code` with restored PostgreSQL `smallint` schema.
  - Updated task command tests to `/api/ministry/receive` and removed pytest return warnings.

### Verification

- Commands run:
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check app\integrations\ministry_conn\services\dispatcher.py app\integrations\ministry_conn\formatters\to_detection_task.py app\models\detection_task.py tests\test_ministry_dispatcher_routing.py tests\test_task_commands.py`
  - `$env:PYTHONPATH='.'; D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest tests -q`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --record-dir reports/t1-observe-current/mock-server --mode observe --send-case policy_302 --send-case test_data_307_tst_type_1 --send-case device_cmd_309 --send-case platform_event_303 --send-case unknown_subtype_399 --output reports/t1-observe-current/result.json`
- Result:
  - Ruff: `All checks passed!`
  - Pytest: `13 passed in 8.99s`
  - Mock observe: exit code 0, report `ok=true`

### Deferred / Rejected

- Deferred:
  - T2 response-envelope success-path `rspMsgCnt` normalization.
  - Handler/service mapping for 302/307/309/303 mock cases returning `statusCode=133`.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no code changes required for current T1 routing review round. Continue with T2/T4 handler and response-envelope work.

## Round 2 - 2026-07-05 07:37

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: local worktree diff for T2 response envelope/encryption normalization
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`

### Reviewer Findings

- Reviewer A:
  - Response encryption used the local platform public key instead of caller/group key.
  - Successful inner signatures used `success` while outer envelopes returned `success.`.
  - Data-transfer inner responses used legacy `orderType/orderSubType` fields.
  - Statistics subtypes `201/202/203` were registered under the wrong route key.
  - Outer envelope parse errors could bypass encrypted error responses.
  - Final convergence review: no findings requiring code changes.
- Reviewer B:
  - Response encryption used the local platform public key instead of caller/group key.
  - Unified task/work-order handlers returned outer ACK dictionaries as encrypted inner payloads.
  - Password dictionary ACK could return before persistence commit.
  - Malformed inner payloads could still dispatch after JSON parse failure.
  - Data-transfer persistence could commit before response encryption succeeded.
  - Final convergence review after fixes: no findings requiring code changes.
- Reviewer C:
  - Response encryption used the local platform public key instead of caller/group key.
  - Successful inner signatures used `success` while outer envelopes returned `success.`.
  - Caller-key lookup failure could bypass encrypted error envelopes.
  - RegisterHandler non-happy paths returned outer ACK dictionaries.
  - Decrypted ministry payloads were logged verbatim.
  - Final convergence review: no findings requiring code changes.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Response encryption used local `SM2_PUBLIC_KEY` | A/B/C | P1 | ACCEPT_CURRENT_FEATURE | T2 requires caller/group/platform key semantics to be correct. |
| Success signature text mismatched outer `statusText` | A/C | P2 | ACCEPT_CURRENT_FEATURE | Inner `sign` must match returned envelope fields. |
| Task/work-order handlers returned outer ACK dictionaries | B | P1 | ACCEPT_CURRENT_FEATURE | Dispatcher now encrypts handler output as inner payload. |
| Data-transfer inner responses used `orderType/orderSubType` | A | P1 | ACCEPT_CURRENT_FEATURE | Contract requires `dataType/dataSubType` for data-transfer paths. |
| Password dictionary ACK before commit | B | P2 | ACCEPT_CURRENT_FEATURE | Success ACK must not precede durable command persistence. |
| Caller-key lookup failure bypassed encrypted errors | C | P2 | ACCEPT_CURRENT_FEATURE | Error envelope must survive DB lookup failures where group key is available. |
| RegisterHandler non-happy paths returned outer ACK dictionaries | C | P2 | ACCEPT_CURRENT_FEATURE | Duplicate/unsupported paths must still return inner payloads. |
| `201/202/203` registered under wrong route key | A/B/C | P1 | ACCEPT_CURRENT_FEATURE | Normative `dataType=1` stats messages must route to RegisterHandler. |
| Malformed inner payloads still dispatched | B | P2 | ACCEPT_CURRENT_FEATURE | Bad decrypted payloads must return decode error without persistence. |
| Decrypted payloads logged verbatim | C | P2 | ACCEPT_CURRENT_FEATURE | Logs should keep route metadata, not encrypted payload contents. |
| Outer envelope parse errors bypassed encrypted errors | A | P2 | ACCEPT_CURRENT_FEATURE | Invalid outer JSON must return encrypted `param_decode_error`. |
| Data-transfer commit before response encryption | B | P2 | ACCEPT_CURRENT_FEATURE | Moving encryption to dispatcher created a persistence/ACK ordering risk. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/api/data_transfer.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/api/work_order.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/base.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/pwd_dict_sync_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/registry.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/vul_sync_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/models/platform_extra.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/data_transfer_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/task_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/work_order_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_response_payloads.py`
- Summary:
  - Dispatcher owns final response encryption for success and error envelopes.
  - Response headers use `X-Enc-Key`, `X-Enc-Key-G`, `X-Enc-Nonce`, and `X-Enc-Auth-Tag`.
  - Recipient key resolution uses `Platform.public_key` by `orgCode/ispCode`, falling back only to `SM2_GROUP_PUBLIC_KEY`.
  - Service/handler outputs are plain inner payloads; data-transfer uses `dataType/dataSubType`, task/work-order uses `orderType/orderSubType`.
  - `201/202/203` route as `dataType=1`; `301-309` route as `dataType=2`.
  - Bad outer/inner payloads return encrypted `param_decode_error` without routing.
  - Ministry logs no longer include decrypted payload bodies.
  - Data-transfer persistence commits after response encryption succeeds, rolling back pending sessions on response construction failure.

### Verification

- Commands run:
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check <touched T2 files>`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m py_compile <touched T2 Python modules>`
  - `$env:PYTHONPATH='.'; D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest tests\test_ministry_dispatcher_routing.py tests\test_ministry_response_payloads.py -q`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\send_case.py --case policy_302 --base-url http://127.0.0.1:8001 --plain`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\send_case.py --case unknown_subtype_399 --base-url http://127.0.0.1:8001 --plain`
- Result:
  - Ruff: `All checks passed!`
  - Py compile: passed
  - Pytest: `39 passed, 2 warnings`
  - Backend restarted on port `8001`, latest observed PID `11904`
  - `GET /api/ministry/receive`: `405`
  - `policy_302`: HTTP `200`, `statusCode=0`, `statusText=success.`
  - `unknown_subtype_399`: HTTP `200`, `statusCode=1`, `statusText=ID不存在`
  - Header spot-check: `rspMsgCnt` plus all four `X-Enc-*` headers present

### Deferred / Rejected

- Deferred:
  - Duplicate `orderID` idempotency/replay policy for real persisted business rows remains in T4 audit/idempotency scope.
  - Formal outbound mock evidence remains limited because inbound receive cases do not trigger backend outbound calls.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no code changes required after final convergence review. Continue with the next task after committing T2.

## Round 3 - 2026-07-05 08:20

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: updated local worktree diff for T2 response envelope plus command ACK pending-commit follow-up
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`

### Reviewer Findings

- Reviewer A (Volta):
  - Found that delayed scheduler callbacks for ticket/task ACK paths bypassed the old service-layer guard and would schedule non-scan task types.
  - Final focused review after the guard fix: no findings requiring code changes.
- Reviewer B (Laplace):
  - Final focused review after command ACK pending-commit changes: no findings requiring code changes.
- Reviewer C (Newton):
  - Found that command ACK paths could commit before encrypted ACK construction.
  - After pending-commit changes: no findings requiring code changes.
  - Confirmed `Task.order_id` versus `DetectionTask.ministry_order_id` duplicate-check mismatch does not block T2 response-envelope safety and fits T4 idempotency scope.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Command ACK paths could commit before encrypted ACK construction | Newton | P2 | ACCEPT_CURRENT_FEATURE | T2 moved response encryption to dispatcher, so persistence must not commit until encrypted response construction succeeds. |
| Delayed scheduler callbacks bypassed task-type eligibility guard | Volta | P2 | ACCEPT_CURRENT_FEATURE | The pending-commit fix must preserve the previous domain behavior that only `VUL_SCAN` and `WEAK_PWD_SCAN` tasks are scheduler-registered. |
| `Task.order_id` versus `DetectionTask.ministry_order_id` duplicate-check mismatch | Newton | P2 | DEFER_OUT_OF_SCOPE | This is a replay/idempotency policy issue, not a T2 response-envelope blocker; T4 owns audit/idempotency. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/base.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/pwd_dict_sync_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/vul_sync_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/task_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/ticket_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_response_payloads.py`
- Summary:
  - Added `PendingCommitResponse` support for deferred session commit/rollback and optional after-commit callbacks.
  - Dispatcher now encrypts pending ACK payloads before committing handler sessions, and rolls back if response construction fails.
  - Ticket/task/pwd/vul handlers return pending responses instead of committing before the encrypted ACK exists.
  - Ticket/task scheduler registration and vulnerability background sync run only after commit succeeds.
  - Ticket/task delayed scheduler registration preserves the existing `VUL_SCAN`/`WEAK_PWD_SCAN` eligibility guard.

### Verification

- Commands run:
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check <all touched T2 backend files and tests>`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m py_compile <all touched T2 backend modules>`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py -q`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\send_case.py --case policy_302 --base-url http://127.0.0.1:8001`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\send_case.py --case unknown_subtype_399 --base-url http://127.0.0.1:8001`
- Result:
  - Ruff: `All checks passed!`
  - Py compile: passed
  - Pytest: `44 passed, 2 warnings`
  - Backend restarted on port `8001`, latest observed PID `41968`
  - `policy_302`: HTTP `200`, `statusCode=0`, `statusText=success.`, all four `X-Enc-*` headers present
  - `unknown_subtype_399`: HTTP `200`, `statusCode=1`, `statusText=ID不存在`

### Deferred / Rejected

- Deferred:
  - Duplicate `orderID` idempotency/replay policy for real persisted business rows remains in T4 audit/idempotency scope.
  - Formal outbound mock evidence remains limited because inbound receive cases do not trigger backend outbound calls.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no findings requiring code changes after final focused convergence review. Commit T2, then continue with T3 `/api/ministry/file`.

## Round 4 - 2026-07-05 08:55

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: local worktree diff for T3 `/api/ministry/file`
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`

### Reviewer Findings

- Reviewer A (Volta):
  - Found file metadata signature verification still used local `SM2_PUBLIC_KEY`; accepted and fixed.
  - Final focused review: no findings requiring code changes.
- Reviewer B (Laplace):
  - No findings requiring code changes.
  - Final focused review after caller-key fix: no findings requiring code changes.
- Reviewer C (Newton):
  - Found group-key fallback could be used for inbound file metadata signature verification; accepted and fixed.
  - Final focused review: no findings requiring code changes.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| File metadata signature used local platform public key | Volta | P1 | ACCEPT_CURRENT_FEATURE | Contract says inbound `sign` is verified with caller public key; local public key is not a caller key. |
| Group-key fallback used for inbound metadata authentication | Newton | P1 | ACCEPT_CURRENT_FEATURE | Group key fallback is acceptable for encrypted error responses, not for authenticating inbound file metadata. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/config.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/routers/inbound.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_file_endpoint.py`
- Summary:
  - Added `/api/ministry/file` to JWT exempt URLs.
  - File endpoint passes `X-Enc-Key-G` into the file service and returns encrypted envelopes with `X-Enc-*` response headers.
  - File metadata decrypt uses ministry inbound crypto and file decrypt uses private-key paths, with group private-key fallback only for `X-Enc-Key-G`.
  - Added exact caller-key lookup for inbound authentication; response fallback remains separate.
  - File metadata signature verification uses exact caller public key and rejects processing when it is unavailable.

### Verification

- Commands run:
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check backend\app\config.py backend\app\integrations\ministry_conn\routers\inbound.py backend\app\integrations\ministry_conn\services\file_services.py backend\app\integrations\ministry_conn\services\dispatcher.py backend\tests\test_ministry_file_endpoint.py backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest backend\tests\test_ministry_file_endpoint.py backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py -q`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m py_compile backend\app\config.py backend\app\integrations\ministry_conn\routers\inbound.py backend\app\integrations\ministry_conn\services\file_services.py backend\app\integrations\ministry_conn\services\dispatcher.py backend\tests\test_ministry_file_endpoint.py`
  - Multipart `POST http://127.0.0.1:8001/api/ministry/file` with invalid encrypted args
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\send_case.py --case policy_302 --base-url http://127.0.0.1:8001`
- Result:
  - Ruff: `All checks passed!`
  - Pytest: `49 passed, 2 warnings`
  - Py compile: passed
  - Backend restarted on port `8001`, latest observed PID `26140`
  - `/api/ministry/file`: HTTP `200`, `statusCode=133`, `statusText=系统异常`, all four `X-Enc-*` response headers present
  - `/api/ministry/receive` `policy_302`: HTTP `200`, `statusCode=0`, `statusText=success.`

### Deferred / Rejected

- Deferred:
  - Full happy-path encrypted multipart fixture for reusable contract tests remains in T5 contract-test expansion.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no findings requiring code changes after final focused convergence review. Commit T3, then continue with T4 audit/idempotency.

## Round 5 - 2026-07-05 10:05

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: local worktree diff for T4 audit/idempotency/replay
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`

### Reviewer Findings

- Reviewer A (Volta):
  - Found business duplicate fallback used exact-one-row semantics, which could miss multi-row `305/306` duplicates.
  - Final review: no findings requiring code changes.
- Reviewer B (Laplace):
  - Found in-flight `received` reservation stealing by duplicate requests.
  - Found malformed retry could demote terminal audit rows to `failed`.
  - Found in-flight duplicate could terminalize before the owner request succeeded.
  - Found stale `received` audit plus existing business row should replay success instead of returning in-flight error.
  - Final review: no findings requiring code changes.
- Reviewer C (Newton):
  - Found terminal audit `request_id` overwrite could bypass `308/309` replay.
  - Found audit reservation fail-open could allow idempotent data routes to mutate business tables without audit state.
  - Found in-flight duplicate should not receive success before the owner commits.
  - Final review: no findings requiring code changes.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Terminal audit `request_id` overwrite can bypass replay | Newton | P1 | ACCEPT_CURRENT_FEATURE | `308/309` rely on audit as the replay gate. |
| Audit reservation fail-open for idempotent data routes | Newton | P1 | ACCEPT_CURRENT_FEATURE | T4 audit state is part of the idempotency gate. |
| In-flight `received` reservation stealing | Laplace | P1 | ACCEPT_CURRENT_FEATURE | Duplicate requests must not become the owner reservation. |
| Malformed retry demotes terminal audit rows | Laplace | P1 | ACCEPT_CURRENT_FEATURE | Terminal replay state must survive bad retries. |
| In-flight duplicate terminalizes before owner succeeds | Laplace | P1 | ACCEPT_CURRENT_FEATURE | Non-owner duplicates must not mark owner work as successful. |
| In-flight duplicate receives success before owner commits | Newton | P1 | ACCEPT_CURRENT_FEATURE | Duplicate callers must not receive success while durable owner work is unresolved. |
| Stale `received` with existing business row returns in-flight error | Laplace | P1 | ACCEPT_CURRENT_FEATURE | If durable business state exists, fallback-capable routes should replay success. |
| Business duplicate fallback uses exact-one-row semantics | Volta | P2 | ACCEPT_CURRENT_FEATURE | Multi-row routes such as `305/306` need existence checks, not exact-one checks. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/models/ministry_audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/models/__init__.py`
  - `features/gate-ministry-entry-contract/vul/backend/sql/vul.sql`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
- Summary:
  - Added `ministry_message_audit` model/table for raw outer body, headers, inner message, response body, status, error, route, and replay count.
  - Dispatcher records received/failed/responded states and fails closed for idempotent data routes when audit reservation cannot be persisted.
  - RegisterHandler checks audit and business-table fallback before invoking `DataTransferService`.
  - `201-203` and `301-307` use business `order_id` fallback; `308/309` use audit reservation/replay state.
  - Existing `received/responded/replayed` audit ownership cannot be stolen by later `received` writes.
  - Terminal audit rows are not demoted by malformed retries.
  - In-flight duplicates do not call service and receive non-success until the owner request reaches durable success; stale `received` with existing business row replays success.
  - Business duplicate fallback now uses an existence query with `limit(1)`.
  - Local PostgreSQL `vul` database was updated with the new audit table DDL.

### Verification

- Commands run:
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check <T4 touched modules and T1-T3 regression tests>`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest backend\tests\test_ministry_audit_replay.py backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py backend\tests\test_ministry_file_endpoint.py -q`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m py_compile <T4 touched modules/tests>`
  - Local PostgreSQL DDL apply/column verification for `ministry_message_audit` in database `vul`.
  - Local PostgreSQL dispatcher spot for `dataSubType=307` audit write.
  - Local PostgreSQL duplicate `dataSubType=308` spot with fake service.
- Result:
  - Ruff: `All checks passed!`
  - Pytest: `74 passed, 2 warnings`
  - Py compile: passed
  - `ministry_message_audit` exists in local `vul` database with expected columns.
  - `307` audit spot: HTTP `200`, status `responded`, route `[2, 307]`, inner subtype `307`, response status `0`.
  - `308` replay spot: first HTTP `200`, second HTTP `200`, fake service calls `1`, audit status `responded`, replay count `1`, route `[2, 308]`.

### Deferred / Rejected

- Deferred:
  - Full reusable contract-test template remains T5 scope.
  - Production migration packaging remains project deployment scope because this repo has no Alembic versions directory.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no findings requiring code changes after final reviewer convergence. Commit T4, then continue with T5 contract tests.

## Round 6 - 2026-07-05 10:45

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: local worktree diff for T5 reusable contract-test templates
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/t5-contract-tests-plan.md`

### Reviewer Findings

- Local review only. The active tool rules require explicit user permission for subagent/parallel-agent work, so no subagents were spawned.
- Found the first helper version carried endpoint metadata in a fake `_contract_endpoint` envelope field.
- Found the path-contract test initially double-prefixed `APIRouter` route paths.
- No remaining blocker after fixes.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Fake `_contract_endpoint` field made the outer envelope less faithful to real ministry requests | Local | P2 | ACCEPT_CURRENT_FEATURE | Contract tests should keep the request body limited to real outer-envelope fields. |
| Route-path assertion double-prefixed `/api/ministry` | Local | P3 | ACCEPT_CURRENT_FEATURE | `APIRouter.routes` already exposes full route paths in this app; the test needed to assert those directly. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/tests/ministry_contract_templates.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_contract_templates.py`
- Summary:
  - Added reusable `ReceiveContractCase` and `FileContractCase` templates.
  - Added minimum success coverage for interfaces 15, 17, 24, 29, and 33.
  - Added negative templates for unknown subtype and audit-reservation failure.
  - Added explicit route-path assertions for `/api/ministry/receive` and `/api/ministry/file`.
  - Kept the T5 scope to existing-entry contract verification; no Zheng Yufei new-interface feature implementation was added.

### Verification

- Commands run:
  - `conda run -n vul-backend-py311 python -m pytest tests\test_ministry_contract_templates.py -q`
  - `conda run -n vul-backend-py311 python -m pytest tests\test_ministry_contract_templates.py tests\test_ministry_dispatcher_routing.py tests\test_ministry_file_endpoint.py tests\test_ministry_audit_replay.py tests\test_ministry_response_payloads.py -q`
  - `conda run -n vul-backend-py311 python -m pytest tests -q`
  - `conda run -n vul-backend-py311 ruff check tests\test_ministry_contract_templates.py tests\ministry_contract_templates.py`
  - `conda run -n vul-backend-py311 python -m py_compile tests\test_ministry_contract_templates.py tests\ministry_contract_templates.py`
- Result:
  - Focused T5 pytest: `9 passed, 1 warning`
  - Related ministry regression pytest: `83 passed, 2 warnings`
  - Broader backend tests: `91 passed, 2 warnings`
  - Ruff: `All checks passed!`
  - Py compile: passed

### Deferred / Rejected

- Deferred:
  - Future rows for 5/6, 7/8, 17-22, and 29-32 remain simple case-table expansion.
  - Full real-crypto multipart integration fixture remains outside this T5 unit contract-template scope.
- Rejected:
  - Adding production code for Zheng Yufei's new interfaces in T5.
- Escalated:
  - None.

### Next Step

Stop: T5 contract-test template has no remaining review blocker. Commit T5, then move to the next uncompleted phase after the project owner confirms the next scope.

## Round 7 - 2026-07-05 12:39

### Inputs

- Feature: `gate-ministry-entry-contract`
- Stable mock repo: `D:\work\multi-feature_cheng\ministry-mock-suite`
- Stable mock commit: `114c488 test: add semantic compare case manifest`
- Stable test repo: `D:\work\multi-feature_cheng\cheng-acceptance-tests`
- Stable test commit: `737accd test: add ministry semantic compare harness`
- Baseline backend worktree: `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline`
- Baseline branch: `codex/verify-master-baseline`, created from `master`
- Feature backend worktree: `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul`
- Feature branch: `zheng/20260702/feature/gate-ministry-entry-contract`
- Evidence directory: `D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\semantic-compare`

### Reviewer Findings

- Two subagents ran the same fixed probe harness against different backend worktrees.
- Baseline probe generated `semantic-compare/baseline.json` and `semantic-compare/baseline.md`.
- Feature probe generated `semantic-compare/feature.json` and `semantic-compare/feature.md`.
- Main thread compared both JSON reports and generated `semantic-compare/compare.json` and `semantic-compare/compare.md`.
- No regression was detected by the semantic comparison gate.

### Semantic Comparison

| case | classification | baseline statusCode | feature statusCode |
| --- | --- | ---: | ---: |
| `policy_302` | `expected_fix` | 7 | 0 |
| `test_data_307_tst_type_1` | `expected_fix` | 7 | 0 |
| `device_cmd_309` | `expected_fix` | 7 | 0 |
| `platform_event_303` | `expected_fix` | 7 | 0 |
| `unknown_subtype_399` | `expected_fix` | 7 | 1 |

### Verification

- Commands run:
  - `conda run -n vul-backend-py311 python -m pytest tests\test_semantic_compare_manifest.py -q` in the stable mock repo
  - `conda run -n vul-backend-py311 python -m pytest -q` in the stable mock repo
  - `conda run -n vul-backend-py311 python -m pytest tests\blackbox\ministry\test_semantic_compare.py -q` in the stable test repo
  - `conda run -n vul-backend-py311 python -m pytest -q` in the stable test repo
  - `conda run -n vul-backend-py311 python tools\run_ministry_semantic_probe.py ...` for baseline
  - `conda run -n vul-backend-py311 python tools\run_ministry_semantic_probe.py ...` for feature
  - `conda run -n vul-backend-py311 python tools\compare_ministry_semantic_reports.py --baseline-json ... --feature-json ... --output-json ... --output-md ...`
- Result:
  - Mock manifest focused pytest: `2 passed`
  - Stable mock repo pytest: `8 passed`
  - Semantic harness focused pytest: `4 passed`
  - Stable test repo pytest: `15 passed, 4 skipped`
  - Semantic compare CLI: exit code `0`
  - Compare verdict: `PASS`

### Deferred / Rejected

- Deferred:
  - Baseline `.env.dev` still contains old host values because the comparison run used process-level local PostgreSQL/Redis overrides instead of editing the baseline worktree.
  - The `conda run` server wrapper emitted a Windows GBK `UnicodeEncodeError` while flushing backend output after probe completion; the JSON/MD evidence was written correctly.
- Rejected:
  - Directly testing on `master`; the baseline used `codex/verify-master-baseline`.
  - Switching or modifying the stable mock/test repos during branch comparison.
- Escalated:
  - None.

### Next Step

Stop: baseline-vs-feature semantic comparison passed. The next development phase can use the fixed mock/test repos and the generated semantic-compare evidence as the branch-equivalence gate.

## Round 8 - 2026-07-05 14:03

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: current working-tree diff after T5 semantic-compare gate and review-loop fixes
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/semantic-compare/compare.md`

### Reviewer Findings

- Reviewer A:
  - P1: `/api/ministry/receive` signature verification used group-key fallback when exact caller key was missing.
  - P2: pending handler committed business state before terminal response audit was durable.
  - P2: mock contract runner expected `133` for `unknown_subtype_399`, but semantic contract expects `1`.
- Reviewer B:
  - P1: receive signature verification used group-key fallback as caller auth.
  - P1: pending data routes could commit before terminal audit succeeded.
  - P2: file chunk lock used `threading.RLock`, ineffective for async same-loop concurrency.
  - P2: mock contract runner expected the wrong unknown-subtype business code.
- Reviewer C:
  - P1: receive fell back to group key for unknown callers.
  - P2: terminal audit failure could leave committed business state.
  - P2: public file upload endpoint lacked resource bounds.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Receive signature verification uses group-key fallback | A/B/C | P1 | ACCEPT_CURRENT_FEATURE | The contract requires caller public key verification; group key is only acceptable for error-response encryption fallback. |
| Pending handler commits before terminal audit is durable | A/B/C | P1/P2 | ACCEPT_CURRENT_FEATURE | Data route replay and ops state depend on terminal audit; audit failure must happen before business commit. |
| File chunk lock ineffective under async concurrency | B | P2 | ACCEPT_CURRENT_FEATURE | File upload can receive concurrent same-`fileID` chunks on the same event loop. |
| Mock runner expects wrong unknown-subtype business code | A/B | P2 | ACCEPT_CURRENT_FEATURE | The semantic contract and compare evidence expect `unknown_subtype_399` to return `statusCode=1`. |
| File upload endpoint lacks resource bounds | C | P2 | ACCEPT_CURRENT_FEATURE | `/api/ministry/file` is JWT-exempt, so chunk count and chunk size must be bounded. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/routers/inbound.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_file_endpoint.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/tests/test_protocol_refactor_runner.py`
- Summary:
  - `/api/ministry/receive` now requires an exact caller public key for signed payload verification; group key remains only as error-response encryption fallback.
  - Pending responses write terminal response audit through the pending business DB session before business commit.
  - File chunk handling now validates filename/path, extracted names, max chunk count, max per-chunk size, max total size, async per-file lock, and unique temp chunk names before atomic replace.
  - `/api/ministry/file` encrypted ACK/error responses include `X-Enc-Auth-Tag-File`.
  - Audit storage redacts crypto headers, outer `reqMsgCnt`, and non-routing inner payload fields.
  - Mock contract runner validates outer business `statusCode`, including `unknown_subtype_399 == 1`.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_dispatcher_routing.py::test_encrypted_receive_requires_exact_caller_public_key tests\test_ministry_dispatcher_routing.py::test_pending_response_rolls_back_when_response_audit_fails tests\test_ministry_file_endpoint.py::test_file_service_rejects_excessive_total_chunks tests\test_ministry_file_endpoint.py::test_file_service_rejects_oversized_chunk_before_write tests\test_ministry_file_endpoint.py::test_file_service_serializes_same_file_id_chunk_processing -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files/tests>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry\mocks\protocol_ministry_platform\runner.py tests\test_protocol_refactor_runner.py`
- Result:
  - Focused backend regression tests: `5 passed, 2 warnings`
  - Backend full pytest: `105 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite full pytest: `29 passed`
  - Mock suite ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - Full real-crypto semantic compare remains a later acceptance expansion; this round preserved it as non-blocking because backend crypto paths have direct tests and the existing semantic gate is intentionally narrow.
- Rejected:
  - Treating `.env.dev` local runtime values as a current diff blocker; `git diff -- backend/.env.dev` is empty in the feature worktree.
- Escalated:
  - None.

### Next Step

Continue to round 9. Round 8 accepted and fixed current-feature P1/P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 9 - 2026-07-05 14:21

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: current working-tree diff after Round 8 fixes
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/semantic-compare/compare.md`

### Reviewer Findings

- Reviewer A:
  - P2: contract runner still accepted missing/invalid business `statusCode`.
- Reviewer B:
  - P2: contract runner still accepted missing/invalid business `statusCode`.
  - P2: file chunk lock could be released by a cancelled waiter.
- Reviewer C:
  - P2: multipart size limit ran after request parsing.
  - P2: archive extraction remained unbounded.
  - P2: cancelled upload waiter could release another request's lock.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Contract runner accepts missing/invalid business `statusCode` | A/B | P2 | ACCEPT_CURRENT_FEATURE | Contract mode must reject HTTP 200 responses that are not valid ministry outer envelopes. |
| Cancelled file-upload waiter can release another request's lock | B/C | P2 | ACCEPT_CURRENT_FEATURE | Same-`fileID` serialization must remain valid under client disconnect/retry cancellation. |
| Multipart size limit runs after request parsing | C | P2 | ACCEPT_CURRENT_FEATURE | `/api/ministry/file` is public/JWT-exempt; oversized multipart requests must be rejected before route parsing. |
| Archive extraction remains unbounded | C | P2 | ACCEPT_CURRENT_FEATURE | Compressed payload expansion can bypass encrypted chunk-size bounds. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/config.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/main.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/middleware/ministry_file_size.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/sm/file_encrypt.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_file_endpoint.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/tests/test_protocol_refactor_runner.py`
- Summary:
  - Contract mode now fails expected send-cases when response body is invalid JSON, lacks `statusCode`, or has non-integer `statusCode`; observe mode records warnings.
  - File lock release now tracks whether the current task acquired the async lock before releasing it.
  - Added `/api/ministry/file` request body limit middleware that rejects oversized Content-Length before multipart route parsing.
  - Added configurable ministry file limits in settings for request bytes, chunks, chunk bytes, total bytes, extracted file count, extracted entry bytes, and extracted total bytes.
  - `extract_tar_gz_files` now rejects too many entries, oversized entries, and oversized decompressed totals before reading entry content.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_protocol_refactor_runner.py::test_contract_runner_rejects_missing_or_invalid_business_status -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_file_endpoint.py::test_file_lock_waiter_cancel_does_not_release_holder tests\test_ministry_file_endpoint.py::test_file_service_serializes_same_file_id_chunk_processing -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_file_endpoint.py::test_ministry_file_request_body_limit_rejects_before_route tests\test_ministry_file_endpoint.py::test_extract_tar_gz_files_enforces_file_count_limit tests\test_ministry_file_endpoint.py::test_extract_tar_gz_files_enforces_entry_size_limit tests\test_ministry_file_endpoint.py::test_extract_tar_gz_files_enforces_total_size_limit tests\test_ministry_file_endpoint.py::test_extract_tar_gz_files_allows_normal_archive -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files/tests>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry\mocks\protocol_ministry_platform\runner.py tests\test_protocol_refactor_runner.py`
- Result:
  - Focused mock runner regression: `3 passed`
  - Focused file lock regression: `2 passed, 1 warning`
  - Focused request/archive resource regression: `5 passed, 1 warning`
  - Backend full pytest: `111 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite full pytest: `32 passed`
  - Mock suite ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - Streamed transfer without `Content-Length` is still guarded by the middleware receive wrapper, but the explicit tested hard-reject path is the normal multipart `Content-Length` path.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 10. Round 9 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 10 - 2026-07-05 14:50

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: current working-tree diff after Round 9 fixes
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/semantic-compare/compare.md`

### Reviewer Findings

- Reviewer A:
  - P3: replay audit status could be overwritten by later normal response audit.
- Reviewer B:
  - P2: contract runner still accepted non-integer `statusCode` values such as numeric strings, floats, and booleans.
  - P2: stale `received` audit rows could permanently block retries or allow unsafe 308/309 retries without subtype-specific fallback.
  - P3: file chunk limits should use `settings` consistently rather than import-time env constants.
- Reviewer C:
  - P2: current audit replay regression test was failing after a local assertion change.
  - P2: stale subtype 308 replay could re-enter business handling without a `DetectionTool.device_hash` fallback.
  - P3: new ministry tunables needed ops documentation.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Contract runner accepts non-integer `statusCode` values | B | P2 | ACCEPT_CURRENT_FEATURE | Contract mode must require a valid ministry outer envelope, not values coerced by Python `int()`. |
| Stale `received` audit rows and 308/309 retry behavior | B/C | P2 | ACCEPT_CURRENT_FEATURE | Stale rows should be reclaimed only when a safe business duplicate fallback exists; 308/309 need device-hash fallback. |
| Current audit replay regression test fails | C | P2 | ACCEPT_CURRENT_FEATURE | Verification must be green before loop termination. |
| Replay audit status overwritten by response audit | A | P3 | ACCEPT_CURRENT_FEATURE | P3, but cheap and useful to preserve audit evidence. |
| File chunk limits bypass `Settings` | B/C | P3 | ACCEPT_CURRENT_FEATURE | P3, fixed to keep ops tuning predictable. |
| Ministry tunables missing from ops docs | C | P3 | ACCEPT_CURRENT_FEATURE | P3, fixed in `ops.md`. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/config.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_file_endpoint.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/tests/test_protocol_refactor_runner.py`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
- Summary:
  - Contract runner now accepts only JSON `int` for `statusCode`; bool, float, and string values fail contract mode.
  - Added `MINISTRY_AUDIT_RECEIVED_LEASE_SECONDS` and stale `received` audit lease handling.
  - Stale audit rows can be reclaimed for retry only when a safe business fallback exists.
  - Added 308/309 duplicate fallback based on `DetectionTool.device_hash` from `engHash`/`devHash`.
  - Preserved `replayed` audit status when later response-audit writes occur.
  - File chunk limits now read through `settings` unless tests explicitly override module constants.
  - Rewrote `ops.md` into readable Chinese and documented ministry file/audit runtime tunables.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_protocol_refactor_runner.py::test_contract_runner_rejects_missing_or_invalid_business_status -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_stale_received_audit_can_be_reclaimed tests\test_ministry_audit_replay.py::test_register_handler_reclaims_stale_received_without_business_duplicate tests\test_ministry_audit_replay.py::test_register_handler_stale_308_with_existing_device_replays_without_service tests\test_ministry_audit_replay.py::test_response_audit_preserves_replayed_status tests\test_ministry_file_endpoint.py::test_file_chunk_limits_use_settings_when_not_overridden -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files/tests>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry\mocks\protocol_ministry_platform\runner.py tests\test_protocol_refactor_runner.py`
- Result:
  - Focused mock runner regression: `7 passed`
  - Focused backend stale-audit/settings regression: `5 passed, 2 warnings`
  - Backend full pytest: `116 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite full pytest: `36 passed`
  - Mock suite ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 11. Round 10 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 11 - 2026-07-05 15:17

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: working tree changes after Round 10 fixes.
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/semantic-compare/compare.md`

### Reviewer Findings

- Reviewer A:
  - P2: contract runner accepted incomplete backend response envelopes as long as `statusCode` matched.
- Reviewer B:
  - P2: stale `received` lease/retry path was not guarded by an order-level critical section.
  - P2: fresh 308/309 requests with an existing device hash could be treated as duplicates and replayed instead of running the current request.
- Reviewer C:
  - P2: new `backend/app/middleware/ministry_file_size.py` was not visible to git diff/review tooling.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Contract runner accepts incomplete response envelope | A | P2 | ACCEPT_CURRENT_FEATURE | Contract mode must validate the ministry outer response envelope, not only business `statusCode`. |
| Stale `received` lease/retry path lacks order-level critical section | B | P2 | ACCEPT_CURRENT_FEATURE | Duplicate detection and stale lease reclaim are part of this feature's replay/idempotency behavior. |
| Fresh 308/309 requests replay when device hash already exists | B | P2 | ACCEPT_CURRENT_FEATURE | Device-hash fallback is only safe for previous/stale duplicates; the current request must proceed. |
| New middleware file invisible to diff/review tooling | C | P2 | ACCEPT_CURRENT_FEATURE | Reviewer tooling must see the new file before this loop can converge. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/middleware/ministry_file_size.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/tests/test_protocol_refactor_runner.py`
  - `.agents/skills/feature-review-loop/SKILL.md`
- Summary:
  - Added contract-mode checks for response `orderID`, `statusText`, `rspMsgCnt`, and required encryption headers.
  - Kept business `statusCode` validation independent from envelope validation so contract reports expose both classes of failure.
  - Added a per-event-loop, per-order lock around register-handler duplicate/replay checks.
  - Added `CURRENT_RECEIVED_AUDIT` sentinel semantics to let a fresh current request proceed while still distinguishing in-flight duplicates.
  - Added fresh/stale 308/309 tests for device-hash fallback.
  - Marked the new ministry file-size middleware with `git add --intent-to-add` so it appears in diff/review.
  - Updated the review-loop skill template wording so the documented stop condition is `no unresolved P0/P1/P2 issues`.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_current_received_audit_returns_current_sentinel tests\test_ministry_audit_replay.py::test_register_handler_fresh_309_with_existing_device_runs_service -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_protocol_refactor_runner.py::test_contract_runner_rejects_missing_or_invalid_business_status tests\test_protocol_refactor_runner.py::test_contract_runner_rejects_incomplete_response_envelope -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files/tests>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry\mocks\protocol_ministry_platform\runner.py tests\test_protocol_refactor_runner.py`
- Result:
  - Focused backend regression: `2 passed, 2 warnings`
  - Focused mock runner regression: `11 passed`
  - Backend full pytest: `117 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite full pytest: `40 passed`
  - Mock suite ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 12. Round 11 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 12 - 2026-07-05 15:43

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: working tree changes after Round 11 fixes.
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`

### Reviewer Findings

- Reviewer A:
  - P2: stale `received` audit rows were overwritten by dispatcher receive-audit before the route-specific duplicate fallback could run.
- Reviewer B:
  - P2: file chunks from different `orderID`s could share one temp stream when `fileID` matched.
  - P2: fresh 308 registration could fail on an existing `DetectionTool.device_hash` unique constraint.
  - P3: oversized streamed file requests without `Content-Length` surfaced as disconnects instead of deterministic 413.
- Reviewer C:
  - P2: file chunks were keyed only by `fileID`, allowing cross-order chunk contamination.
  - P2: oversized streamed `/api/ministry/file` uploads without `Content-Length` did not return deterministic 413.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Stale replay reservation overwritten before duplicate fallback | A | P2 | ACCEPT_CURRENT_FEATURE | Dispatcher receive-audit must not erase stale ownership before handler-level duplicate/business fallback can decide replay vs reclaim. |
| File chunks keyed only by `fileID` | B/C | P2 | ACCEPT_CURRENT_FEATURE | `/api/ministry/file` supports `orderID`; temp chunk state must be isolated by `orderID` and `fileID`. |
| Fresh 308 duplicate `device_hash` insert | B | P2 | ACCEPT_CURRENT_FEATURE | Round 11 lets fresh 308 proceed; service must upsert existing device hash rather than violate unique constraints. |
| Oversized streamed uploads become disconnects | B/C | P2 | ACCEPT_CURRENT_FEATURE | C marked this P2 and it is public endpoint failure handling; fixed as blocking current-feature behavior. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/middleware/ministry_file_size.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/data_transfer_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_file_endpoint.py`
- Summary:
  - `record_ministry_message_received` now preserves stale `received` ownership until the route duplicate check runs.
  - Added route-lock claim helper for stale `received` rows; handler replays stale duplicates when business/device fallback exists and only claims stale rows when no duplicate exists.
  - Added dispatcher-level stale 308 regression coverage.
  - File chunk locks and temp directories are now scoped by `(orderID, fileID)`.
  - Streaming `/api/ministry/file` request bodies over `MINISTRY_FILE_MAX_REQUEST_BYTES` now return 413 instead of surfacing as disconnects.
  - 308 device registration now upserts existing `DetectionTool` rows by `device_hash`.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_received_audit_preserves_stale_owner_until_route_duplicate_check tests\test_ministry_audit_replay.py::test_register_handler_reclaims_stale_received_without_business_duplicate tests\test_ministry_audit_replay.py::test_dispatch_stale_308_duplicate_replays_before_reclaiming_received tests\test_ministry_audit_replay.py::test_security_device_register_updates_existing_device_hash -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_file_endpoint.py::test_ministry_file_streaming_body_limit_returns_413 tests\test_ministry_file_endpoint.py::test_file_service_isolates_same_file_id_by_order_id -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files/tests>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry\mocks\protocol_ministry_platform\runner.py tests\test_protocol_refactor_runner.py`
- Result:
  - Focused audit/device regression: `4 passed, 2 warnings`
  - Focused file regression: `2 passed, 1 warning`
  - Audit replay file: `34 passed, 2 warnings`
  - File endpoint file: `22 passed, 1 warning`
  - Backend full pytest: `122 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite full pytest: `40 passed`
  - Mock suite ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 13. Round 12 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 13 - 2026-07-05 16:10

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: working tree changes after Round 12 fixes.
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`

### Reviewer Findings

- Reviewer A:
  - P2: stale 308/309 replay treated any existing device as proof that the order had been fully applied.
- Reviewer B:
  - P2: partial 308 stale retries could replay incomplete multi-device registration.
  - P2: stale `received` reclaim was process-local and not DB-atomic across workers.
  - P2: 308 device upsert still had a select-then-insert race on unique `device_hash`/`device_code`.
- Reviewer C:
  - P2: partial 308 stale retries could replay incomplete device registration when only one requested `engHash` existed.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 308/309 stale device-hash fallback is unsafe | A/B/C | P2 | ACCEPT_CURRENT_FEATURE | Existing device hash proves neither the specific order nor all payload effects were applied; stale 308/309 should reclaim and run idempotent service logic. |
| Stale `received` reclaim not DB-atomic | B | P2 | ACCEPT_CURRENT_FEATURE | The process-local lock does not protect multi-worker deployments; claim needs a conditional DB update. |
| 308 upsert select-then-insert race | B | P2 | ACCEPT_CURRENT_FEATURE | Concurrent first registration for the same hash can hit a unique constraint unless the service recovers by rereading and updating the winner. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/data_transfer_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
- Summary:
  - Removed 308/309 `DetectionTool.device_hash` existence as a replay fallback.
  - Stale 308/309 retries now reclaim the stale audit row and run the normal idempotent service/upsert path.
  - Added conditional DB update for stale `received` claim using audit id/status/request_id/updated_at; claim losers do not proceed to business logic.
  - 308 registration now catches `IntegrityError`, rolls back, rereads the winner by `device_hash`, reapplies registration fields, and flushes again.
  - Added regressions for lost stale claim, stale 308 reclaim through dispatcher, existing-device stale 308 service execution, and concurrent 308 insert recovery.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_stale_received_claim_returns_false_when_atomic_update_loses_race tests\test_ministry_audit_replay.py::test_register_handler_stale_308_with_existing_device_reclaims_and_runs_service tests\test_ministry_audit_replay.py::test_register_handler_lost_stale_claim_does_not_call_service tests\test_ministry_audit_replay.py::test_dispatch_stale_308_duplicate_reclaims_and_runs_service tests\test_ministry_audit_replay.py::test_security_device_register_recovers_from_concurrent_insert_race -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files/tests>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry\mocks\protocol_ministry_platform\runner.py tests\test_protocol_refactor_runner.py`
- Result:
  - Focused Round 13 regressions: `5 passed, 2 warnings`
  - Audit replay file: `37 passed, 2 warnings`
  - Backend full pytest: `125 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite full pytest: `40 passed`
  - Mock suite ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 14. Round 13 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 14 - 2026-07-05 16:25

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: working tree changes after Round 13 fixes.
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`

### Reviewer Findings

- Reviewer A:
  - No findings requiring code changes.
- Reviewer B:
  - P2: 308 race recovery could call full-session `rollback()` on one device and drop earlier devices in the same request.
- Reviewer C:
  - P2: same 308 multi-device race recovery issue; response could report success for devices rolled back by a later duplicate insert recovery.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 308 race recovery can drop earlier devices in same request | B/C | P2 | ACCEPT_CURRENT_FEATURE | Full-session rollback inside the per-device loop can undo earlier flushed devices while response results already include them. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/services/data_transfer_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
- Summary:
  - Wrapped each 308 device registration in a per-device nested transaction/savepoint when available.
  - Duplicate insert recovery no longer calls full-session rollback when a savepoint is available.
  - Added multi-device regression: first device flush succeeds, second device hits unique-race recovery, and prior device state is not fully rolled back.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_security_device_register_race_recovery_does_not_full_rollback_prior_devices -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_security_device_register_race_recovery_does_not_full_rollback_prior_devices tests\test_ministry_audit_replay.py::test_security_device_register_recovers_from_concurrent_insert_race -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check app\services\data_transfer_service.py tests\test_ministry_audit_replay.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files/tests>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry\mocks\protocol_ministry_platform\runner.py tests\test_protocol_refactor_runner.py`
- Result:
  - New multi-device race regression red/green: initially failed on full rollback; after fix `1 passed, 2 warnings`
  - Focused 308 race regressions: `2 passed, 2 warnings`
  - Audit replay file: `38 passed, 2 warnings`
  - Backend full pytest: `126 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite full pytest: `40 passed`
  - Mock suite ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 15. Round 14 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 15 - 2026-07-05 16:47

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: working tree changes after Round 14 fixes.
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`

### Reviewer Findings

- Reviewer A:
  - P2: stale owner can still commit after lease is reclaimed because response-audit ownership mismatch was treated as success.
- Reviewer B:
  - P2: 306 multi-file payloads collide on `file_transfer_record` unique `(file_id, file_chunk_id)`.
- Reviewer C:
  - P2: lost audit ownership can still commit stale business work; same fencing issue as Reviewer A.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Lost audit ownership still commits pending business session | A/C | P2 | ACCEPT_CURRENT_FEATURE | Response audit must be a fencing gate; if ownership moved, pending business commit must roll back. |
| 306 multi-file records collide on unique chunk key | B | P2 | ACCEPT_CURRENT_FEATURE | 306 is in feature scope; multiple file metadata rows must have distinct `file_id`/chunk keys under the existing DB constraint. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/data_transfer_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
- Summary:
  - Added `AuditOwnershipLost`; response audit now returns `False` when a pending owner has lost the `received` audit row to a newer `request_id`.
  - Existing dispatcher rollback path now fences stale pending business sessions because response audit returns `False`.
  - 306 file metadata records now use protocol file identifiers (`fileID`/`fileMD5`) when present, otherwise a deterministic SHA-256 fallback, instead of reusing `orderID` for every file.
  - 306 file names now accept both `name` and `fileName`.
  - Added regressions for lost-owner response audit and multi-file 306 unique keys.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_response_audit_fails_when_pending_owner_lost tests\test_ministry_audit_replay.py::test_platform_file_upload_uses_unique_file_keys_for_multiple_entries -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files/tests>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry\mocks\protocol_ministry_platform\runner.py tests\test_protocol_refactor_runner.py`
- Result:
  - Focused Round 15 regressions: initially failed; after fix `2 passed, 2 warnings`
  - Audit replay file: `40 passed, 2 warnings`
  - Backend full pytest: `128 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite full pytest: `40 passed`
  - Mock suite ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 16. Round 15 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 16 - 2026-07-05 17:11

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: working tree changes after Round 15 fixes.
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`

### Reviewer Findings

- Reviewer A:
  - P2: in-flight duplicate replay refreshed `updated_at`, extending the stale-owner lease indefinitely.
  - P2: 306 file record keys could still collide across orders or repeated protocol identifiers.
- Reviewer B:
  - P2: 306 file keys still collided on repeated `fileID`/`fileMD5`.
  - P2: mock contract runner did not exercise `/api/ministry/file`.
- Reviewer C:
  - No findings requiring code changes.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| In-flight duplicate retries renew stale-owner lease | A | P2 | ACCEPT_CURRENT_FEATURE | Non-terminal duplicate observations must not refresh the timestamp used for stale reclaim. |
| 306 file keys still collide on repeated protocol ids | A/B | P2 | ACCEPT_CURRENT_FEATURE | Existing DB unique key is global; persisted `file_id` must be unique per order entry, not just raw protocol id/md5. |
| Mock runner omits `/api/ministry/file` | B | P2 | ACCEPT_CURRENT_FEATURE | Manifest advertises the file endpoint and feature changed it; contract runner must cover it. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/data_transfer_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/tests/test_protocol_refactor_runner.py`
- Summary:
  - `mark_ministry_message_replayed(..., terminal=False)` now increments replay count without refreshing `updated_at`.
  - 306 stored file ids now include `orderID` and entry index plus protocol file identity, truncated to fit the model limit.
  - Added regressions for repeated 306 file identifiers and in-flight duplicate lease preservation.
  - Mock runner now supports `file_103` send case using multipart form data against `/api/ministry/file` with required `X-Enc-*` headers.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_in_flight_duplicate_mark_does_not_refresh_received_lease tests\test_ministry_audit_replay.py::test_platform_file_upload_uses_unique_file_keys_for_multiple_entries tests\test_ministry_audit_replay.py::test_platform_file_upload_disambiguates_repeated_protocol_file_ids -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_protocol_refactor_runner.py::test_contract_runner_sends_file_case_to_ministry_file_endpoint -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed mock files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files/tests>`
- Result:
  - Focused backend Round 16 regressions: initially failed; after fix `3 passed, 2 warnings`
  - Focused mock file-endpoint regression: initially failed; after fix `1 passed`
  - Audit replay file: `42 passed, 2 warnings`
  - Mock suite full pytest: `41 passed`
  - Mock suite ruff: `All checks passed!`
  - Backend full pytest: `130 passed, 2 warnings`
  - Backend ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 17. Round 16 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 17 - 2026-07-05 17:43

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: working tree changes after Round 16 fixes.
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`

### Reviewer Findings

- Reviewer A:
  - P2: 306 file record IDs can exceed the 64-character DB limit for long `orderID` values.
- Reviewer B:
  - P2: mock file case was not part of the default contract suite or manifest, so `/api/ministry/file` coverage was hidden/manual.
- Reviewer C:
  - P2: response audit fencing missed ownership loss after a retry had already moved the row to `responded`.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 306 generated `file_id` can exceed DB limit | A | P2 | ACCEPT_CURRENT_FEATURE | Round 16 key format truncated only the suffix; a long `orderID` could still exceed `FileTransferRecord.file_id` max length. |
| Mock file case missing from default contract suite | B | P2 | ACCEPT_CURRENT_FEATURE | `/api/ministry/file` is in this feature boundary and must be exercised by the standard refactor check, not only by a hidden explicit case. |
| Response audit owner can be overwritten after retry responded | C | P2 | ACCEPT_CURRENT_FEATURE | The response audit fence must reject stale owners whenever the existing row belongs to another request, including terminal rows. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/data_transfer_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/tools/run_protocol_refactor_check.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/fixtures/protocol_ministry_platform/manifest.json`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/tests/test_protocol_ministry_platform_manifest.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/tests/test_protocol_refactor_runner.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/README.md`
- Summary:
  - Response audit now treats any response write with a different existing owner `request_id` as `AuditOwnershipLost`, including rows already in `responded` or `replayed`.
  - 306 file metadata IDs now use a bounded stable key made from `orderID` hash, entry index, and protocol file identity hash; final IDs stay within 64 characters.
  - The mock refactor-check default send suite now runs `policy_302,file_103`, and the manifest documents `file_103`.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_response_audit_fails_when_pending_owner_lost_after_retry_responded tests\test_ministry_audit_replay.py::test_platform_file_upload_file_ids_stay_within_db_limit_for_long_order_ids -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_protocol_ministry_platform_manifest.py::test_protocol_platform_manifest_lists_feature_interface_coverage tests\test_protocol_refactor_runner.py::test_runner_cli_default_contract_suite_includes_file_endpoint -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_response_audit_fails_when_pending_owner_lost_after_retry_responded tests\test_ministry_audit_replay.py::test_platform_file_upload_uses_unique_file_keys_for_multiple_entries tests\test_ministry_audit_replay.py::test_platform_file_upload_disambiguates_repeated_protocol_file_ids tests\test_ministry_audit_replay.py::test_platform_file_upload_file_ids_stay_within_db_limit_for_long_order_ids -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_protocol_ministry_platform_manifest.py::test_protocol_platform_manifest_lists_feature_interface_coverage tests\test_protocol_refactor_runner.py::test_runner_cli_default_contract_suite_includes_file_endpoint tests\test_protocol_refactor_runner.py::test_contract_runner_sends_file_case_to_ministry_file_endpoint -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check app\integrations\ministry_conn\services\audit.py app\services\data_transfer_service.py tests\test_ministry_audit_replay.py`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry\mocks\protocol_ministry_platform\runner.py tools\run_protocol_refactor_check.py tests\test_protocol_ministry_platform_manifest.py tests\test_protocol_refactor_runner.py`
- Result:
  - Focused backend Round 17 regressions: initially failed; after fix `4 passed, 2 warnings`
  - Focused mock Round 17 regressions: initially failed; after fix `3 passed`
  - Backend full pytest: initially `1 failed, 131 passed`; after updating the replayed-owner assertion `132 passed, 2 warnings`
  - Mock suite full pytest: `42 passed`
  - Backend ruff: `All checks passed!`
  - Mock ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 18. Round 17 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 18 - 2026-07-05 18:08

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: working tree changes after Round 17 fixes.
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`

### Reviewer Findings

- Reviewer A:
  - P2: duplicate replay ACKs were converted to system errors after Round 17 response-audit fencing.
- Reviewer B:
  - P2: mock `file_103` contract coverage did not require `X-Enc-Auth-Tag-File`.
- Reviewer C:
  - P2: same replay ACK / response-audit fencing regression as Reviewer A.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Replay ACKs fail after response-audit fencing | A/C | P2 | ACCEPT_CURRENT_FEATURE | RegisterHandler already records replay audit for duplicate ACKs; dispatcher must not treat the subsequent owner-preserving response-audit skip as a fatal write failure. |
| Mock file contract misses file auth-tag header | B | P2 | ACCEPT_CURRENT_FEATURE | `/api/ministry/file` response contract includes `X-Enc-Auth-Tag-File`; default file case must fail when that header is missing. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/base.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
  - `features/gate-ministry-entry-contract/cheng-mock-suite/tests/test_protocol_refactor_runner.py`
- Summary:
  - Added `ReplayAckResponse`, a dict-compatible marker for duplicate ACKs whose replay audit has already been recorded by the handler.
  - Dispatcher now builds and returns encrypted replay ACK responses without attempting a second response-audit overwrite; pending business commits still use the strict owner fence.
  - Mock contract validation now requires `X-Enc-Auth-Tag-File` for `file_103` and `/api/ministry/file` responses.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py::test_dispatch_duplicate_replay_ack_preserves_success_after_replay_audit -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_protocol_refactor_runner.py::test_contract_runner_rejects_file_case_missing_file_auth_tag -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_protocol_refactor_runner.py::test_contract_runner_rejects_file_case_missing_file_auth_tag tests\test_protocol_refactor_runner.py::test_runner_cli_default_contract_suite_includes_file_endpoint tests\test_protocol_refactor_runner.py::test_contract_runner_sends_file_case_to_ministry_file_endpoint -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check app\integrations\ministry_conn\handlers\base.py app\integrations\ministry_conn\handlers\register_handler.py app\integrations\ministry_conn\services\dispatcher.py tests\test_ministry_audit_replay.py`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check mock_ministry\mocks\protocol_ministry_platform\runner.py tests\test_protocol_refactor_runner.py`
- Result:
  - Focused backend replay ACK regression: initially failed; after fix `1 passed, 2 warnings`
  - Focused mock file auth-tag regression: initially failed; after fix included in `3 passed`
  - Backend full pytest: `133 passed, 2 warnings`
  - Mock suite full pytest: `43 passed`
  - Backend ruff: `All checks passed!`
  - Mock ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 19. Round 18 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 19 - 2026-07-05 18:36

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: working tree changes after Round 18 fixes.
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`

### Reviewer Findings

- Reviewer A:
  - No findings requiring code changes.
- Reviewer B:
  - P2: duplicate ACKs outside `RegisterHandler` still tripped response-audit owner fencing.
- Reviewer C:
  - P2: oversized `/api/ministry/file` requests bypassed the encrypted file response contract in pre-route middleware.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Duplicate ACKs outside `RegisterHandler` still trip owner fencing | B | P2 | ACCEPT_CURRENT_FEATURE | Task/Ticket/Pwd/VulSync duplicate paths returned plain dict ACKs; dispatcher therefore attempted a new response-audit write and could convert replay success to system error. |
| Oversized file requests bypass encrypted file response contract | C | P2 | ACCEPT_CURRENT_FEATURE | `/api/ministry/file` size-limit failures are public file endpoint error paths and must still return ministry envelope headers, including `X-Enc-Auth-Tag-File`. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/base.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/pwd_dict_sync_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/vul_sync_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/middleware/ministry_file_size.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_file_endpoint.py`
- Summary:
  - Added shared `replay_ack_response()` helper to mark replay audit, commit/close the duplicate-check session, and return `ReplayAckResponse`.
  - Task/Ticket/Pwd/VulSync duplicate paths now use the replay-aware ACK path, matching `RegisterHandler` and preserving strict fencing for pending commits.
  - `/api/ministry/file` body-limit middleware now returns a 413 ministry error envelope with encrypted response headers and `X-Enc-Auth-Tag-File`.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_file_endpoint.py::test_ministry_file_request_body_limit_rejects_before_route tests\test_ministry_file_endpoint.py::test_ministry_file_streaming_body_limit_returns_413 -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_dispatcher_routing.py::test_duplicate_ack_handlers_skip_response_audit_owner_fence -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check app\integrations\ministry_conn\handlers\base.py app\integrations\ministry_conn\handlers\task_handler.py app\integrations\ministry_conn\handlers\ticket_handler.py app\integrations\ministry_conn\handlers\pwd_dict_sync_handler.py app\integrations\ministry_conn\handlers\vul_sync_handler.py app\middleware\ministry_file_size.py tests\test_ministry_file_endpoint.py tests\test_ministry_dispatcher_routing.py`
- Result:
  - Focused file middleware regressions: initially failed; after fix `2 passed, 1 warning`
  - Focused duplicate ACK regressions: initially failed; after fix `4 passed, 2 warnings`
  - Backend full pytest: `137 passed, 2 warnings`
  - Mock suite full pytest: `43 passed`
  - Backend ruff: initially import sorting only; after `ruff --fix`, `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Continue to round 20. Round 19 accepted and fixed current-feature P2 findings, so the loop cannot stop until a fresh review round finds no unresolved P0/P1/P2 issues.

## Round 20 - 2026-07-05 18:50

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed:
  - `features/gate-ministry-entry-contract/vul`
  - `features/gate-ministry-entry-contract/cheng-mock-suite`
- Diff range: working tree changes after Round 19 fixes.
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`

### Reviewer Findings

- Reviewer A:
  - No findings requiring code changes.
- Reviewer B:
  - No findings requiring code changes.
- Reviewer C:
  - No findings requiring code changes.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| No P0/P1/P2 findings | A/B/C | N/A | STOP | Fresh Round 20 review found no unresolved P0/P1/P2 issues. |

### Code Changes

- Changed files:
  - None in Round 20.
- Summary:
  - Round 20 was read-only verification of the Round 19 state.

### Verification

- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `vul/backend`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <all changed backend app/tests files>`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed mock-suite files>`
- Result:
  - Backend full pytest: `137 passed, 2 warnings`
  - Mock suite full pytest: `43 passed`
  - Backend ruff: `All checks passed!`
  - Mock ruff: `All checks passed!`

### Deferred / Rejected

- Deferred:
  - None.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no unresolved P0/P1/P2 issues.
