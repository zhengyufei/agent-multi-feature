---
name: conflict-lint
description: >
  Use when checking whether active multi-feature plans collide before starting,
  handing off, syncing, verifying, or merging work. Reads _hub/plans/*/feature.yaml
  and reports PASS or FAIL findings without modifying files.
---

# Conflict Lint

Use before starting, handing off, or merging features, and whenever the user asks
whether active features collide.

## Inputs

Read `_hub/plans/*/feature.yaml`, excluding `_TEMPLATE` and archived features.

## Checks

- Same service with overlapping `migration_range`.
- Same `service + endpoint` in `api_changes`.
- Same tag/resource/name in `contract_changes`, or two active changes to the same shared resource.

## Output

- `PASS` when no conflicts are found.
- `FAIL + N findings` when conflicts exist.
- Each finding should name both features, the collision point, and the suggested coordination action.

Do not modify files.
