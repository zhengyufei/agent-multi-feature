# T5 contract-test evidence summary

Date: 2026-07-05

## Scope

T5 adds reusable backend contract-test templates for the already refactored ministry entry points. It verifies the current contract behavior and does not implement Zheng Yufei's new interface feature work.

## Changed Files

- `features/gate-ministry-entry-contract/vul/backend/tests/ministry_contract_templates.py`
- `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_contract_templates.py`
- `_hub/plans/gate-ministry-entry-contract/t5-contract-tests-plan.md`
- `_hub/plans/gate-ministry-entry-contract/tasks.md`
- `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`
- `_hub/plans/gate-ministry-entry-contract/verify/t5-contract-test-evidence-summary.md`

## Coverage

- Interface 15: policy route, `dataType=2`, `dataSubType=302`.
- Interface 17: test-data route, `dataType=2`, `dataSubType=307`, `tstType=1`.
- Interface 24: device command route, `dataType=2`, `dataSubType=309`.
- Interface 29: platform event route, `dataType=2`, `dataSubType=303`.
- Interface 33: file channel, `dataType=0`, `dataSubType=0`, `/api/ministry/file`.
- Negative templates:
  - Unknown subtype `399` returns `id_not_found` and does not use fallback routing.
  - Idempotent data route fails closed when audit reservation fails.
- Path contract:
  - Acceptance paths are `/api/ministry/receive` and `/api/ministry/file`.
  - Old `/ministry/receive` is not used by the T5 acceptance tests.

## TDD Evidence

- RED:
  - Command: `conda run -n vul-backend-py311 python -m pytest tests\test_ministry_contract_templates.py -q`
  - Result: collection failed with `ModuleNotFoundError: No module named 'tests.ministry_contract_templates'`.
- GREEN:
  - Command: `conda run -n vul-backend-py311 python -m pytest tests\test_ministry_contract_templates.py -q`
  - Result: `9 passed, 1 warning`.

## Review Fixes

- Removed a fake `_contract_endpoint` key from the outer envelope helper. Endpoint metadata now lives on the fake request object's `url.path`, so the test request body remains faithful to the real ministry envelope.
- Added explicit case-matrix and route-path assertions to make the 15/17/24/29/33 coverage and `/api/ministry/...` acceptance paths visible.
- Fixed the route-path assertion after review showed `APIRouter.routes` already stores full paths.

## Verification

- `conda run -n vul-backend-py311 python -m pytest tests\test_ministry_contract_templates.py tests\test_ministry_dispatcher_routing.py tests\test_ministry_file_endpoint.py tests\test_ministry_audit_replay.py tests\test_ministry_response_payloads.py -q`
  - Result: `83 passed, 2 warnings`.
- Final broader backend test command: `conda run -n vul-backend-py311 python -m pytest tests -q`
  - Result: `91 passed, 2 warnings`.
- `conda run -n vul-backend-py311 ruff check tests\test_ministry_contract_templates.py tests\ministry_contract_templates.py`
  - Result: `All checks passed!`.
- `conda run -n vul-backend-py311 python -m py_compile tests\test_ministry_contract_templates.py tests\ministry_contract_templates.py`
  - Result: passed.

## Residual Notes

- The T5 success-path tests use fake handlers/services to verify routing, response envelope, encryption-header plumbing, file ACK shaping, and reusable case structure. They are contract templates, not full real-crypto integration tests.
- Future expansion can add rows for 5/6, 7/8, 17-22, and 29-32 without rewriting the test harness.
