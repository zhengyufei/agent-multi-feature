# Verification Evidence

Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
Date: 2026-07-06

## Scope Verified

- Interfaces `5/6`: product vulnerability workorder request/callback route through `/api/ministry/receive`, persist request fields, preserve protocol payloads, correlate callbacks back to the original local workorder by the deterministic order suffix, and replay duplicate request/callback messages without duplicate inserts.
- Interfaces `7/8`: warning task request/callback route through `/api/ministry/receive`; request target/range and callback result fields are persisted or updated on the existing local task, including the dispatcher/audit path where interface 8 reuses the interface 7 `orderID`.
- Interface `15`: canonical `polyReqParams` and legacy `policyReqParams` are accepted; response returns locally bounded agreed parameters.
- Interface `24`: `registerReqParams.engHash/devHash` commands update known security devices and return explicit business results for missing or unknown hashes without expanding into full device management.
- Interfaces `29/30/31/32`: platform event, status, log, and file metadata are persisted through existing platform/ledger/file records with required-field validation.
- `307` test-data interaction is intentionally outside this feature; existing inherited mock-suite cases remain present but were not expanded as part of this feature.

## Interface Notes

- Interface `31` hash policy: inbound `hash` and `chainHash` are required as protocol assertions, but they are not trusted as the local ledger chain source. `LedgerLogService` recomputes local `hash` and `chain_hash` from normalized content and the previous local chain; tests assert inbound hash fields are not passed into the ledger service as authoritative values.
- Interface `29` event correlation: `eventInfoReqParams.eventType` is required, must map to the local `EventType` enum, and is stored as `PlatformEvent.event_id`; the textual `eventID` remains in `event_args` for protocol traceability.
- Interface `32` file correlation: inbound `fileID`/`fileId` values are preserved as `FileTransferRecord.file_id`; if only `fileMD5`/`fileMd5`/`md5` is supplied, that exact protocol value is used as the file-channel id. All accepted ids must also pass the `/api/ministry/file` file-id validator, be no longer than the DB field limit, be unique within the same interface32 payload, and avoid `_` because the file-channel chunk filename uses `_` as a delimiter.
- Interface `32/33` file-channel state: `/api/ministry/file` upserts `FileTransferRecord` chunk state for pending/completed/failed file transfers so metadata ACK and chunk ACK do not diverge.
- Interface `32/33` file-channel idempotency: chunk ACK success requires durable `FileTransferRecord` state. A completed transfer retry returns completed state and does not downgrade the record back to pending; terminal completion/failure updates every row for the same `(order_id, file_id)` so out-of-order chunks cannot leave a newer pending row. Completed retry lookup tolerates multiple terminal chunk rows.
- Interface `32/33` SQL correlation: `backend/sql/vul.sql` scopes `uk_file_chunk` by `(order_id, file_id, file_chunk_id)` so two orders may reuse the same protocol file id without colliding.
- Interface `6` callback retry/audit: correlated product workorder callbacks (`orderType=1`, `orderSubType=21/22`, `vulTktRspParams`) may update response audit state without stealing the original request owner, matching the existing interface8 task callback behavior.
- Retry/idempotency: completed data-route audits with a prior non-success `statusCode` replay a signed non-success ACK, not a generic success ACK; successful data-route audits also retain `innerAck` for exact business-result replay, including interface24 `cmdRslt/cmdMsg` failures; replayed non-success response audit updates preserve the original request owner.
- Runtime validation: interface `5` requires `vulTktReqParams`, `vulRange`, and `procTime`; `vulTktReqParams` must be an object with its required product-ticket fields and strict integer values, rejecting JSON booleans. Interface `6` requires `vulTktRspParams` to be an object containing `tktResult`, `dstVulStat`, and `sucVulNum` with strict integer/list values, rejecting JSON booleans. Interface `8` requires the callback result/stat/failure/log fields used by the contract with strict non-null integer/list values, rejecting JSON booleans. Interface `7` requires `tskReqParams`, `vulInfoRange`, and `procTime`; interface `15` requires strict integer policy thresholds and rejects numeric strings/floats/booleans before persistence; interface `24` requires explicit integer `reqAct` and rejects malformed hash/action values before device updates; interfaces `29/30/31/32` require protocol correlation identifiers, log identity fields, and file names to be non-empty strings before persistence.
- Replay validation boundary: malformed duplicate retries for completed interface `5/6/7/8` business rows replay the prior terminal ACK on the dispatcher/audit path instead of replacing the terminal result with a new validation error.
- Failed file-channel state: after a file transfer is terminal failed, a partial chunk retry returns the stored failed file response instead of ACKing pending success without durable state; an unambiguous single-chunk full retry can still transition through the normal terminal state write. Multi-chunk restart with the same `(order_id, file_id)` is not inferred without an explicit reset signal, so stale chunks cannot be mixed into a successful transfer.

