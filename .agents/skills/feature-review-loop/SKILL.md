---
name: feature-review-loop
description: Use when a PlanX feature has finished implementation and needs iterative post-development review before commit, push, handoff, or verification.
---

# Feature Review Loop

Post-implementation review loop for one PlanX feature. Keep one stable team of three independent reviewer subagents for the whole loop, share adjudications and environment facts between rounds, fix accepted current-feature P0/P1/P2 issues, and stop only when the current round has no unresolved P0/P1/P2 issues.

## Preconditions

- Work on exactly one active feature in `G:\work\multi-feature`.
- Identify `<id>` from the current branch, path under `features/<id>/`, or `_hub/plans/<id>/feature.yaml`.
- Read `_hub/plans/<id>/` before reviewing: at minimum `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, and any `decisions/`, `ops/`, `contract/`, or security notes that exist.
- Inspect the feature diff for every affected service worktree under `features/<id>/<svc>/`.
- Create or read `_hub/plans/<id>/verify/REVIEW_CONTEXT.md`. It is the shared memory for scope facts, prior adjudications, test commands, environment constraints, and known false positives.
- Do not use this skill as the final gate. After the loop converges, still run `feature-verify` when the feature is ready for formal handoff.

## Stable Reviewer Team

- Spawn exactly three reviewers once at loop start and retain their agent IDs until the loop stops.
- Reuse the same Reviewer A/B/C with `send_input` every round. A fresh review means re-reading the updated diff, not replacing the reviewer.
- Replace a reviewer only when its agent is unavailable. The replacement must read `REVIEW_CONTEXT.md` and all prior round records before reviewing.
- Keep reviewer lenses stable so each reviewer builds short-term memory in its domain without losing independence from the other two.
- Do not delegate environment setup or final test execution to reviewers. The main agent owns preflight and supplies verified results.

## Round Workflow

1. Create or append `_hub/plans/<id>/verify/REVIEW_LOOP.md` and `REVIEW_CONTEXT.md`.
2. On the first round, spawn exactly three independent reviewer subagents. On later rounds, reuse those same three.
3. Give each reviewer the same feature context and diff, but assign a different lens:
   - Reviewer A: requirements, ordering, domain correctness, acceptance criteria.
   - Reviewer B: regression, concurrency, persistence, retry/idempotency, integration behavior.
   - Reviewer C: security, operations, observability, failure handling, data safety.
4. Require reviewers to be read-only. They must not edit files. Require them to read `REVIEW_CONTEXT.md` before every round.
5. Collect findings from all reviewers.
6. Main agent adjudicates every finding:
   - `ACCEPT_CURRENT_FEATURE`: caused by this feature or blocks this feature's acceptance; fix it.
   - `DEFER_OUT_OF_SCOPE`: real issue, not caused by this feature, and not severe; record only.
   - `ESCALATE_OUT_OF_SCOPE_SEVERE`: not caused by this feature but severe enough to endanger production, funds, security, or data integrity; stop broad fixing and ask the user how to handle it.
   - `REJECT_FALSE_POSITIVE`: not reproducible, contradicts code/docs, or based on a wrong assumption; record why.
   - `DUPLICATE`: already covered by another finding; link to the primary item.
7. Modify code only for `ACCEPT_CURRENT_FEATURE` findings. Keep the patch inside the current feature's intended services and behavior.
8. Run the smallest meaningful verification for each fix, then broader service tests when risk warrants it.
9. Append the round record to `REVIEW_LOOP.md`, then update `REVIEW_CONTEXT.md` with durable facts and newly confirmed environment/test constraints. Do not copy transient speculation into shared memory.
10. Send a concise summary in the current conversation before starting the next round.
11. Send the same three reviewers the main-agent adjudication, changed files, test results, deferred/rejected findings, and updated `REVIEW_CONTEXT.md`; ask for a fresh full review of the updated diff.
12. Start the next round unless the stop condition is met or the user interrupts.

## Reviewer Prompt Template

```text
You are one of three independent reviewers for PlanX feature <id>.

Read the feature plan under:
- G:\work\multi-feature\_hub\plans\<id>\

