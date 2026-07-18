# Ministry Full Interface Review Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 审计部侧协议接口1-33及对应前后端业务API，修复经复现确认的缺陷，补齐Mock、Acceptance和本地系统证据，直至review loop无新增或未解决P0/P1/P2。

**Architecture:** 以`INTERFACE_MATRIX.md`作为纵向唯一清单，以认证、统一入口、工单任务、文件OSS、测试数据、注册设备、统计上报七类共享链路做横向交叉审计。三名固定reviewer只读提出问题，主agent裁定并按TDD修复，所有运行结果写入本目录，不覆盖旧批次资料。

**Tech Stack:** FastAPI、SQLAlchemy/SQLModel、PostgreSQL、SM2/SM4、pytest、Ruff、PowerShell、cheng-mock-suite、cheng-acceptance-tests。

---

## 固定路径与基线

- 控制资料：`D:/work/multi-feature_cheng`
- Backend：`D:/work/multi-feature_cheng/features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend`
- Mock：`D:/work/multi-feature_cheng/features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite`
- Acceptance：`D:/work/multi-feature_cheng/features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests`
- Python：`D:/work/multi-feature_cheng/features/zheng-protocol-interfaces-5-8-15-24-29-32/.venv/Scripts/python.exe`
- 分支：`codex/20260718/zheng-ministry-full-interface-review`
- Backend基线：`7e705fa`
- Mock基线：`3e6494b`
- Acceptance基线：`b7a577d`
- 本地PG：`127.0.0.1:5432`，仅使用`codex_*`数据库。

### Task 1: 建立接口与实现覆盖矩阵

**Files:**
- Modify: `INTERFACE_MATRIX.md`
- Modify: `REVIEW_CONTEXT.md`

- [x] **Step 1: 校对协议接口1-33的名称、方向和路由身份**

Run:

```powershell
rg -n "^### 接口[0-9]+" "_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md"
```

Expected: 接口1至33各出现一次，不缺号、不重号。

- [x] **Step 2: 为每个接口定位生产入口、handler、service、schema、model和SQL**

Run from `vul`:

```powershell
rg -n "接口 ?([1-9]|[12][0-9]|3[0-3])|orderSubType|dataSubType|tstType" backend/app backend/sql -g "*.py" -g "*.sql"
```

Expected: 每行矩阵填入实际文件或明确记录“协议接口不需要该层”。

- [x] **Step 3: 为每个接口定位前后端业务API**

检查`backend/app/api`和`backend/app/api/router.py`。仅记录浏览器调用的读取、详情、编辑、保存、上报和辅助API；部侧统一入口、文件通道和`UPSTREAM_*`不得混入前端URL。

- [x] **Step 4: 为每个接口定位Mock、Acceptance和系统场景**

Run:

```powershell
rg -n "interface.?([1-9]|[12][0-9]|3[0-3])|接口 ?([1-9]|[12][0-9]|3[0-3])" tests fixtures tools -g "*.py" -g "*.json" -g "*.md"
```

Expected: 矩阵不以测试数量冒充业务闭环；缺口明确标为`coverage_gap`。

- [x] **Step 5: 提交矩阵基线**

```powershell
git add _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/supplements/ministry-full-interface-review-20260718
git commit -m "docs(ministry): establish full interface review matrix"
```

### Task 2: 恢复并固化测试环境

**Files:**
- Modify: `REVIEW_CONTEXT.md`
- Modify: `EVIDENCE.md`

- [x] **Step 1: 检查Python、PG端口和数据库身份**

```powershell
Test-Path "features/zheng-protocol-interfaces-5-8-15-24-29-32/.venv/Scripts/python.exe"
Test-NetConnection 127.0.0.1 -Port 5432
```

Expected: Python存在，PG端口可达。若Docker未运行，先启动既有本地PG服务，不修改生产代码规避环境错误。

- [x] **Step 2: 运行一个PG聚焦用例**

