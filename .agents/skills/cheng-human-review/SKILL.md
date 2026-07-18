---
name: cheng-human-review
description: Use when conducting, documenting, or following up a human code review for a Cheng multi-feature task, including requests such as "人工 review", "一起审这个文件", "记录 review 交流", or "按维护者意见调整". Produces a traceable manual-review-notes.md with scope, evidence, reviewer decisions, fixes, and verification without conflating it with automated review loops.
---

# Cheng Human Review

## Core Rule

Treat the human reviewer as a decision-maker, not a source of unstructured comments. Record the exact review question, evidence, decision, ownership boundary, and verification result. Do not silently turn an opinion into a code change.

## Start

1. Identify `<feature-id>` and read `_hub/plans/<feature-id>/feature.yaml`, plan, design, contract, `ops.md`, and existing `manual-review-notes.md` when present.
2. Establish the review base and current commit with `git merge-base`, `git log`, and `git diff --stat <base>...HEAD`.
3. Agree on the exact target: a file, a behavior, a delivery artifact, or a reviewer statement. Keep unrelated repository issues out of scope.
4. If an authoritative maintainer's commit or written direction exists, treat it as the default intended behavior. Investigate before proposing a different design.

## Review Conversation

For each item:

1. State what the code/document currently does, with file and line evidence.
2. Explain the behavior against the feature contract and base branch.
3. Ask or answer one concrete decision at a time; do not bundle unrelated concerns.
4. Classify the outcome:

| Outcome | Meaning | Next action |
| --- | --- | --- |
| Finding | A feature-related P0/P1/P2/P3 defect or regression | Fix, test, then record verification |
| Accepted decision | Reviewer confirms the design or boundary | Preserve it and record rationale |
| Rejected proposal | Change is outside scope or conflicts with authority | Do not implement it |
| Follow-up | Legitimate work, but not part of this feature | Create a separately scoped plan/feature |
| Evidence gap | Claim cannot yet be proven | Name the exact missing command, fixture, or owner |

Respect ownership boundaries. Reviewing frontend code may inform backend contract decisions, but do not commit frontend changes when the feature owns only backend. Likewise, do not repair unrelated backend findings merely because they are nearby.

## Required Record

Maintain `_hub/plans/<feature-id>/manual-review-notes.md`. Add to the existing document; do not overwrite historical review entries. Use this shape:

```markdown
## R<n> <short title>

- **Review target**: `<path>` / behavior
- **Comparison base**: `<branch or SHA>`
- **Current commit**: `<SHA>`
- **Status**: `open | accepted | fixed | deferred | superseded`
- **Evidence**: code path, command output, maintainer statement, or delivery artifact
- **Human decision**: exact decision and rationale
- **Scope / ownership**: why this belongs to the feature, or why it does not
- **Action**: code/doc/test change, or explicit no-change decision
- **Verification**: command and result; use `not run` only when truly not applicable
```

Keep a compact top summary table with ID, target, decision, status, and anchor link. Mark an old conclusion `superseded` rather than rewriting history when later maintainer guidance changes it.

## Implementing an Accepted Change

1. Restate the accepted behavior before editing.
2. Change only feature-owned files and corresponding tests/docs/SQL handoff as needed.
3. For database schema changes, put executable DDL only in the feature handoff SQL; keep it limited to actual feature table/index/column changes. Do not add legacy database inspection or repair logic unless explicitly requested.
4. Run focused verification first, then the relevant regression suite.
5. Record the final commit and verification in the same review item.

## Outputs

- `manual-review-notes.md`: human discussion and decisions.
- Code/tests/ops/report updates only for accepted, in-scope outcomes.
- `verify/REVIEW_LOOP.md` remains reserved for automated review-loop rounds; link to it when useful, but do not mix records.
- Final response: list decisions first, then changed files, verification, and any explicit follow-up boundary.

## Do Not

- Claim a review item is fixed without a command result.
- Reinterpret a maintainer's merged code without evidence.
- Label an API "local only" when it persists locally and also calls the upstream service.
- Inflate a documentation review into a production-joint-test claim.
- Include unrelated diff cleanup merely to reduce visual noise.
