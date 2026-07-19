# VUL Full Repository Review Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `feature-review-loop` with three stable reviewers. Apply `superpowers:systematic-debugging` and `superpowers:test-driven-development` before changing behavior.

**Goal:** 对当前分支的 VUL 后端、前端、SQL、配置和运行链路做全量审查，修复并验证所有已确认的 P0/P1/P2 问题，直到最新完整一轮无新增或未解决 P0/P1/P2。

**Architecture:** 审查不以历史 feature diff 或部侧接口号为边界，而以全库架构域和跨域不变量为主线。三名固定 reviewer 分别检查业务/API、事务/并发/持久化、安全/运维/前端边界；主代理负责环境预检、复现、裁定、TDD 修复、全量测试和证据落盘。

**Tech Stack:** Python 3.11、FastAPI、SQLAlchemy/SQLModel、PostgreSQL、Redis、HTTPX、GMSSL、Vue 3、Vue Router、Vuex、Axios、Element Plus、Vite、pytest、Ruff。

---

## 1. 固定范围

### 被审主体

- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/app/`
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/sql/`
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/tests/`
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/app/tests/`
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/frontend/src/`
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/frontend/vite.config.js`
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/frontend/.env.production`
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/frontend/.env.development`

### 配套工程

- `cheng-mock-suite`：只在外部协议、故障注入或独立 oracle 不足时补充。
- `cheng-acceptance-tests`：只在黑盒 API、浏览器业务链或真实 HTTP/PG 闭环不足时补充。

### 不做的事

- 不把风格偏好、纯命名或大规模重构列为阻断问题。
- 不修改真实测试环境或生产数据库，不依赖 VPN 或共享 `.env.dev` 完成本地证明。
- 不把旧部侧 review 的绿色结论当作本轮全库结论；旧证据只用于避免重复踩环境坑。
- 不为未复现的推测性问题修改代码。
- P3 必须记录和裁定，但不单独驱动 review loop 继续。

## 2. 审查域矩阵

| 域 | 核心对象 | 必查不变量 |
| --- | --- | --- |
| 启动与配置 | `main.py`、`config.py`、logging、scheduler、环境文件 | 生产缺失秘密时失败关闭；启动/停止无泄漏；开发配置不污染测试与生产 |
| 认证与授权 | JWT middleware、SSO、登录、依赖、菜单/权限 | 未认证不能进入业务；对象和动作权限不能绕过；token 生命周期一致 |
| API 合同 | 全部 FastAPI router/schema | 请求校验、HTTP 状态、错误体、分页、兼容路径和 OpenAPI 一致 |
| 漏洞与资产 | 产品/系统漏洞、资产、VPT、枚举 | CRUD、关联、状态流转、批量导入导出和删除约束保持业务一致 |
| 检测任务与工具 | detection task/tool、任务命令、字典 | 状态机、并发命令、关联锁、失败恢复和幂等正确 |
| 工单与上报 | work order、task、statistics、device、test data | 编辑/发送/回执/重试/对账不丢证据、不重复投影 |
| 文件与 OSS | upload/download、分片、归档、解压 | 路径、大小、数量、内存、临时文件、取消和部分失败安全 |
| 数据库与 SQL | models、service transactions、`vul.sql`、ops SQL | schema 与模型一致；事务边界、行锁、唯一约束、时间语义和升级脚本可重复执行 |
| 异步与外部依赖 | Redis、HTTPX、worker、scheduler、第三方服务 | 不阻塞事件循环；租约/CAS/重试有界；失败分类和资源释放可靠 |
| 密码与日志 | SM2/SM4、JWT、审计、异常日志 | 密钥不硬编码或泄漏；业务证据可追踪；认证头与秘密不进入日志 |
| 前端基础链路 | router、store、request、storage、env | 路由守卫、401/403、baseURL、token 清理和菜单恢复一致 |
| 前端业务页面 | 全部 `views/` 与 components | 请求参数和后端合同一致；危险 HTML、下载上传、状态展示和错误处理安全 |
| 测试真实性 | Backend、Mock、Acceptance | 测试不自证实现；PG/HTTP/文件/故障路径有独立 oracle；runner 失败关闭 |

## 3. 严重度与裁定

- **P0**：可直接造成大范围数据破坏、认证完全绕过、密钥泄漏、任意代码执行或服务不可恢复。
- **P1**：主要业务不可用、数据状态错误、重复执行、权限越权、回执/证据错误或高概率资源耗尽。
- **P2**：特定条件下的业务错误、恢复失败、合同偏差、并发竞态、部署/测试证据不可信。
- **P3**：可维护性、非阻断测试精度、低影响边缘问题。

每项发现必须包含文件和行、触发条件、违反的不变量、影响、最小复现、裁定和验证。主代理只修改 `ACCEPT_CURRENT_FEATURE`；无法复现则 `REJECT_FALSE_POSITIVE`；重复项标记 `DUPLICATE`。