```powershell
& "_hub/scripts/run-feature-backend-pytest.ps1" `
  -FeatureId "zheng-protocol-interfaces-5-8-15-24-29-32" `
  -Database "codex_zheng_full_review" `
  -Port 5432 `
  -- tests/test_additional_ministry_test_data_pg.py::test_local_pg_for_update_skip_locked_claims_distinct_rows -q
```

Expected: `1 passed`。端口、SSL、dotenv或数据库guard错误记录为环境问题，不记为生产缺陷。

- [x] **Step 3: 固化运行环境事实**

在`REVIEW_CONTEXT.md`记录Python路径、PG服务启动方式、数据库、环境变量覆盖、密钥profile和进程清理约束。

### Task 3: 启动固定三人Review Loop

**Files:**
- Modify: `REVIEW_CONTEXT.md`
- Modify: `REVIEW_LOOP.md`
- Modify: `INTERFACE_MATRIX.md`

- [x] **Step 1: 创建三名固定只读reviewer**

Reviewer A检查协议与业务；Reviewer B检查事务、并发、幂等和回归；Reviewer C检查安全、运维、测试Oracle和证据。三人每轮先读本目录全部资料，agent ID写入`REVIEW_CONTEXT.md`。

- [x] **Step 2: 第一轮同时审查接口1-33和共享链路**

要求每项发现提供等级、范围、文件行、违反的协议或不变量、最小复现和建议验证。reviewer不得编辑文件。

- [x] **Step 3: 主agent逐项裁定**

使用`ACCEPT_CURRENT_FEATURE`、`DEFER_OUT_OF_SCOPE`、`ESCALATE_OUT_OF_SCOPE_SEVERE`、`REJECT_FALSE_POSITIVE`、`DUPLICATE`。没有代码和协议证据的推测不得触发修改。

- [x] **Step 4: 记录本轮并共享记忆**

按feature-review-loop格式写入`REVIEW_LOOP.md`，只把稳定环境事实、协议裁定和已验证根因写入`REVIEW_CONTEXT.md`。

### Task 4: 按TDD修复确认问题

**Files:**
- Modify only files identified by accepted findings in `vul/backend`, `cheng-mock-suite`, or `cheng-acceptance-tests`
- Modify: `REVIEW_LOOP.md`
- Modify: `INTERFACE_MATRIX.md`

- [x] **Step 1: 为每项接受的P0/P1/P2建立最小失败测试**

Expected: 修复前失败原因必须直接对应review发现；环境、夹具和测试Oracle错误分别归类。

- [x] **Step 2: 实施最小修复**

遵守`cheng-backend-conventions`：协议数字集中定义、f-string、中文注释、无U16可读字符串、北京时间无时区落库规则。

- [x] **Step 3: 运行聚焦绿灯和相关模块回归**

Expected: 新测试通过，相关接口正例、负例、幂等和数据库状态同时通过。

- [x] **Step 4: 检查改动卫生**

```powershell
$changed = @(git diff --name-only 7e705fa...HEAD -- "*.py")
if ($changed.Count) { rg -n "TODO|FIXME|\\u[0-9a-fA-F]{4}|\.format\(|%s" $changed }
git diff --check
```

Expected: 无新增TODO/FIXME、U16可读文本和旧字符串格式化；协议数字不散落在调用点。

### Task 5: 补齐Mock和Acceptance全量覆盖

**Files:**
- Modify: `cheng-mock-suite/fixtures/**`
- Modify: `cheng-mock-suite/tests/**`
- Modify: `cheng-acceptance-tests/tests/**`
- Modify: `INTERFACE_MATRIX.md`

- [x] **Step 1: 每个适用接口至少有一个协议正例**

接口1/2单独覆盖非加密认证；接口3-32覆盖加密业务报文；接口33覆盖multipart文件分片。

