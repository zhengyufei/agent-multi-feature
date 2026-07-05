# Feature Verify Evidence - gate-ministry-entry-contract

Generated: 2026-07-05 21:01:15 +08:00

## Verdict

PASS

No unresolved P0/P1/P2 findings were reported by the final adversarial reviewers.

## Scope

Feature: `gate-ministry-entry-contract`

Services checked:

- `vul`
- `cheng-mock-suite`
- `cheng-acceptance-tests`

Plan documents read:

- `_hub/plans/gate-ministry-entry-contract/feature.yaml`
- `_hub/plans/gate-ministry-entry-contract/proposal.md`
- `_hub/plans/gate-ministry-entry-contract/design.md`
- `_hub/plans/gate-ministry-entry-contract/tasks.md`
- `_hub/plans/gate-ministry-entry-contract/contract.md`
- `_hub/plans/gate-ministry-entry-contract/ops.md`
- `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md`

## Real Test Evidence

| Service | Command | Result |
| --- | --- | --- |
| `vul/backend` | `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` | `137 passed, 2 warnings` |
| `vul/backend` | `conda run --no-capture-output -n vul-backend-py311 ruff check <changed app/tests files>` | `All checks passed!` |
| `cheng-mock-suite` | `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` | `43 passed` |
| `cheng-mock-suite` | `conda run --no-capture-output -n vul-backend-py311 ruff check <changed mock/test files>` | `All checks passed!` |
| `cheng-acceptance-tests` | `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only` | `15 tests collected` |
| `cheng-acceptance-tests` | `conda run --no-capture-output -n vul-backend-py311 python tools\run.py --suite smoke --env local -- --collect-only` | `2/15 tests collected` for smoke suite |
| `cheng-acceptance-tests` | `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` | `11 passed, 4 skipped` |
| `cheng-acceptance-tests` | `conda run --no-capture-output -n vul-backend-py311 python tools\run.py --suite smoke --env local` | `2 passed, 13 deselected` |

Notes:

- The skipped `cheng-acceptance-tests` cases are marked `integration` or `requires_pg`, matching the plan that the default suite must run without PostgreSQL, Redis, or a live backend.
- Running the acceptance suite wrote an ignored local report under `features/gate-ministry-entry-contract/cheng-acceptance-tests/reports/20260705_205027/`.

## Reviewer Verdicts

| Reviewer | Lens | Verdict | Blocking findings |
| --- | --- | --- | --- |
| Reviewer A | Correctness / requirements | PASS | None |
| Reviewer B | Security / data integrity / ops | PASS | None |
| Reviewer C | Regression / compatibility / test coverage | PASS | None |

### Reviewer A Evidence

- Confirmed `/api/ministry/receive` normalizes both `orderType/orderSubType` and `dataType/dataSubType`.
- Confirmed unknown subtype returns `id_not_found` without fallback routing.
- Confirmed dispatcher owns encrypted response construction for `rspMsgCnt` and `X-Enc-*`.
- Confirmed `/api/ministry/file` exists and processes multipart `fileChunk`.
- Confirmed tests cover unknown subtype, file group key/envelope behavior, and T4 idempotency for 201-203 and 301-309.

### Reviewer B Evidence

- Confirmed caller public key, group key, and platform private key paths are separated.
- Confirmed exact caller key is required for inbound signature verification; group key fallback is not used for file metadata authentication.
- Confirmed pending business commit happens after encrypted response and response audit succeed; failure paths roll back.
- Confirmed replay/audit owner fencing covers stale retry, terminal audit, and duplicate ACK paths.
- Confirmed `/api/ministry/file` has request body, chunk, total, archive extraction, path traversal, and concurrency boundaries.
- Confirmed `ops.md` documents manual `ministry_message_audit` DDL application because the project has no Alembic migration directory.

### Reviewer C Evidence

- Confirmed direct APIs remain available and are not treated as the final unified-entry acceptance path.
- Confirmed tests assert `/api/ministry/receive` and `/api/ministry/file`, and do not use legacy `/ministry/receive` as the acceptance route.
- Confirmed `cheng-mock-suite` default contract suite covers both receive and file paths.
- Confirmed backend test files cover routing, response payloads, file endpoint, audit replay, and contract templates.
- Confirmed `cheng-acceptance-tests` worktree is clean and its default/smoke behavior matches the skeleton-only acceptance role.

## Unresolved Items

None blocking for feature handoff.

Operational follow-ups:

- Push is intentionally not done in this session because VPN is off.
- Production/test/other environments must manually apply the `ministry_message_audit` DDL from `backend/sql/vul.sql` before enabling the T4 audit/idempotency path.

