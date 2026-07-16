---
name: cheng-backend-conventions
description: Use when editing, reviewing, generating, or testing Cheng Python backend code under features/*/vul/backend, especially ministry protocol handlers, services, tests, SQL, and file transfer.
---

# Cheng Backend Conventions

## Environment

- Run backend commands from `features/<feature-id>/vul/backend`.
- Do not use bare `python` or `pytest` on Windows.
- Prefer `features/<feature-id>/.venv/Scripts/python.exe -m pytest ...`.
- Legacy fallback: `D:\Programs\Miniconda3\condabin\conda.bat run --no-capture-output -n vul-backend-py311 python -m pytest ...`.
- If conda cannot import `select`, use the feature `.venv`.
- For PostgreSQL tests, use `_hub/scripts/run-feature-backend-pytest.ps1`; it pins the feature venv, loopback PostgreSQL, a `codex_*` database, and required environment variables.
- Do not rely on ambient `DB_*` values. Test collection imports legacy modules that can load `.env.dev` and mutate process environment even when their tests are skipped.
- Treat `.env.dev` as shared/test-environment configuration. Use local override files and restore temporary test configuration before handoff.

## Code Rules

- Use f-strings; do not add `%` formatting or `.format()`.
- Do not add `\uXXXX` human-readable strings. Runtime messages use plain English unless Chinese is required; explanatory comments prefer Chinese.
- Protocol numbers (`orderType` / subtype / status / file codes) belong in existing protocol enums/constants, not call sites. Do not turn ordinary indexes/counts into constants.
- Before finalizing, scan the touched diff for the preceding three rules.

## Naive Timestamp Contract

For new or modified PostgreSQL `timestamp without time zone` business values, persist **Asia/Shanghai wall-clock time**.

- Protocol UTC epoch: UTC aware -> `Asia/Shanghai` -> remove `tzinfo` -> persist. Reverse this on protocol output.
- Reuse `app.integrations.ministry_conn.protocol.time` for ministry paths; otherwise use an equally explicit `ZoneInfo("Asia/Shanghai")` conversion.
- Do not use bare `datetime.now()`, `datetime.utcnow()`, `datetime.now(timezone.utc)`, bare `CURRENT_TIMESTAMP`, or `NOW()` for a new naive business-time write/default.
- New SQL defaults use `DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai')`.
- Do not migrate existing UTC defaults or historical values unless explicitly requested. Add a UTC epoch <-> Beijing-naive round-trip test when changing a protocol time boundary.

## Database Handoff

- Reflect DB shape or required DB assumptions in the feature SQL handoff file; do not leave them only in models/tests/helpers.
- Prefer idempotent DDL and record apply/validation/rollback notes in `_hub/plans/<feature-id>/ops.md`.
- Record review findings in the feature manual-review document when it exists.