- [x] **Step 2: 每个路由族至少覆盖必填缺失、路由不一致、非法枚举和签名/加密负例**

Expected: Oracle独立表达协议规则，不调用生产校验函数制造循环证明。

- [x] **Step 3: 为有业务落库的接口增加状态断言**

Expected: 不以`statusCode=0`替代工单、任务、文件、统计、设备和日志的数据库闭环。

- [x] **Step 4: 跑Mock与Acceptance全量**

```powershell
& "features/zheng-protocol-interfaces-5-8-15-24-29-32/.venv/Scripts/python.exe" -m pytest tests -q
```

分别从Mock和Acceptance工作目录运行，记录通过、跳过、耗时和外部前置条件。

### Task 6: 运行真实本地系统矩阵

**Files:**
- Create/Modify: `report/requests/**`
- Create/Modify: `report/responses/**`
- Create/Modify: `report/run-results.md`
- Modify: `EVIDENCE.md`
- Modify: `INTERFACE_MATRIX.md`

- [x] **Step 1: 启动managed backend、mock和专用PG**

必须使用动态loopback端口、临时或明确profile密钥、`codex_*`数据库、排他锁和finally清理；停止失败保留现场。

- [x] **Step 2: 执行接口1-33适用场景**

每个场景保存原始输入、外层信封、解密业务报文、响应、HTTP记录和数据库观察；认证头、Cookie、accessToken及SM2/SM4密钥不得进入证据。

- [x] **Step 3: 校验共享链路负例**

覆盖未知路由、外内层路由不一致、重复报文、并发claim、失租、部分文件、损坏压缩包、超限、失败恢复和对账。

- [x] **Step 4: 记录fresh run ID**

旧批次run只能作为历史对照，不得作为本轮最终结论。

### Task 7: 三仓全量回归与最终Review Loop

**Files:**
- Modify: `REVIEW_LOOP.md`
- Modify: `REVIEW_CONTEXT.md`
- Modify: `EVIDENCE.md`

- [x] **Step 1: Backend全量**

```powershell
& "_hub/scripts/run-feature-backend-pytest.ps1" `
  -FeatureId "zheng-protocol-interfaces-5-8-15-24-29-32" `
  -Database "codex_zheng_full_review" `
  -Port 5432 `
  -- tests -q
```

- [x] **Step 2: Mock、Acceptance全量和Ruff**

记录精确命令、退出码、通过、失败、跳过、警告和耗时。

- [ ] **Step 3: 复用同一三名reviewer继续完整审查**

每轮向三人发送裁定、改动、测试结果和更新后的共享记忆。不得因测试变绿直接停止。

- [ ] **Step 4: 满足停止条件**

只有最新完整一轮无新增或未解决P0/P1/P2才停止。P3逐项裁定并记录。

### Task 8: 生成独立交付件

**Files:**
- Create/Modify: `report/REPORT.md`
- Create/Modify: `report/OPS_INTERFACE_GUIDE.md`
- Create/Modify: `report/FRONTEND_BUSINESS_API.md`
- Create/Modify: `report/run-results.md`
- Create/Modify: `report/docs/**`
- Modify: `EVIDENCE.md`

- [x] **Step 1: 生成含简说和详细解释的全量报告**

接口1-33逐项链接协议、请求、响应、系统观察、测试命令和结论。

- [x] **Step 2: 分离部侧与前后端文档**

`OPS_INTERFACE_GUIDE.md`包含部侧入口和出站配置；`FRONTEND_BUSINESS_API.md`只包含浏览器业务API，并标记新增、复用和复用调整。

- [ ] **Step 3: 验证资料**

检查本地链接、锚点、旧run、旧分支、TODO、U16、缓存文件和过度承诺。用户已明确不生成ZIP。

- [ ] **Step 4: 最终提交**

各仓分别提交自己的代码或测试；控制仓提交本目录全部资料。提交信息明确区分生产修复、Mock、Acceptance和证据。
