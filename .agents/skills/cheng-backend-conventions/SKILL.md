---
name: cheng-backend-conventions
description: Backend coding conventions for the Cheng multi-feature backend. Use when editing, reviewing, or generating Python backend code under features/*/vul/backend, especially ministry protocol handlers/services/tests, file transfer code, ACK/replay logic, or protocol constants.
---

# Cheng Backend Conventions

Use these rules before changing or reviewing Cheng backend Python code. They are narrow project conventions, not general Python advice.

## Required Checks

Before finalizing backend changes, scan the touched diff for:

1. Unicode escape strings such as `"\u4e2d\u6587"`.
2. New `%` formatting or `.format(...)` string formatting.
3. New hard-coded protocol numbers outside the protocol/constant modules.
4. New or changed comments that explain business/protocol behavior should preferably be Chinese.

Prefer `rg` over slower search tools.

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
