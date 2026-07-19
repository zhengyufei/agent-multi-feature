# VUL Full Repository Review Evidence

## 当前状态

- 结论：PASS。Round 24 三位固定审查员均无新增或未解决 P0/P1/P2，已满足 review-loop stop condition。
- Fresh 基线：已执行。
- Review loop：Round 24 收敛停止。

## 最终验证

| 层次 | 结果 |
| --- | --- |
| 固定 Reviewer A/B/C Round 24 | 三人均 `P0=0, P1=0, P2=0, P3=0`（不重复已裁决延期项） |
| Backend `tests` 最终树 | `1824 passed, 14 skipped, 3 warnings` |
| Backend `app/tests` 最终树 | `400 passed, 3 warnings` |
| Frontend production build | PASS，`1918 modules transformed` |
| 本轮改动 Python Ruff E9/F/I | 80 个 Python 文件，PASS |
| `git diff --check` | PASS |

## 已知非阻塞事项

- P3：接口31恢复/对账冲突提示尚未统一消费平铺错误并刷新页面；后端会正确拒绝，不影响数据安全。
- P3：启动中途失败时已启动组件未显式逆序回收；主要影响同进程重试、测试宿主或嵌入运行。
- 历史质量债：全仓 Ruff E9/F/I 仍有 106 条基线告警（以导入排序、未使用导入为主，并包含旧版 `gmssl/main2.py` 未定义符号）；本轮改动文件无新增告警，未将历史批量格式化混入本次修复。
- 外部行动：历史中曾出现的协议私钥仍需项目组轮换，并按批准流程处理 Git 历史；当前树已删除，不等于历史凭据自动失效。

## 固定起点

| 工程 | Commit |
| --- | --- |
| `vul` | `f3c38871c8a740b231f0e09190d47a7ac6dc313c` |
| `cheng-mock-suite` | `53ad48cdebd3a5af6b942b0af7e3cc6a61ba8827` |
| `cheng-acceptance-tests` | `dfbf13e75a4dc2bbd6a28fc078324b9c4291d04c` |

## Fresh Test Results

本节只记录 2026-07-19 开始的 VUL 全库审查运行，不引用上一轮部侧报告作为通过结果。

| 层次 | 命令 | 结果 |
| --- | --- | --- |
| Backend PG preflight | `run-feature-backend-pytest.ps1 ... codex_vul_full_review ... test_task_association_state_pg.py -q` | `4 passed`，2 条第三方弃用告警，32.01s |
| Backend full（Round 1 最终） | `run-feature-backend-pytest.ps1 ... codex_vul_full_review ... app/tests tests -q --tb=short` | `1957 passed, 14 skipped`，无失败 |
| Monitor isolation focused | 同一 runner + `test_save_monitor_data.py -q` | `12 passed` |
| Product vulnerability import family | 同一 runner + import/validate/template 三文件 | `26 passed` |
| Round 2 accepted findings focused | DB guard、安全/文件、接口14回调、产品导入、前端合同 | `236 passed, 1 skipped` |
| Frontend install | `npm ci` | 待执行 |
| Frontend install | `npm ci` | 依赖目录存在，锁文件一致；后续 build 成功 |
| Frontend build | `npm run build` | PASS，Vite 生产构建完成；存在既有大 chunk 告警 |
| Backend Ruff | `.venv/Scripts/python.exe -m ruff check app tests` | FAIL：全树历史 lint 债务；本轮按变更文件增量检查 |
| Mock/Acceptance | 仅在本轮变更触及时运行并记录 | 待定 |

## Review Verdict

- Round 17：1 P1、2 P2 和 1 P3 已完成代码/资料修复；历史密钥轮换继续作为外部 P0 行动。
- Round 18：固定 A/B/C 复审待执行。
- Stop condition：尚未重新评估。

## 环境事件

- 首次 PG 预检出现 4 个夹具错误：目标库 `codex_vul_full_review` 尚未创建，连接表现为 `WinError 64` / `ConnectionDoesNotExistError`。
- 在本机 `127.0.0.1:54321` 创建独立 `codex_vul_full_review` 后，同一命令 `4/4` 通过；该事件定性为测试环境前置条件，不计入产品缺陷。

## Round 1 Security Batch 1

| Check | Result |
| --- | --- |
| Security TDD suite | `11 passed` |
| Existing config/auth/ministry logging regression | `71 passed` |
| Ruff on touched Python files | passed |
| `git diff --check` | passed |
| Tracked `backend/.env.dev` | removed from current tree |
| Safe environment handoff | `backend/.env.example` plus ignored `.env.<APP_ENV>.local` |

