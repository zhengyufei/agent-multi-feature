---
name: multi-feature
description: >
  Use for broad questions about the multi-feature workspace lifecycle, choosing
  the right feature workflow skill, or explaining _hub manifests, mirrors,
  worktrees, and plans. For concrete create, board, conflict, sync, verify, or
  archive tasks, prefer the matching feature-* skill.
---

# Multi-Feature

Use this skill as the control-plane overview for a reusable multi-feature
workspace. It helps choose the focused workflow skill and explains the shared
invariants.

## Pick the Workflow

| User intent | Use skill |
|---|---|
| Create / start / scaffold a feature | `feature-new` |
| Refresh board / list feature status | `feature-board` |
| Check conflicts / lint manifests | `conflict-lint` |
| Sync / rebase feature worktrees | `feature-sync` |
| Verify / decide if feature is ready | `feature-verify` |
| Archive / clean up finished feature | `feature-archive` |

## Core Rules

- `_hub/plans/<id>/feature.yaml` is the single source of truth.
- `_hub/board.md` is generated; never edit it manually.
- Scripts under `_hub/scripts/` do deterministic git/worktree operations.
- Keep planning in `_hub/plans/<id>/`; keep code in `features/<id>/<service>/`.
- One session should advance one feature unless the user explicitly asks for portfolio work.
- Subagents must read `_hub/plans/<id>/` before feature work.

## Skip Cases

Do not create a feature workspace for simple typo fixes, one-line bug fixes, pure Q&A, or documentation lookup.

## Boundary

Do not run lifecycle scripts from this overview skill. Switch to the focused
skill for the concrete workflow before editing files or running `_hub/scripts/`.