## 4. 执行任务

### Task 1: 建立独立审查资料与基线

**Files:**
- Create: `supplements/vul-full-review-20260719/REVIEW_CONTEXT.md`
- Create: `supplements/vul-full-review-20260719/REVIEW_LOOP.md`
- Create: `supplements/vul-full-review-20260719/EVIDENCE.md`
- Create: `supplements/vul-full-review-20260719/REVIEW_MATRIX.md`

- [x] 记录三个工程当前分支和起点提交。
- [x] 记录 Python、PG、Redis、前端 Node 入口和安全软件干扰事实。
- [x] 把旧部侧证据与本轮 fresh 证据分开。

### Task 2: Fresh 基线验证

- [x] 从 `vul/backend` 运行单个本地 PG 预检：

```powershell
& "_hub/scripts/run-feature-backend-pytest.ps1" `
  -FeatureId "zheng-protocol-interfaces-5-8-15-24-29-32" `
  -Database "codex_vul_full_review" `
  -Port 5432 `
  -- tests/test_task_association_state_pg.py -q
```

- [x] PG 预检通过后运行 Backend 全量：

```powershell
& "_hub/scripts/run-feature-backend-pytest.ps1" `
  -FeatureId "zheng-protocol-interfaces-5-8-15-24-29-32" `
  -Database "codex_vul_full_review" `
  -Port 5432 `
  -- tests app/tests -q
```

- [x] 从 `vul/frontend` 执行 `npm ci` 和 `npm run build`，记录依赖安装和构建结果。
- [x] 运行 Backend Ruff、三个工程 `git diff --check`，把环境失败与产品失败分开记录。

### Task 3: 第一轮全库并行审查

- [x] 固定 Reviewer A：业务、API 合同、前后端一致性。
- [x] 固定 Reviewer B：事务、并发、持久化、状态机、异步和外部依赖。
- [x] 固定 Reviewer C：认证授权、安全、密码、文件、运维、日志和测试真实性。
- [x] 三人都必须读取本目录全部资料，并审查整个当前树，不只看 `HEAD^..HEAD`。
- [x] 主代理同步完成静态危险模式扫描和路由/模型/SQL 交叉矩阵。

### Task 4: 发现复现、裁定与修复

- [ ] 对每项 P0/P1/P2 先定位数据流和根因，再编写最小失败测试。
- [ ] 确认测试以预期原因失败后，实施最小修复。
- [ ] 运行聚焦测试；涉及共享状态、权限、文件或模型时扩大到相关测试族。
- [ ] 需要独立对端或黑盒证明时补充 Mock/Acceptance，不以测试 helper 复刻生产实现。
- [ ] 在 `REVIEW_LOOP.md` 记录问题、等级、裁定、改动文件和测试证据。

### Task 5: Fresh 全量与真实运行验证

- [ ] 每轮修复后运行受影响测试族；重大共享改动后运行 Backend 全量。
- [ ] 前端改动后重新执行 `npm run build`；新增可测试逻辑时补最小自动化测试基础，不以人工点击替代可自动证明的合同。
- [ ] 涉及 PG、Redis、HTTP、文件或 worker 的问题必须在专用本地环境验证真实边界。
- [ ] 需要系统矩阵时使用自管 runner，并验证退出后无端口、进程、数据库 ownership 或临时目录残留。

### Task 6: 稳定 Reviewer 循环

- [ ] 把每轮裁定、改动和验证结果发送给同一 Reviewer A/B/C。
- [ ] reviewer 必须重新读取更新后的代码和共享记忆，不能只复核上轮局部补丁。
- [ ] 最新完整一轮仍有新增或未解决 P0/P1/P2 时继续。
- [ ] 只有三名 reviewer 的最新结论和主代理裁定均无未解决 P0/P1/P2 时停止。

### Task 7: 最终交付

- [ ] 更新 `EVIDENCE.md`、`REVIEW_MATRIX.md` 和最终问题分级汇总。
- [ ] 写明执行过的精确命令、通过/失败/skip 数量、环境与线上联调边界。
- [ ] 确认生产、Mock、Acceptance 和资料差异无 TODO、临时兼容分支、秘密或测试产物污染。
- [ ] 不生成 ZIP；由用户按需人工打包。

## 5. Stop Condition

最新完整一轮同时满足：

1. 三名固定 reviewer 均无新增或未解决 P0/P1/P2；
2. 主代理对所有 P0/P1/P2 完成复现、裁定、修复或明确拒绝；
3. 已接受问题的聚焦测试通过；
4. Backend 全量、Frontend build 与受影响 Mock/Acceptance 套件通过；
5. 环境失败、skip 和真实外部依赖边界被如实记录，不被表述为产品通过。
