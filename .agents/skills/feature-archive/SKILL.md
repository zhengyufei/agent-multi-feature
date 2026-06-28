---
name: feature-archive
description: >
  Use after a multi-feature workspace has been handed off, merged, or no longer
  needs active worktrees: confirm verification evidence, run
  _hub/scripts/archive-feature.ps1, mark the plan archived, and refresh the board.
---

# Feature Archive

Use after a feature is handed off, merged, or otherwise no longer needs active
worktrees.

## Steps

1. Confirm `_hub/plans/<id>/verify/EVIDENCE.md` exists and says `PASS`, unless the user explicitly overrides.
2. Run `_hub/scripts/archive-feature.ps1 -Name <id>`.
3. Set `_hub/plans/<id>/feature.yaml` to `status: archived`.
4. Regenerate `_hub/board.md` with the `feature-board` workflow.

## Rules

- Do not deploy or merge.
- Do not delete `_hub/plans/<id>/`; it is retained history.
- Do not force archive dirty worktrees without explicit user instruction.
