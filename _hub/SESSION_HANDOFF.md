# Session Handoff Template

Update this file after copying the base into a real project.

## Current Status

- Workspace root:
- Project:
- Default base branch:
- Branch owner/prefix:
- Services configured:
- Mirrors initialized: no
- First feature created: no

## Locked Decisions

- Planning artifacts live under `_hub/plans/<id>/`.
- `feature.yaml` is the single source of truth.
- `board.md` is generated from manifests.
- Service code lives in feature worktrees under `features/<id>/<service>/`.
- Release/deploy/merge policy is project-specific.

## Next Steps for a New Project

1. Fill `_hub/config.json`.
2. Run `.\_hub\scripts\init-mirrors.ps1`.
3. Create a small first feature with `.\_hub\scripts\new-feature.ps1 -Name <id>`.
4. Fill `_hub/plans/<id>/feature.yaml` and `proposal.md`.
5. Use the `multi-feature` skill to run conflict lint and refresh the board.

## Notes for Future Sessions

- Read this file first.
- Read `_hub/ARCHITECTURE.md` for the workspace model.
- For any active feature, read `_hub/plans/<id>/` before editing code.
