# AGENTS.md — Multi-Feature Workspace Base

This workspace is a reusable base for parallel feature development across one or more git repositories.
It is intentionally project-neutral. After copying it to a new project, update `_hub/config.json` first.

## Core Ideas

- Each service/repository has one bare mirror in `_mirrors/<service>.git`.
- Each feature gets an isolated workspace at `features/<id>/<service>`.
- Feature planning lives in `_hub/plans/<id>/`, not inside service repositories.
- `_hub/plans/<id>/feature.yaml` is the single source of truth for feature status, scope, branches, and conflict metadata.
- `_hub/board.md` is generated from manifests. Do not edit it by hand.
- Deployment and final merge are project-specific and outside this base template.
- One session should advance one feature. Use separate sessions for separate features.

## Directory Map

```text
.agents/skills/                 Codex repo-local skills, one directory per skill
.claude/skills/multi-feature/   Claude Code skill package
_hub/                           Control plane: plans, manifests, board, scripts, docs
  config.json                   Service registry and branch defaults
  board.md                      Generated board, derived from feature.yaml files
  ARCHITECTURE.md               Template architecture notes
  SESSION_HANDOFF.md            Handoff template for new sessions
  plans/<id>/                   Feature plan, manifest, tasks, decisions, verification evidence
  plans/_TEMPLATE/              Plan template copied by new-feature.ps1
  scripts/*.ps1                 Deterministic git/worktree helpers
_mirrors/<service>.git          Bare git mirrors
features/<id>/<service>         Feature worktrees
```

## Feature Lifecycle

`explore -> propose -> isolate -> design -> plan -> implement -> verify -> ready -> archived`

- Use the focused Codex skills for feature creation, board generation, conflict linting, sync, verification, and archive.
- Use project-specific implementation/test skills only after the feature workspace and plan exist.
- Keep plan updates in `_hub/plans/<id>/`; keep code changes in `features/<id>/<service>/`.

## Skip the Workflow

Small typo fixes, single-line bug fixes, pure Q&A, and simple documentation reads do not need the full feature lifecycle.
When uncertain, ask the project owner before creating a feature workspace.

## Subagent Rule

Subagents working on a feature must read `_hub/plans/<id>/` first. They should not rely on conversation memory alone.
