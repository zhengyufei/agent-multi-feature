# Feature Board

Use when the user asks to refresh the board, inspect active features, or update portfolio status.

## Steps

1. Read `_hub/plans/*/feature.yaml`; skip `_TEMPLATE`.
2. Generate `_hub/board.md` from manifests.
3. Include active and archived feature tables.
4. Include migration/resource ranges, API changes, and contract/runtime changes.
5. Keep the generated marker at the top.

## Rules

- Read manifests only.
- Write only `_hub/board.md`.
- Never infer changes back into `feature.yaml`.
