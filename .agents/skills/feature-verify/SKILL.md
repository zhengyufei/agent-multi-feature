---
name: feature-verify
description: >
  Use as the final verification gate before marking a multi-feature workspace
  ready: read _hub/plans/<id>, run real service tests/builds, review diffs, and
  write _hub/plans/<id>/verify/EVIDENCE.md with PASS or FAIL.
---

# Feature Verify

Use as the final verification gate before marking a feature ready.

## Steps

1. Read `_hub/plans/<id>/`: manifest, proposal, design, tasks, contracts, ops notes.
2. For each changed service, run real project test/build commands and record command, exit code, and key output.
3. Review diffs against the base branch for correctness, security/risk, and regression.
4. Write `_hub/plans/<id>/verify/EVIDENCE.md` with test evidence, review findings, unresolved issues, and verdict.
5. Verdict must be exactly `PASS` or `FAIL`.

## Rules

- Do not claim success without command output.
- If verification fails, return to implementation with the failure list.
- `PASS` is required before archive.
