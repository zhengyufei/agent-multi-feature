---
name: feature-sync
description: >
  Use when updating an existing multi-feature workspace onto the latest base
  branch, rebasing feature worktrees with _hub/scripts/sync-feature.ps1, or
  reporting sync conflicts that need manual resolution.
---

# Feature Sync

Use when updating an existing feature workspace onto the latest base branch.

## Steps

1. Run `_hub/scripts/sync-feature.ps1 -Name <id>`.
2. Use `-Base <branch>` only when overriding configured base.
3. If conflicts are reported, stop and list the service/worktree/files that need manual resolution.
4. After a clean sync, suggest project-specific compile or test commands.

## Rules

- Sync is not deployment and not final merge.
- Do not force-push.
- Do not resolve conflicts by discarding user changes.
- Subagents working after sync must read `_hub/plans/<id>/` before feature work.