## Commands Run

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `280 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_policy_negotiation_rejects_invalid_thresholds backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_non_string_protocol_assertions backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_replays_existing_product_request_before_validation backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_replays_existing_warning_callback_before_validation backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_failed_terminal_state_for_partial_retry -q
```

Result: `13 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_rejects_product_request_invalid_numeric_fields backend/tests/test_zheng_protocol_business_minimum.py::test_security_device_command_rejects_invalid_requested_action backend/tests/test_zheng_protocol_business_minimum.py::test_platform_event_rejects_non_string_identity_fields backend/tests/test_zheng_protocol_business_minimum.py::test_platform_status_rejects_non_string_device_hash backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_non_string_protocol_assertions backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_rejects_non_string_file_identity -q
```

Result: `23 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_rejects_product_callback_missing_result_fields backend/tests/test_zheng_protocol_business_minimum.py::test_policy_negotiation_rejects_invalid_thresholds -q
```

Result: `9 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_warning_callback_invalid_result_values backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_completed_chunk_when_multiple_completed_rows_exist backend/tests/test_ministry_file_endpoint.py::test_parse_chunk_filename_rejects_file_id_longer_than_db_limit -q
```

Result: `10 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_warning_callback_invalid_result_values backend/tests/test_ministry_file_endpoint.py::test_file_service_marks_all_file_chunk_records_completed -q
```

Result: `6 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_rejects_product_callback_missing_result_fields backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_warning_callback_missing_result_fields backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_when_chunk_state_persistence_fails backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_completed_chunk_without_downgrading_state backend/tests/test_ministry_audit_replay.py::test_register_handler_replays_prior_business_failure_ack_without_calling_service -q
```

Result: `14 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_response_audit_allows_correlated_product_callback_without_stealing_owner backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_rejects_product_workorder_malformed_param_objects backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_rejects_invalid_file_identifiers backend/tests/test_ministry_file_endpoint.py::test_file_service_records_pending_chunk_state backend/tests/test_ministry_file_endpoint.py::test_parse_chunk_filename_rejects_ambiguous_underscore_file_id -q
```

Result: `18 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q
```

Result: `200 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/formatters/to_detection_task.py backend/app/integrations/ministry_conn/handlers/base.py backend/app/integrations/ministry_conn/handlers/register_handler.py backend/app/integrations/ministry_conn/handlers/registry.py backend/app/integrations/ministry_conn/handlers/task_handler.py backend/app/integrations/ministry_conn/handlers/ticket_handler.py backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/services/dispatcher.py backend/app/integrations/ministry_conn/services/file_services.py backend/app/integrations/ministry_conn/services/task_service.py backend/app/services/data_transfer_service.py backend/app/services/work_order_service.py backend/tests/ministry_contract_templates.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_contract_templates.py backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_response_payloads.py backend/tests/test_zheng_protocol_business_minimum.py
```

Result: `All checks passed!`

## Review Loop Round 26 Fix Evidence - 2026-07-06

Round 26 accepted three current-feature P2 findings and one duplicated P3:

- mock receive inspection accepted coerced or mismatched route fields after backend route strictness had been added;
- file publish conflict could turn a stale `.part` file into durable received evidence when no durable row existed before the current upload;
- interface31 could ACK logs while fabricating `timeStamp`, `logID`, or `devHash`;
- mock runner default cases still used the old hard-coded `file_103` path instead of the manifest's feature representative case.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_missing_or_invalid_identity_and_time backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_stale_part_publish_conflict_without_existing_durable_row -q
```

RED result before production changes: `5 failed, 2 warnings`; pytest stopped at the first five interface31 fallback failures.

GREEN result after fixes: `9 passed, 2 warnings`.

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_stale_part_publish_conflict_without_existing_durable_row -q
```