Read shared review memory before every round:
- G:\work\multi-feature\_hub\plans\<id>\verify\REVIEW_CONTEXT.md

Review the changed code under:
- G:\work\multi-feature\features\<id>\

Your lens: <requirements|regression-concurrency|security-ops>.

Rules:
- Read the plan docs and inspect the feature diff before judging.
- Do not edit files.
- Do not rely on other reviewers.
- Focus on issues introduced by or relevant to this feature.
- You may report out-of-scope issues, but mark them clearly.
- Avoid speculative rewrites and broad refactors.
- Do not reopen an adjudicated finding unless new file/line evidence contradicts the recorded decision.
- Separate production defects from mock/test-harness defects and environment/setup failures.

Return findings in this format:

## Findings

### <short title>
- Severity: P0/P1/P2/P3
- Scope: current-feature / out-of-scope / unclear
- Evidence: file path, line, behavior, or plan requirement
- Why it matters:
- Suggested fix:
- Suggested verification:

If there are no findings, say "No findings requiring code changes."
```

## Test Preflight

Before broad tests or system matrices, the main agent must:

1. Read the project testing skill and `REVIEW_CONTEXT.md`.
2. Verify the exact Python executable, working directory, local service ports, database host/port/name, and opt-in test switches.
3. Use a dedicated loopback test database; never let a collected test or dotenv file silently choose a shared/remote database.
4. Run one focused database test as a preflight before a long full suite.
5. Record environment/setup failures separately from production findings. Fix test infrastructure when it is current-feature code; otherwise fix the invocation or record the prerequisite.

## Main-Agent Scope Rules

- Treat the plan docs as the feature boundary. Do not expand the feature because a reviewer noticed unrelated debt.
- Fix current-feature bugs even when they require touching multiple affected services already in the feature scope.
- Do not fix out-of-scope non-severe issues during the loop. Record them with rationale.
- For out-of-scope severe issues, stop and ask the user before changing code.
- Do not accept "nice to have", style-only, or speculative architecture feedback as a code-changing issue.
- Do not keep looping merely because reviewers can find more cleanup. The loop is for correctness, safety, regression, and acceptance risk.
- If the same rejected or deferred issue repeats in later rounds, reference the previous adjudication instead of re-litigating it.

## Round Record Format

Append one section per round to `_hub/plans/<id>/verify/REVIEW_LOOP.md`:

```md
## Round <n> - <YYYY-MM-DD HH:mm>

### Inputs
- Feature:
- Services reviewed:
- Diff range:
- Plan docs read:

### Reviewer Findings
- Reviewer A:
- Reviewer B:
- Reviewer C:

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |

### Code Changes
- Changed files:
- Summary:

### Verification
- Commands run:
- Result:

### Deferred / Rejected
- Deferred:
- Rejected:
- Escalated:

### Next Step
- Continue to round <n+1> / Stop: no unresolved P0/P1/P2 issues / Stop: user decision required
```

## Stop Condition

Stop the loop after documenting and summarizing a round only when the main agent determines that there are no unresolved P0/P1/P2 issues.

Unresolved P0/P1/P2 issues include:

- accepted current-feature P0/P1/P2 findings that have not been fixed and verified;
- out-of-scope severe P0/P1/P2 findings that require user decision;
- unclear P0/P1/P2 findings where the evidence has not yet been adjudicated.

P3 findings do not block loop termination. Record them as accepted, deferred, rejected, duplicate, or already fixed, but do not continue the loop solely because a P3 remains.

Do not stop only because tests are green if reviewers found unresolved P0/P1/P2 issues. Do not continue only because reviewers found P3 or non-severe out-of-scope work.

## Per-Round Conversation Summary

After each round, tell the user:

- how many findings each reviewer raised;
- which findings were accepted, deferred, rejected, duplicated, or escalated;
- which files changed;
- which verification commands ran and their results;
- whether the loop will continue or stop, and why, using the no-unresolved-P0/P1/P2 stop condition.

Keep the summary short enough for the user to interrupt if the review loop is drifting.
