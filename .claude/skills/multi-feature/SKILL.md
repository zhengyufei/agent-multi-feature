---
name: multi-feature
description: Use when managing a multi-repository or multi-service feature workspace: creating feature worktrees, refreshing the board, checking manifest conflicts, syncing with base branches, verifying a feature, archiving worktrees, or working with _hub/plans feature.yaml manifests.
---

# Multi-Feature

Use this skill as the control-plane guide for a reusable multi-feature workspace.

## Pick the Workflow

| User intent | Read |
|---|---|
| Create / start / scaffold a feature | `references/feature-new.md` |
| Refresh board / list feature status | `references/feature-board.md` |
| Check conflicts / lint manifests | `references/conflict-lint.md` |
| Sync / rebase feature worktrees | `references/feature-sync.md` |
| Verify / decide if feature is ready | `references/feature-verify.md` |
| Archive / clean up finished feature | `references/feature-archive.md` |

## Core Rules

- `_hub/plans/<id>/feature.yaml` is the single source of truth.
- `_hub/board.md` is generated; never edit it manually.
- Scripts under `_hub/scripts/` do deterministic git/worktree operations.
- Keep planning in `_hub/plans/<id>/`; keep code in `features/<id>/<service>/`.
- One session should advance one feature unless the user explicitly asks for portfolio work.
- Subagents must read `_hub/plans/<id>/` before feature work.

## Skip Cases

Do not create a feature workspace for simple typo fixes, one-line bug fixes, pure Q&A, or documentation lookup.
