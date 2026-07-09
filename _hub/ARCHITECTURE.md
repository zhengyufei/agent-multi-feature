# Multi-Feature Workspace Architecture

This is a reusable base for parallel feature development across multiple git repositories.

## Layers

```text
L3  Portfolio governance
    feature.yaml manifests -> board.md and conflict checks

L2  Single-feature lifecycle
    _hub/plans/<id>/ proposal, design, tasks, verification evidence

L1  Physical workspace
    _mirrors bare repositories + features/<id>/<service> worktrees
```

## Physical Layout

```text
<workspace>/
  .agents/skills/multi-feature/
  .claude/skills/multi-feature/
  _hub/
    config.json
    board.md
    plans/
      _TEMPLATE/
      <feature>/
        feature.yaml
        proposal.md
        design.md
        contract.md
        ops.md
        tasks.md
        decisions/
        verify/
    templates/
      deliverables/
    scripts/
      lib.ps1
      init-mirrors.ps1
      new-feature.ps1
      sync-feature.ps1
      archive-feature.ps1
  _mirrors/
    <service>.git/
  features/
    <feature>/
      <service>/
```

## Branch Model

New feature branches use:

```text
<branchOwner>/yyyyMMdd/feature/<feature-id>
```

`branchOwner` and `defaultBase` come from `_hub/config.json`. A service may override the base branch with its own `base` field.

## Feature Manifest

`_hub/plans/<id>/feature.yaml` is the single source of truth for:

- identity and title
- status and phase
- base and feature branch
- services changed by the feature
- migration ranges or other numbered resources
- API or cross-service contract changes
- runtime/config/deploy-tag changes
- risk summary and links

Generated files such as `_hub/board.md` must be rebuilt from manifests instead of edited manually.

## Lifecycle

| Phase | Purpose |
|---|---|
| explore | Understand affected code and requirements |
| propose | Write goal, non-goals, scope, completion criteria |
| isolate | Create branches and worktrees |
| design | Write technical design and cross-service contracts |
| plan | Break design into independently verifiable tasks |
| implement | Change code and tests in feature worktrees |
| verify | Run real tests and review the feature diff |
| ready | Feature is ready for project-specific handoff |
| archived | Worktrees removed, plan retained as history |

## Conflict Classes

The default governance checks are intentionally generic:

- `migration_range`: numbered database or schema migration ranges.
- `api_changes`: service + endpoint ownership collisions.
- `contract_changes`: shared runtime resources, deploy tags, contract names, queue/topic names, or similar collision-prone resources.

Projects can reinterpret or extend these fields, but they should remain manifest-driven.

## Scripts vs Skills

PowerShell scripts perform deterministic filesystem and git operations.
The `multi-feature` skills decide when to run those scripts, how to fill manifests, and how to report conflicts or verification evidence.