External P0 remains open: rotate every credential/private key that appeared in repository history and apply the team's approved history-cleanup procedure.

## Round 1 Focused Results

| 范围 | 结果 |
| --- | --- |
| 基线失败隔离复跑 | 3 个稳定测试缺陷、2 个共享状态干扰 |
| 修正后的加密与锁竞争测试 | `3 passed` |
| 调度与扫描器状态合同 | `15 passed` |
| 前后端部侧业务合同 | `56 passed` |
| 附件 Blob 合同 | `1 passed` |

## Round 1 Security Batch 2

| Check | Result |
| --- | --- |
| Security batch 2 TDD suite plus affected contracts | `97 passed` |
| Existing OSS upload/download/detail suite | `22 passed` |
| Scanner transport bypass scan | no `verify=False` or direct unbounded scanner request remains |
| Detection-tool response serializer scan | only centralized `model_dump(exclude={"password", "token"})` remains |
| Touched module compilation | passed |
| Touched Python Ruff (`I`, `F`) and `git diff --check` | passed |

Deferred by contract, not reported as implemented: scanner credential at-rest encryption, global admin RBAC, per-object file authorization, and moving RASA credentials out of URL query parameters. Exact migration/vendor prerequisites are recorded in `REVIEW_LOOP.md` and `REVIEW_CONTEXT.md`.

## Round 6 Verification

| Check | Result |
| --- | --- |
| Interface 33, periodic scheduler, callback/outbox, OSS, vulnerability error and frontend resource contracts | `332 passed, 11 skipped` from 343 collected tests |
| Frontend production build after Round 6 fixes | PASS; only the existing large-chunk warning remains |
| All modified and untracked Python paths | Ruff `E9/F/I` PASS |
| Accidental repository-wide Ruff auto-fix recovery | 67 out-of-scope tracked Python files restored from Git; 53 pre-existing/intentional tracked Python changes retained |

Round 6 introduced new P1/P2 findings, all accepted items have focused verification, and the stable reviewer team must perform Round 7 before the stop condition can be considered.

## Round 7 Verification

| Check | Result |
| --- | --- |
| Full backend before Round 7 changes | `2037 passed, 14 skipped`, 3 existing warnings, 292.70s |
| Round 7 new reproductions | RED confirmed, then `9 passed` |
| Callback/scheduler/interface33/vulnerability/frontend contracts | `247 passed` |
| High-risk focused rerun after commit-boundary consolidation | `138 passed` |
| Frontend production build | PASS; 1916 modules transformed |
| Targeted Ruff and whitespace validation | PASS |

Round 7 accepted all seven unique P1/P2 findings. Round 8 by the same reviewer team is required before considering the stop condition.

## Round 8 Verification（进行中）

| Check | Result |
| --- | --- |
| Changed/untracked Python Ruff `E9/F/I`（Round 8 修复前） | `71 files`, PASS |
| `git diff --check`（Round 8 修复前） | PASS |
| Frontend uncertain/reconciliation contract RED | `4 failed, 1 passed`，准确命中四项缺口 |
| Frontend uncertain/reconciliation contract GREEN | `5 passed` |
| Frontend production build after recovery UI fixes | PASS，1918 modules transformed；既有大 chunk 告警 |

三名固定 reviewer 本轮共确认 5 个 P1、4 个 P2、2 个 P3（重复项已合并）；资源边界与调度修复仍在进行，尚不能给出 PASS。

### Round 8 Final Focused Result

| Check | Result |
| --- | --- |
| Round 8 integrated backend focused suite through local PG runner | `306 passed, 2 warnings` |
| Interface33 real PostgreSQL concurrency | included, `3 passed` |
| Detection re-run real PostgreSQL concurrency | included, passed |
| Frontend resource/recovery contracts | included, all passed |
| Frontend production build | PASS，1918 modules transformed |

Round 8 accepted findings are fixed and focused evidence is green. A new full-tree Round 9 by the same A/B/C reviewers remains mandatory before the stop condition can be evaluated.

## Round 9 Verification

| Check | Result |
| --- | --- |
| Changed/untracked Python Ruff `E9/F/I` | `76 files`, PASS |
| `git diff --check` | PASS |
| Frontend production build | PASS; 1918 modules transformed |
| First full backend run | `2084 passed, 14 skipped, 1 failed`; stale test mock target identified |
| Corrected focused regression | `1 passed` |
| Full backend rerun through isolated local PG runner | `2085 passed, 14 skipped, 3 warnings` |

