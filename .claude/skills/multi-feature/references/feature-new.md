# Feature New

Use when starting a new feature, important change, or refactor that deserves an isolated workspace.

## Steps

1. Choose a kebab-case feature id.
2. Determine type: `A` single service, `B` cross-service, `C` infrastructure/platform.
3. Run `_hub/scripts/new-feature.ps1 -Name <id>`; use `-Only a,b` or `-Base <branch>` only when needed.
4. Fill `_hub/plans/<id>/feature.yaml`: title, type, changed services, conflict metadata, risk.
5. Fill `_hub/plans/<id>/proposal.md`: problem, goals, non-goals, scope, acceptance criteria.
6. Run the conflict-lint workflow.
7. Run the feature-board workflow.
8. Ask the user to confirm proposal direction before design and implementation.

## Notes

- Missing mirrors are skipped by the script; run `init-mirrors.ps1` first when real worktrees are required.
- Do not write implementation code during feature creation.
