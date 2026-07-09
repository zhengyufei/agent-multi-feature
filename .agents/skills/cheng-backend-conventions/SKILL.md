---
name: cheng-backend-conventions
description: Backend coding conventions for the Cheng multi-feature backend. Use when editing, reviewing, generating, or running tests for Python backend code under features/*/vul/backend, especially ministry protocol handlers/services/tests, file transfer code, ACK/replay logic, protocol constants, database schema, or SQL handoff files.
---

# Cheng Backend Conventions

Use these rules before changing or reviewing Cheng backend Python code. They are narrow project conventions, not general Python advice.

## Project Python Environment

This Windows workspace may use either a feature-local `.venv` managed by `uv` or the legacy conda env for backend Python. Do not rely on bare `python` or `pytest` because the Windows App Execution Alias may resolve `python` to `C:\Users\catwo\AppData\Local\Microsoft\WindowsApps\python.exe`.

Preferred for feature worktrees when `.venv` exists:

- uv: `C:\Users\catwo\.local\bin\uv.exe`
- Python: `features/<feature-id>/.venv/Scripts/python.exe`
- Pin: `features/<feature-id>/.python-version` with `3.11`

Create or refresh a shared feature venv:

```powershell
cd D:\work\multi-feature_cheng\features\<feature-id>
& 'C:\Users\catwo\.local\bin\uv.exe' python install 3.11
& 'C:\Users\catwo\.local\bin\uv.exe' python pin 3.11
& 'C:\Users\catwo\.local\bin\uv.exe' venv --python 3.11 .venv
& 'C:\Users\catwo\.local\bin\uv.exe' pip install --python .venv\Scripts\python.exe -r vul\backend\requirements.txt -e cheng-mock-suite -e cheng-acceptance-tests
```

Preferred PowerShell pattern:

```powershell
& 'D:\work\multi-feature_cheng\features\<feature-id>\.venv\Scripts\python.exe' -m pytest tests\some_test.py -q
```

Legacy conda environment:

- Conda command: `D:\Programs\Miniconda3\condabin\conda.bat`
- Conda env: `vul-backend-py311`
- Python: `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe`
- Version checked in this workspace: Python 3.11.15

On this Windows host, `vul-backend-py311` may fail at `import select` because Smart App Control / Code Integrity blocks `D:\Programs\Miniconda3\envs\vul-backend-py311\DLLs\select.pyd` with event IDs 3033/3077. If that happens, use the feature-local uv `.venv`.

Conda PowerShell fallback:

```powershell
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest tests\some_test.py -q
```

Direct conda interpreter fallback when `conda run` is slow and `import select` works:

```powershell
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\some_test.py -q
```

For backend imports, run commands from `features/<feature-id>/vul/backend` unless the command explicitly sets paths. Use `python -m pytest` instead of `pytest` so the selected environment controls the test runner.

## Required Checks

Before finalizing backend changes, scan the touched diff for:

1. Unicode escape strings such as `"\u4e2d\u6587"`.
2. New `%` formatting or `.format(...)` string formatting.
3. New hard-coded protocol numbers outside the protocol/constant modules.
4. New or changed comments that explain business/protocol behavior should preferably be Chinese.
5. Database shape changes reflected in the matching SQL handoff file and feature ops notes.

Prefer `rg` over slower search tools.

## Database And SQL Handoff

When a feature changes DB shape or DB assumptions that operations must apply, update the corresponding SQL file under `features/<feature-id>/vul/backend/sql/` in the same feature. Do this for tables, columns, indexes, constraints, defaults, enum/seed data, and required legacy-table migrations.

Do not leave schema requirements only in ORM/SQLModel models, local acceptance preparation scripts, pytest fixtures, report evidence, or conversation notes. If a test/helper discovers that the target DB needs DDL for the feature to pass, promote that DDL into the SQL file before final verification.

Write SQL for ops handoff:

- Prefer idempotent statements such as `CREATE TABLE IF NOT EXISTS`, `CREATE INDEX IF NOT EXISTS`, `ALTER TABLE ... ADD COLUMN IF NOT EXISTS`, and guarded `DO $$` blocks.
- For new unique constraints, include duplicate-data detection and fail loudly with a useful message rather than silently dropping or rewriting production data.
- Record the SQL file path, apply notes, validation query, and rollback boundary in `_hub/plans/<feature-id>/ops.md`.
- Update `_hub/plans/<feature-id>/feature.yaml` when the feature originally claimed no production DDL or no migration scope.
- If no existing SQL file matches, add the narrowest project-appropriate SQL file under `vul/backend/sql/` and document why in `ops.md`.

## No Unicode Escape Strings

Do not add human-readable messages as `\uXXXX` escaped strings.

Use plain English for new runtime messages by default:

```python
UNPACK_SUCCESS_MESSAGE = "unpack completed"
PENDING_CHUNKS_MESSAGE = "waiting for more chunks"
```

If a product or protocol requirement truly requires Chinese text, write the UTF-8 Chinese literal directly and keep the scope narrow. Do not encode it as `\uXXXX`.

This rule applies to runtime messages, ACK details, test fixtures, constants, and review-driven edits. Do not expand a fix into unrelated comments or examples unless the user explicitly asks.

## Prefer Chinese Comments

Use Chinese for new or modified comments when the comment explains business behavior, ministry protocol mapping, acceptance boundaries, or non-obvious implementation intent.

项目后端新增解释性注释时，优先写中文注释。

Preferred:

```python
# 接口32只记录文件元数据，真实分片由 /file 通道补齐。
```

Accept English comments when they are purely technical and already match the surrounding file style, or when editing a small area where rewriting the comment would create unrelated churn.

Do not confuse comments with runtime strings:

- Runtime messages/logs/ACK details should follow the "No Unicode Escape Strings" and "Use F-Strings" rules.
- Comments/docstrings should be readable for this project's maintainers, so Chinese is preferred when adding explanatory text.

## Use F-Strings

Use f-strings with `{}` expressions for string interpolation in new or modified backend code.

Preferred:

```python
message = f"chunk={file_chunk_id}/{file_total_chunk}, orderID={order_id}"
```

Avoid:

```python
message = "chunk=%s/%s, orderID=%s" % (file_chunk_id, file_total_chunk, order_id)
message = "chunk={}/{}, orderID={}".format(file_chunk_id, file_total_chunk, order_id)
message = "chunk=" + str(file_chunk_id) + "/" + str(file_total_chunk)
```

For existing code, only rewrite nearby formatting that is part of the touched change. Do not perform broad formatting churn unless requested.

## Centralize Protocol Numbers

Protocol-sensitive numbers must not be scattered through handlers, services, routers, tests, or formatters.

Examples of protocol-sensitive values:

- `orderType`, `dataType`, `orderSubType`, `dataSubType`
- ministry interface subtype values such as `5/6/7/8/15/24/29/30/31/32`
- ACK/status codes
- file transfer status/direction codes
- `svcType`, protocol file types, route families, and callback subtype mappings

Use an existing enum/constant first. Current common locations include:

- `backend/app/core/constants.py`
- `backend/app/enums/assessment.py`
- `backend/app/integrations/ministry_conn/models/envelope.py`
- a future dedicated `backend/app/integrations/ministry_conn/protocol/` module if present

If no suitable definition exists, add one in the closest protocol/constant module and import it from call sites.

Do not turn ordinary implementation counts or indexes into constants just because they are numbers. Only centralize values that translate protocol meaning or are needed for protocol validation/debugging.

## Review Response Pattern

When a review points out one of these issues:

1. Fix the narrow runtime/code issue first.
2. Update affected tests to reference the same constant when practical.
3. Avoid expanding into comments, docs, examples, or unrelated files unless asked.
4. Record the review note if the current feature has a manual review document.
