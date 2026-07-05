# T4 Audit / Idempotency Evidence Summary

## Scope

- Service: `vul`
- Task: T4 audit/idempotency/replay policy
- Endpoint: `POST /api/ministry/receive`
- Required coverage: duplicate `orderID` must not duplicate business writes; erroneous messages must be locatable; `201-203` and `301-309` must have a verifiable idempotency strategy.

## Implementation Summary

- Added `MinistryMessageAudit` model and `ministry_message_audit` SQL table.
- Dispatcher now records received, failed, and responded audit states for unified ministry ingress.
- Dispatcher fails closed for idempotent data routes when audit reservation cannot be written.
- RegisterHandler now checks completed/in-flight audit records and existing business rows before invoking `DataTransferService`.
- `201/202/203` and `301/302/303/304/305/306/307` have business-table duplicate fallback by `order_id`.
- `308/309` use the audit table as the replay gate because the current business targets do not carry `order_id`.
- Terminal audit rows are not overwritten by later `received` writes.
- Replay ACK construction failures no longer fall through into business handling.

## Local Database Evidence

- PostgreSQL database checked: `vul`
- DDL applied locally with `psql` against `127.0.0.1:5432`.
- Verified columns:
  - `id`
  - `order_id`
  - `endpoint`
  - `request_id`
  - `route_type`
  - `route_sub_type`
  - `outer_body`
  - `headers`
  - `inner_message`
  - `response_body`
  - `status`
  - `error_code`
  - `error_text`
  - `replay_count`
  - `created_at`
  - `updated_at`

## Verification Evidence

- `ruff`: `All checks passed!`
- T4 focused pytest after review fixes: `25 passed, 2 warnings`
- T4 + dispatcher pytest after review fixes: `41 passed, 2 warnings`
- Full T1-T4 related pytest: `74 passed, 2 warnings`
- `py_compile`: passed for T4 touched modules/tests.
- Real local PG success audit spot:
  - HTTP status: `200`
  - audit status: `responded`
  - route: `[2, 307]`
  - `request_id` length: `32`
  - inner subtype: `307`
  - response status: `0`
- Real local PG replay spot for `dataSubType=308`:
  - first HTTP status: `200`
  - second HTTP status: `200`
  - fake service calls: `1`
  - audit status: `responded`
  - replay count: `1`
  - route: `[2, 308]`

## Review Notes

- Reviewer C found terminal audit `request_id` overwrite could bypass 308/309 replay. Accepted and fixed.
- Reviewer C found audit reservation fail-open could allow business mutation without audit state. Accepted and fixed for idempotent data routes.
- Reviewer B found in-flight `received` reservation stealing, terminal demotion by malformed retry, in-flight terminalization, and stale received + business-row recovery gaps. Accepted and fixed.
- Reviewer A found business duplicate fallback used exact-one-row semantics instead of existence semantics for multi-row subtypes such as 305/306. Accepted and fixed.
- Final reviewer convergence: Reviewer A, Reviewer B, and Reviewer C all reported no findings requiring code changes.