RED result before production changes: `1 failed, 1 warning`; stale `.part` returned success/pending.

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_protocol_ministry_platform.py::test_receive_inspector_rejects_coerced_or_mismatched_inner_route tests/test_protocol_refactor_runner.py::test_runner_default_send_cases_match_manifest tests/test_protocol_refactor_runner.py::test_runner_cli_default_suite_uses_manifest_representative_cases -q
```

RED result before production changes: `7 failed`.

GREEN result after fixes: `7 passed`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_ministry_audit_replay.py -q
```

Result: `300 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `354 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/services/data_transfer_service.py backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py backend/app/integrations/ministry_conn/services/dispatcher.py backend/tests/test_ministry_dispatcher_routing.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_protocol_ministry_platform.py tests/test_protocol_refactor_runner.py tests/test_protocol_ministry_platform_manifest.py -q
```

Result: `33 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `51 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures mock_ministry
```

Result: `All checks passed!`

Additional diagnostic: `ruff check tests fixtures mock_ministry tools` reports pre-existing E402 import-position findings in unmodified `tools/run_mock_server.py`, `tools/send_case.py`, and `tools/verify_protocol_ministry_platform.py`.

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

## Review Loop Round 23 Fix Evidence - 2026-07-06

Round 23 accepted six current-feature P2 findings:

- interface24 missing `engHash`/`devHash` returned success instead of a parameter error;
- interface8 callback evidence stored `Task.response_payload` as a JSON string instead of a JSON object;
- interface31 chain hash append had no transaction serialization;
- interface31 inbound `hash`/`chainHash` assertions were discarded;
- interface31 invalid log enum fields could be ACKed as successful evidence;
- multi-worker file chunk publication could leave a complete file pending until a later retry.

Round 23 also deferred one P3: optional live acceptance tests remain explicit skips without env-backed execution.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_security_device_command_rejects_missing_hash backend/tests/test_zheng_protocol_business_minimum.py::test_create_ministry_task_updates_existing_warning_task_callback_payload backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_applies_warning_callback_after_unique_race backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_records_protocol_log_fields backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_invalid_log_enum_fields backend/tests/test_zheng_protocol_business_minimum.py::test_ledger_log_record_requests_transaction_chain_lock -q
```

RED result before production changes: failed as expected on missing `statusCode`, string `response_payload`, missing inbound protocol hash fields, invalid enum persistence, and missing chain lock.

GREEN result after fixes: `12 passed, 2 warnings`.

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_rechecks_chunks_after_publish_to_complete_cross_worker_race -q
```

RED result before production change: `1 failed, 1 warning` with `unpackStatus=pending`.

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_rechecks_chunks_after_publish_to_complete_cross_worker_race backend/tests/test_ministry_file_endpoint.py::test_file_service_resumes_complete_pending_transfer_without_reading_retry_body -q
```

GREEN result after fix: `2 passed, 1 warning`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_response_payloads.py -q
```

Result: `276 passed, 2 warnings`.

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `326 passed, 2 warnings`.

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/services/data_transfer_service.py backend/app/integrations/ministry_conn/services/task_service.py backend/app/services/ledger_log.py backend/app/models/ledger_log.py backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 ruff check tests\test_cases.py tests\test_fixtures.py
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

Expected skips:
- live backend integration receive/file tests require `CHENG_ACCEPT_RUN_INTEGRATION=1`
- PostgreSQL whitebox tests require `CHENG_ACCEPT_RUN_PG=1`

```powershell
conda run --no-capture-output -n vul-backend-py311 ruff check tests\blackbox\ministry\test_receive_contract.py tests\common\ministry\cases.py
```

Result: `All checks passed!`

## Hygiene Checks

Changed-file scan:

```powershell
Select-String -Path <changed python files> -Pattern "TODO|FIXME|TBD|XXX|NotImplemented" -CaseSensitive:$false
```

Result: no TODO/FIXME/TBD/XXX matches in changed files; the only `NotImplemented` match is the existing abstract `BaseHandler.handle` contract. `git ls-files --others --exclude-standard` returned no untracked files in all three service worktrees.

Note: a broad `ruff check backend/app backend/tests` also reports many pre-existing non-feature lint failures outside the changed-file set. The feature gate uses scoped lint for changed Python files plus full backend pytest.

