# Multi-Feature Workspace Base

Reusable control-plane skeleton for developing multiple features in parallel across one or more git repositories.

## What to Customize First

Edit `_hub/config.json`:

- `workspaceRoot`: optional absolute path of the copied workspace.
- `defaultBase`: default base branch for new feature branches.
- `branchOwner`: branch prefix owner/team name.
- `services`: service/repository names and remotes.

Then run:

```powershell
.\_hub\scripts\init-mirrors.ps1
```

## Directory Responsibilities

| Path | Purpose |
|---|---|
| `_hub/` | Control plane: docs, scripts, plans, manifests, generated board |
| `_hub/plans/_TEMPLATE/` | Files copied when creating a feature plan |
| `_hub/plans/<id>/feature.yaml` | Single source of truth for one feature |
| `_hub/scripts/` | Deterministic PowerShell git/worktree helpers |
| `_mirrors/` | Bare git mirrors, one per service |
| `features/<id>/<service>/` | Isolated feature worktrees |
| `.agents/skills/` | Codex repo-local skills, one directory per skill |
| `.claude/skills/multi-feature/` | Claude Code skill package |

## Create a Feature

```powershell
.\_hub\scripts\new-feature.ps1 -Name example-feature
```

Then fill:

```text
_hub/plans/example-feature/feature.yaml
_hub/plans/example-feature/proposal.md
```

Use the `conflict-lint` skill to lint conflicts and the `feature-board` skill to regenerate `_hub/board.md`.

## Common Scripts

| Script | Purpose |
|---|---|
| `init-mirrors.ps1 [-Only a,b]` | Bare clone configured services into `_mirrors/` |
| `new-feature.ps1 -Name <id> [-Only a,b] [-Base <branch>]` | Create feature branch, worktrees, and plan skeleton |
| `sync-feature.ps1 -Name <id> [-Base <branch>]` | Rebase feature worktrees onto current base |
| `archive-feature.ps1 -Name <id> [-DeleteBranch] [-Force]` | Remove feature worktrees after handoff |

`_hub/board.md` is generated. Do not edit it manually.
