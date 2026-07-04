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
