---
name: feature-new
description: >
  Use when creating, starting, or scaffolding a new feature in the multi-feature
  workspace: choose a kebab-case id, create _hub/plans/<id>, and create isolated
  worktrees with _hub/scripts/new-feature.ps1. Skip tiny fixes, pure Q&A, and
  implementation inside an existing feature.
---

# Feature New

Use when starting a new feature, important change, or refactor that deserves an
isolated workspace.

## Steps

1. Choose a kebab-case feature id.
2. Determine type: `A` single service, `B` cross-service, `C` infrastructure/platform.
3. Run `_hub/scripts/new-feature.ps1 -Name <id>`; use `-Only a,b` or `-Base <branch>` only when needed.
4. Fill `_hub/plans/<id>/feature.yaml`: title, type, changed services, conflict metadata, risk.
5. Fill `_hub/plans/<id>/proposal.md`: problem, goals, non-goals, scope, acceptance criteria.
6. Run the `conflict-lint` workflow.
7. Run the `feature-board` workflow.
8. Ask the user to confirm proposal direction before design and implementation.

## Rules

- Missing mirrors are skipped by the script; run `init-mirrors.ps1` first when real worktrees are required.
- Do not write implementation code during feature creation.
- Keep planning in `_hub/plans/<id>/`; keep service code in `features/<id>/<service>/`.
- When uncertain whether the change needs a full feature workspace, ask the project owner before creating one.