## Review Loop Round 13 Fix Evidence - 2026-07-06

Round 13 accepted three current-feature P2 findings:

- malformed first interface8 warning callback could replay the earlier interface7 request ACK;
- interface29 accepted coercible `eventType` values such as `"1001"` and `1001.0`;
- failed file terminal state could be bypassed when stale chunk files remained on disk.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_first_malformed_warning_callback_without_replay backend/tests/test_zheng_protocol_business_minimum.py::test_platform_event_rejects_invalid_event_type backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_failed_terminal_state_before_stale_chunk_merge -q
```

RED result before production changes: `4 failed, 1 passed, 2 warnings`.

GREEN result after fixes: `5 passed, 2 warnings`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q
```

Result: `204 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `284 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/handlers/task_handler.py backend/app/integrations/ministry_conn/services/task_service.py backend/app/integrations/ministry_conn/services/file_services.py backend/app/services/data_transfer_service.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

### Hygiene

- `git diff --check` in `vul`, `cheng-mock-suite`, and `cheng-acceptance-tests`: no whitespace errors; Git only reported line-ending conversion warnings.
- Changed-code scan for `TODO|FIXME|TBD|XXX`: no code matches.

## Formal Feature Verify - 2026-07-06

Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`

Scope verified: interfaces `5/6/7/8/15/24/29/30/31/32` only. `dataSubType=307` and full device management remain out of scope.

### Real Test Commands

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result in `vul`: `356 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/formatters/to_detection_task.py backend/app/integrations/ministry_conn/handlers/base.py backend/app/integrations/ministry_conn/handlers/register_handler.py backend/app/integrations/ministry_conn/handlers/registry.py backend/app/integrations/ministry_conn/handlers/task_handler.py backend/app/integrations/ministry_conn/handlers/ticket_handler.py backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/services/dispatcher.py backend/app/integrations/ministry_conn/services/file_services.py backend/app/integrations/ministry_conn/services/task_service.py backend/app/models/ledger_log.py backend/app/services/data_transfer_service.py backend/app/services/ledger_log.py backend/app/services/work_order_service.py backend/tests/ministry_contract_templates.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_contract_templates.py backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_response_payloads.py backend/tests/test_zheng_protocol_business_minimum.py
```

Result in `vul`: `All checks passed!`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result in `cheng-mock-suite`: `51 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures mock_ministry
```

Result in `cheng-mock-suite`: `All checks passed!`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result in `cheng-acceptance-tests`: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result in `cheng-acceptance-tests`: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result in `cheng-acceptance-tests`: `All checks passed!`

### Additional Hygiene

- `git diff --check` in `vul`, `cheng-mock-suite`, and `cheng-acceptance-tests`: no whitespace errors; Git only reported line-ending conversion warnings.
- Changed-code scan for `TODO|FIXME|TBD|XXX` in all three service worktrees: no matches.
- `tasks.md`: no unchecked task steps remain.
- Diagnostic note: a broad backend ruff scan that included unmodified legacy `backend/app/integrations/ministry_conn/*` files exposed pre-existing import/order/style findings outside the current diff. Changed-file ruff is clean.

### Verify Reviewer Verdicts

- Reviewer A, correctness/requirements: PASS. No P0/P1/P2 current-feature blockers. Non-blocking notes were representative-only mock coverage for `12/22` and live/outbound-style evidence remaining opt-in; backend routing already covers `12/22`, and live acceptance remains intentionally skipped by default.
- Reviewer B, security/failure handling: initially FAIL for one P2 file-channel publish-conflict race. The race was fixed by tracking whether a durable pending winner already contained the chunk before current write, replaying only that case, and preserving failed behavior for stale `.part` without durable state. New regression: `test_file_service_replays_pending_row_created_by_publish_conflict_winner`. Recheck verdict: PASS.
- Reviewer C, regression/compatibility: PASS. No P0/P1/P2 current-feature blockers. Noted existing DBs must apply the documented `uk_file_chunk` DDL from `ops.md` before live integration.

### Final Verdict

PASS

## Review Loop Round 27 Stop Evidence - 2026-07-06

Round 27 produced no unresolved P0/P1/P2 findings. Reviewer A found two P3 current-feature evidence issues, both fixed in the same round:

- invalid-subtype evidence now uses routable `2-399-2026070500000000001` order IDs instead of malformed or route-mismatched evidence;
- mock success fixtures `policy_302`, `platform_event_303`, and `device_cmd_309` now align with the planned deterministic 20260705 matrix.

### Verification

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_cases.py tests/test_fixtures.py tests/test_protocol_ministry_platform_manifest.py tests/test_protocol_refactor_runner.py -q
```

Result: `28 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result in `cheng-mock-suite`: `51 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures mock_ministry
```

Result in `cheng-mock-suite`: `All checks passed!`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/blackbox/ministry/test_receive_contract.py -q
```

Result in `cheng-acceptance-tests`: `13 passed, 1 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result in `cheng-acceptance-tests`: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result in `cheng-acceptance-tests`: `All checks passed!`

### Review Loop Verdict

Stop condition met: no unresolved P0/P1/P2 issues remain after Round 27.

## Review Loop Round 24 Fix Evidence - 2026-07-06

Round 24 accepted three current-feature P2 findings:

- conflicting `orderType`/`dataType` and `orderSubType`/`dataSubType` route aliases could be dispatched instead of rejected;
- interface31 multi-log messages could partially persist earlier items before a later invalid item failed;
- ledger chain advisory lock failure could fall open and continue writing forkable chain evidence.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py::test_conflicting_order_and_data_route_fields_are_rejected backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_validates_all_items_before_recording backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_records_all_items_after_validation backend/tests/test_zheng_protocol_business_minimum.py::test_ledger_log_record_fails_closed_when_chain_lock_unavailable -q
```

RED result before production changes: `3 failed, 1 passed, 2 warnings`.

GREEN result after fixes: `4 passed, 2 warnings`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_response_payloads.py -q
```

Result: `258 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `330 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/dispatcher.py backend/app/services/data_transfer_service.py backend/app/services/ledger_log.py backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_zheng_protocol_business_minimum.py
```

Result after import-order cleanup: `All checks passed!`

## Review Loop Round 25 Fix Evidence - 2026-07-06

Round 25 accepted three current-feature P2 findings and one current-feature P3:

- inner payload route could disagree with the outer `orderID` route;
- route fields were coerced with `int()`, accepting bools, floats, and numeric strings;
- interface31 protocol `hash`/`chainHash` assertions only required non-empty strings;
- mock default send cases did not include a representative new feature interface case.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py::test_malformed_route_fields_are_rejected_without_coercion backend/tests/test_ministry_dispatcher_routing.py::test_payload_route_must_match_outer_order_id_route backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_non_hash_protocol_assertions -q
```

RED result before production changes: `5 failed, 2 warnings`; pytest stopped after the first five route-coercion failures.

GREEN result after fixes: `15 passed, 2 warnings`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_contract_templates.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_response_payloads.py -q
```

Result: `289 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `345 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/dispatcher.py backend/app/services/data_transfer_service.py backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/ministry_contract_templates.py backend/tests/test_ministry_audit_replay.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

## Review Loop Round 22 Fix Evidence - 2026-07-06

Round 22 accepted two current-feature P2 findings:

- complete-on-disk final chunk retry could be acknowledged forever as `pending` instead of resuming merge/completion;
- prior terminal validation-error ACKs for interfaces 5/6/7/8 were not replayed when the retry payload was corrected and valid.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_resumes_complete_pending_transfer_without_reading_retry_body backend/tests/test_ministry_audit_replay.py::test_dispatch_valid_warning_retry_replays_prior_validation_error_without_business_work backend/tests/test_ministry_audit_replay.py::test_dispatch_valid_product_retry_replays_prior_validation_error_without_business_work -q
```

RED result before production changes: `3 failed, 2 warnings`.

GREEN result after fixes: `3 passed, 2 warnings`.

### Query-Order Regression

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py::test_duplicate_ack_handlers_skip_response_audit_owner_fence backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_reclaims_stale_received_audit_before_business_work backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_reclaims_stale_received_audit_before_business_work backend/tests/test_ministry_file_endpoint.py::test_file_service_resumes_complete_pending_transfer_without_reading_retry_body backend/tests/test_ministry_audit_replay.py::test_dispatch_valid_warning_retry_replays_prior_validation_error_without_business_work backend/tests/test_ministry_audit_replay.py::test_dispatch_valid_product_retry_replays_prior_validation_error_without_business_work -q
```

Result: `10 passed, 2 warnings`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py -q
```

Result: `109 passed, 2 warnings`.

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `317 passed, 2 warnings`.

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/file_services.py backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/handlers/ticket_handler.py backend/app/integrations/ministry_conn/handlers/task_handler.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py
```

Result: `All checks passed!`

## Review Loop Round 18 Fix Evidence - 2026-07-06

Round 18 accepted three current-feature P2 findings:

- interface32 metadata and `/api/ministry/file` chunk-state races could either lose an acknowledged chunk or fail metadata merge;
- stale `received` audit reservations could block retries for interfaces 5/6/7/8;
- subtype 306 duplicate detection could replay a chunk-only row and skip the metadata merge.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_reclaims_stale_received_audit_before_business_work backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_reclaims_stale_received_audit_before_business_work backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_recovers_when_chunk_state_wins_metadata_race backend/tests/test_ministry_file_endpoint.py::test_file_service_merges_metadata_race_before_acknowledging_chunk backend/tests/test_ministry_audit_replay.py::test_register_handler_reclaims_stale_306_with_chunk_only_row -q
```

RED result before production fixes: stale audit, metadata race, file chunk race, and 306 chunk-only replay tests failed.

GREEN result after fixes: `6 passed, 2 warnings`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m py_compile backend/app/integrations/ministry_conn/services/file_services.py
```

Result: passed.

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q
```

Result: `228 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `308 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/file_services.py backend/app/services/data_transfer_service.py backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/handlers/ticket_handler.py backend/app/integrations/ministry_conn/handlers/task_handler.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

### Hygiene

- `git diff --check` in `vul`, `cheng-mock-suite`, and `cheng-acceptance-tests`: no whitespace errors; Git only reported line-ending conversion warnings.
- `git ls-files --others --exclude-standard` in all three service worktrees: no untracked files.
- Changed-code scan for `TODO|FIXME|TBD|XXX`: no code matches.

## Review Loop Round 21 Fix Evidence - 2026-07-06

Round 21 accepted two current-feature P2 findings:

- duplicate chunk retry could overwrite a durable `.part` in the DB-pending/no-file window;
- stale received audit leases were not reclaimed before 5/6/7/8 validation-error ACKs.

### Focused

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_pending_row_without_file_does_not_overwrite_publish_race backend/tests/test_ministry_file_endpoint.py::test_file_service_insert_race_replays_winning_pending_chunk_without_overwrite backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_warning_callback_reclaims_stale_received_audit backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_product_callback_reclaims_stale_received_audit -q
```

Result: `4 passed, 2 warnings`

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py -q
```

Result: `106 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `314 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/file_services.py backend/app/integrations/ministry_conn/handlers/ticket_handler.py backend/app/integrations/ministry_conn/handlers/task_handler.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

### Hygiene

- `git diff --check` in `vul`, `cheng-mock-suite`, and `cheng-acceptance-tests`: no whitespace errors; Git only reported line-ending conversion warnings.
- `git ls-files --others --exclude-standard` in all three service worktrees: no untracked files.
- Mojibake scan for `file_services.py`: no matches.
- Changed-code scan for `TODO|FIXME|TBD|XXX`: no code matches.

## Review Loop Round 20 Fix Evidence - 2026-07-06

Round 20 accepted two current-feature P2 findings:

- duplicate chunk insert-race could still overwrite an existing durable `.part`;
- `file_services.py` still contained mojibake in changed source/log strings.

### Focused

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_insert_race_replays_winning_pending_chunk_without_overwrite backend/tests/test_ministry_file_endpoint.py::test_file_service_merges_metadata_race_before_acknowledging_chunk backend/tests/test_ministry_file_endpoint.py::test_record_file_transfer_state_preserves_terminal_row_after_insert_race -q
```

Result: `3 passed, 1 warning`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m py_compile backend/app/integrations/ministry_conn/services/file_services.py
```

Result: passed.

```powershell
rg -n "鍐|鏂|鎺|瑙|澶|鈫|�|锛|銆|娓|绛|閮|鍒|鏀|瀛|浼|杈|寮|涓|褰|鍚|璇|瀹|闄|鍔|姣|蹇|暐|榻|帇|瘑" backend/app/integrations/ministry_conn/services/file_services.py
```

Result: no matches.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py -q
```

Result: `45 passed, 1 warning`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `311 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_ministry_file_endpoint.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

### Hygiene

- `git diff --check` in `vul`, `cheng-mock-suite`, and `cheng-acceptance-tests`: no whitespace errors; Git only reported line-ending conversion warnings.
- `git ls-files --others --exclude-standard` in all three service worktrees: no untracked files.
- Changed-code scan for `TODO|FIXME|TBD|XXX`: no code matches.

## Review Loop Round 19 Fix Evidence - 2026-07-06

Round 19 accepted two current-feature P2 findings:

- file-service response text still had protocol-facing mojibake after Round 18;
- `_record_file_transfer_state` insert-conflict recovery could overwrite a completed/failed terminal row with pending state.

### Focused

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_signature_failure_response_is_not_mojibake backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_completed_chunk_without_downgrading_state backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_completed_chunk_when_multiple_completed_rows_exist backend/tests/test_ministry_file_endpoint.py::test_record_file_transfer_state_preserves_terminal_row_after_insert_race -q
```

Result: `4 passed, 1 warning`

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py -q
```

Result: `44 passed, 1 warning`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `310 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_ministry_file_endpoint.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

### Hygiene

- `git diff --check` in `vul`, `cheng-mock-suite`, and `cheng-acceptance-tests`: no whitespace errors; Git only reported line-ending conversion warnings.
- `git ls-files --others --exclude-standard` in all three service worktrees: no untracked files.
- Changed-code scan for `TODO|FIXME|TBD|XXX`: no code matches.

## Review Loop Round 16 Fix Evidence - 2026-07-06

Round 16 accepted three current-feature P2 findings and one P3 coverage finding:

- product callback audit preservation was broader than the callback-scoped contract path;
- concurrent duplicate chunk persistence conflict could delete or overwrite an already durable `.part`;
- a failed multi-chunk transfer could be reset by a one-chunk retry without an explicit reset signal;
- mock negative matrix lacked an interface6 malformed callback mutation.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_product_callback_preserves_validation_error_audit backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_product_callback_under_request_order_fails_closed backend/tests/test_ministry_file_endpoint.py::test_file_service_preserves_existing_part_when_duplicate_chunk_state_conflicts backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_failed_multichunk_state_for_one_chunk_retry -q
```

RED result before production changes: `3 failed, 1 passed, 2 warnings`.

GREEN result after fixes: `4 passed, 2 warnings`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q
```

Result: `213 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `293 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

### Hygiene

- `git diff --check` in `vul`, `cheng-mock-suite`, and `cheng-acceptance-tests`: no whitespace errors; Git only reported line-ending conversion warnings.
- Changed-code scan for `TODO|FIXME|TBD|XXX`: no code matches.

## Review Loop Round 17 Fix Evidence - 2026-07-06

Round 17 accepted four current-feature P2 findings:

- interfaces 5/6/7/8 could dispatch and mutate business state when receive audit reservation failed;
- numeric-leading chunk filenames such as `file001_20260705_1_1.tar.gz.bin` were rejected even though the `fileID` segment was valid;
- duplicate pending chunk retries could overwrite an already durable `.part`;
- interface32 metadata and `/api/ministry/file` chunk state could clobber each other instead of merging by `(order_id, file_id, file_chunk_id)`.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_data_route_idempotency_policy_covers_t4_required_subtypes backend/tests/test_ministry_audit_replay.py::test_dispatch_feature_order_routes_fail_closed_when_audit_reservation_fails backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_existing_pending_chunk_without_overwriting_part backend/tests/test_ministry_file_endpoint.py::test_parse_chunk_filename_allows_numeric_leading_file_names backend/tests/test_ministry_file_endpoint.py::test_record_file_transfer_state_preserves_interface32_metadata backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_merges_with_existing_chunk_state -q
```

RED result before production changes: audit subset failed with `5 failed, 2 warnings`; file/metadata subsets failed with pending overwrite, parser rejection, metadata overwrite, and metadata duplicate-add failures.

GREEN result after fixes: `11 passed, 2 warnings`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q
```

Result: `222 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `302 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/formatters/to_detection_task.py backend/app/integrations/ministry_conn/handlers/base.py backend/app/integrations/ministry_conn/handlers/register_handler.py backend/app/integrations/ministry_conn/handlers/registry.py backend/app/integrations/ministry_conn/handlers/task_handler.py backend/app/integrations/ministry_conn/handlers/ticket_handler.py backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/services/dispatcher.py backend/app/integrations/ministry_conn/services/file_services.py backend/app/integrations/ministry_conn/services/task_service.py backend/app/services/data_transfer_service.py backend/app/services/work_order_service.py backend/tests/ministry_contract_templates.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_contract_templates.py backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_response_payloads.py backend/tests/test_zheng_protocol_business_minimum.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

### Hygiene

- `git diff --check` in `vul`, `cheng-mock-suite`, and `cheng-acceptance-tests`: no whitespace errors; Git only reported line-ending conversion warnings.
- `git ls-files --others --exclude-standard` in all three service worktrees: no untracked files.
- Changed-code scan for `TODO|FIXME|TBD|XXX`: no code matches; the only `NotImplemented` match remains the existing abstract `BaseHandler.handle` contract.

## Review Loop Round 15 Fix Evidence - 2026-07-06

Round 15 accepted three current-feature P2 finding groups:

- malformed interface6 product callback validation ACK could be lost at dispatcher/audit response recording;
- interface32 metadata rows could be mistaken for durable `/api/ministry/file` chunk receipts;
- completed file output could be cleaned up before durable completion state was written.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_product_callback_preserves_validation_error_audit backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_merge_when_metadata_row_looks_like_chunk_state backend/tests/test_ministry_file_endpoint.py::test_file_service_keeps_chunks_and_removes_output_when_completion_state_fails backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_merge_when_stale_chunk_has_no_durable_state -q
```

RED result before production changes: `3 failed, 1 passed, 2 warnings`.

GREEN result after fixes: `4 passed, 2 warnings`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q
```

Result: `210 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `290 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

### Hygiene

- `git diff --check` in `vul`, `cheng-mock-suite`, and `cheng-acceptance-tests`: no whitespace errors; Git only reported line-ending conversion warnings.
- Changed-code scan for `TODO|FIXME|TBD|XXX`: no code matches.

## Review Loop Round 14 Fix Evidence - 2026-07-06

Round 14 accepted three current-feature P2 findings:

- malformed interface8 callback validation ACK could be lost at dispatcher/audit response recording and replaced with `system_exception`;
- file-channel pending-state persistence failure could leave a non-durable `.part` that later counted toward merge;
- failed file terminal-state replay blocked the documented unambiguous single-chunk full retry recovery path.

### Focused Red/Green

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_warning_callback_preserves_validation_error_audit backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_when_chunk_state_persistence_fails backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_merge_when_stale_chunk_has_no_durable_state backend/tests/test_ministry_file_endpoint.py::test_file_service_allows_single_chunk_full_retry_after_failed_terminal_state -q
```

RED result before production changes: `4 failed, 2 warnings`.

GREEN result after fixes: `4 passed, 2 warnings`.

### Backend

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q
```

Result: `207 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q
```

Result: `287 passed, 2 warnings`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py
```

Result: `All checks passed!`

### Mock Suite

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `45 passed`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures
```

Result: `All checks passed!`

### Acceptance Tests

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q
```

Result: `21 tests collected`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result: `17 passed, 4 skipped`

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests
```

Result: `All checks passed!`

### Hygiene

- `git diff --check` in `vul`, `cheng-mock-suite`, and `cheng-acceptance-tests`: no whitespace errors; Git only reported line-ending conversion warnings.
- Changed-code scan for `TODO|FIXME|TBD|XXX`: no code matches.

## Latest Final Verdict - 2026-07-06 14:00

`feature-verify` final verdict: PASS.

- Review loop stop condition was met in Round 27: no unresolved P0/P1/P2 findings.
- Formal reviewer A: PASS.
- Formal reviewer B: initially found one P2 file-channel publish-conflict race; it was fixed, regression-tested, and B rechecked PASS.
- Formal reviewer C: PASS.
- Final backend verification: `356 passed, 2 warnings`; changed-file ruff clean.
- Final mock verification: `51 passed`; scoped ruff clean.
- Final acceptance verification: `21 tests collected`; `17 passed, 4 skipped`; ruff clean.
- Hygiene: `git diff --check` reported no whitespace errors, only Git CRLF conversion warnings; changed-code `TODO|FIXME|TBD|XXX` scan found no matches.