The three fixed reviewers found new P1/P2 issues outside the previously reviewed ministry slice. Round 9 therefore does not satisfy the stop condition; accepted items are tracked in `REVIEW_LOOP.md`.

### Round 9 Fix Verification

| Check | Result |
| --- | --- |
| A business/frontend focused suites | `187 passed, 5 skipped`; `14 passed`; `72 passed`; isolated PG `38 passed` |
| B scheduler/resource non-PG suite | `59 passed` |
| B real PostgreSQL rerun/dictionary/fencing | `3 passed` |
| C security/OSS/compensation expanded suite | `268 passed, 3 deselected` |
| Integrated A/B/C suite | `384 passed, 5 skipped, 3 warnings` |
| Frontend production build after all Round 9 fixes | PASS; 1918 modules transformed |
| Changed/untracked Python Ruff `E9/F/I` | `80 files`, PASS |
| `git diff --check` | PASS |

Round 9 fixes are green. Round 10 full-tree review is still required because Round 9 itself contained P1/P2 findings.

## Round 10 Verification（进行中）

| Check | Result |
| --- | --- |
| Full backend after Round 9 fixes | `2112 passed, 14 skipped, 2 failed`; both failures were collection-time SSO timestamps older than 300 seconds |
| Corrected SSO timing contract | `15 passed` |

All three fixed reviewers found new P1/P2 issues. Round 10 does not satisfy the stop condition; fixes and final evidence remain in progress.

### Round 10 Fix Verification

| Check | Result |
| --- | --- |
| A frontend RED/GREEN | `5 failed` -> `5 passed`; production build PASS |
| B non-PG focused | `50 passed` |
| B real PostgreSQL recovery/concurrency | `7 passed` |
| C security/scanner | `99 passed` |
| C isolated PG OSS API | `22 passed` |
| Integrated Round 10 suite | `163 passed, 3 warnings` |
| Fresh-install plus upgrade SQL executed twice | PASS; duplicate dictionary/link collapsed, unique index present |
| Changed/untracked Python Ruff `E9/F/I` | `86 files`, PASS |
| `git diff --check` | PASS |

Round 10 fixes are green. Round 11 full-tree review remains required before evaluating the stop condition.

## Round 11 Verification（进行中）

| Check | Result |
| --- | --- |
| Full backend after Round 10 fixes | `2132 passed, 14 skipped, 3 warnings` |

Round 11 reviewers found new P1/P2 issues despite the green full suite. Findings are recorded in `REVIEW_LOOP.md`; fixes remain in progress.

### Round 11 Fix Verification

| Check | Result |
| --- | --- |
| Frontend truthfulness and security logging focused suite | `139 passed, 2 warnings` |
| Persistence, scheduler and real PostgreSQL recovery suite | `62 passed, 2 warnings` |
| Remote scan restart recovery | PASS; persisted remote task ID reused, no second remote create |
| Interface102 transaction boundary | PASS; business rows and worker completed status commit together |
| Password dictionary migration | PASS; Task and DetectionTask links preserved; migration is idempotent |
| Fresh `vul.sql` plus full-review upgrade executed twice | PASS |
| Frontend production build | PASS; 1918 modules transformed |
| Changed/untracked Python Ruff `E9/F/I` | PASS |
| `git diff --check` | PASS |

Round 11 fixes are green. Round 12 by the same fixed reviewers is in progress and determines the review-loop stop condition.

## Round 12 Verification（进行中）

| Check | Result |
| --- | --- |
| Backend `tests` after Round 11 | `1751 passed, 14 skipped, 2 warnings` |
| Backend `app/tests` after Round 11 | `398 passed, 3 warnings` |
| Combined backend baseline | `2149 passed, 14 skipped` |
| Frontend production build | PASS; 1918 modules transformed |
| Round 12 scheduler RED/GREEN | 4 remote failure stages, aggregate failure and two real-PG claim sources covered |
| Scheduler/recovery/callback expanded regression | `81 passed, 2 warnings` |

Round 12 reviewers found new P1/P2 issues. Scheduler P1 fixes are green; frontend and remaining security fixes are in progress.

### Round 12 Fix Verification

| Check | Result |
| --- | --- |
| Frontend Round 12 contracts | RED `3 failed, 1 passed` -> GREEN `4 passed` |
| Expanded frontend contracts | `31 passed, 2 warnings` |
| Scheduler, real-PG multi-instance, recovery and callback | `96 passed` |
| Round 12 security sentinel tests | `6 passed` |
| Security worker expanded regression | `413 passed, 10 skipped` |
| Integrated Round 12 core | `95 passed, 2 warnings` |
| Statistics and interface307 expanded suite | `324 passed, 5 skipped, 2 warnings` |
| Frontend production build | PASS; 1918 modules transformed |
| Changed/untracked Python Ruff `E9/F/I` | PASS |
| `git diff --check` | PASS |

