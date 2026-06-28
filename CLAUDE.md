# CLAUDE.md — Multi-Feature Workspace Base

This workspace is a reusable base for parallel feature development across one or more git repositories.
It is project-neutral by design. After copying it to a new project, update `_hub/config.json` before running any scripts.

## Core Ideas

- Bare mirrors live in `_mirrors/<service>.git`.
- Isolated feature worktrees live in `features/<id>/<service>`.
- Plans and manifests live in `_hub/plans/<id>/`.
- `_hub/plans/<id>/feature.yaml` is the single source of truth.
- `_hub/board.md` is generated from manifests and must not be edited by hand.
- Deployment, release, and final merge policy belong to the target project, not this base template.
- One session should advance one feature. Use separate sessions for separate features.

## Skills

Both Codex and Claude Code get one consolidated skill package:

```text
.agents/skills/multi-feature/
.claude/skills/multi-feature/
```

Use the `multi-feature` skill when creating a feature workspace, refreshing the board, checking conflicts, syncing with base, verifying a feature, or archiving a finished feature.

## Directory Map

```text
_hub/
  config.json
  board.md
  ARCHITECTURE.md
  SESSION_HANDOFF.md
  plans/_TEMPLATE/
  plans/<id>/
  scripts/
_mirrors/
features/
```

## Lifecycle

`explore -> propose -> isolate -> design -> plan -> implement -> verify -> ready -> archived`

Keep planning artifacts in `_hub/plans/<id>/`. Keep code changes in `features/<id>/<service>/`.

## Skip Cases

Small typo fixes, one-line bug fixes, pure Q&A, configuration lookup, and documentation reads do not need the full lifecycle.

## Subagent Rule

Subagents must read `_hub/plans/<id>/` before doing feature work.