Round 12 fixes are green. Round 13 by the fixed reviewers is required to evaluate the stop condition.

## Round 13 Verification

| Check | Result |
| --- | --- |
| Frontend, probe and safe-error focused suite | `53 passed, 10 skipped` |
| PostgreSQL claim/release/cancel/single-flight | `4 passed` |
| Periodic terminal failure identity | PASS; first failure consumes execution 1, next run uses execution 2 |
| Full backend invocation rule | Run `tests` and `app/tests` separately; combined collection has confirmed fixture interference |

Round 13 fixes are green at focused and real-PostgreSQL level. Round 14 full-tree review and final broad verification remain required.

## Round 14 Verification

| Check | Result |
| --- | --- |
| Full backend `tests` before Round 14 fixes | `1777 passed, 14 skipped` |
| Full backend `app/tests` before Round 14 fixes | `398 passed` |
| Frontend production build | PASS; 1918 modules transformed |
| Round 14 scheduler/probe/frontend/callback focused | `68 passed` |
| Failed checkpoint restart with real PostgreSQL | `1 passed`; no remote recreation, terminal type preserved |
| Combined Round 14 focused total | `69 passed` |

Round 14 accepted findings are fixed. Round 15 by the same fixed reviewers is required to evaluate the stop condition.

## Round 15 Verification

| Check | Result |
| --- | --- |
| Scheduler, terminal rounds, cancellation and probe bounds | `50 passed` |
| Interface32 compensation with dedicated local PostgreSQL | `3 passed` |
| Safe error text token regression | `1 passed` |
| Config, logging and frontend contract bundle | `37 passed` |
| `git diff --check` | PASS |
| Full backend `tests` after Round 15 fixes | `1793 passed, 14 skipped, 2 warnings` |
| Full backend `app/tests` after Round 15 fixes | `400 passed, 3 warnings` |
| Frontend production build after Round 15 fixes | PASS; `1918 modules transformed` |

Round 15 accepted findings have focused and full-suite evidence. Round 16 fixed-reviewer results remain required for the stop condition.

## Round 16 Verification

| Check | Result |
| --- | --- |
| Scheduler and frontend business contracts | `115 passed` |
| DetectionTask and schema isolated PostgreSQL | `22 passed` |
| Asset identity constraint | PASS; same ID across `asset`/`warning_asset` accepted, same triple rejected |
| Cross-instance cancellation | PASS; persisted cancellation stops before next remote status query |
| Interface31 uncertain transport | PASS; HTTP 202, attempt projection and frontend reconcile contract covered |
| Backend `tests` | `1802 passed, 14 skipped, 2 warnings` |
| Backend `app/tests` | `400 passed, 3 warnings` |
| Frontend production build | PASS; `1918 modules transformed` |
| Changed/untracked Python Ruff `E9/F/I` | PASS |

Round 16 accepted findings have focused, full-suite, frontend-build and real-PostgreSQL evidence. Round 17 by the fixed reviewers determines whether the stop condition is met.

## Round 17 Verification

| Check | Result |
| --- | --- |
| Scheduler, interface31 and security focused contracts | `135 passed` |
| Backend `tests` | `1804 passed, 14 skipped, 2 warnings` |
| Backend `app/tests` without tracked `.env.local` | `400 passed, 3 warnings` |
| Frontend production build | PASS; `1918 modules transformed` |
| Current-tree private-key scan | PASS; no tracked private-key assignment or PEM block found |
| Tracked local test environment | Removed `backend/app/tests/.env.local` |

Current code no longer ships the discovered private key. Credential rotation and approved history cleanup remain external P0 actions because deleting the current file cannot invalidate Git history. Round 18 fixed-reviewer results remain required for the code-review stop condition.

## Round 18 Verification

| Check | Result |
| --- | --- |
| New regression RED phase | 5 failed; all failures matched the four accepted root causes |
| New regression GREEN phase | 6 passed |
| Interface31, scheduler, scanner and frontend security files | 219 passed, 2 warnings |
| Frontend production build | PASS; 1918 modules transformed |
| Changed Python Ruff E9/F/I | PASS; 74 files |
| git diff --check | PASS |

Round 18 accepted findings are fixed with focused evidence. Round 19 by the same fixed reviewers remains required for the no-new-P0/P1/P2 stop condition.
