# Cheng Acceptance Tests 轻量化计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 把 `G:\work\multi-feature_cheng\cheng-acceptance-tests` 从旧项目 staking/web3 验收套，改造成当前漏洞平台部侧协议验收套骨架。

**Architecture:** 保留 pytest、suite、report、HTTP client 的轻量骨架；删除旧 staking、web3、actor、MySQL/Redis 强依赖；新增 `ministry` domain 的 smoke/blackbox/integration 标记体系。默认套件必须能在无 PG/Redis、无 web3、本地后端可选的情况下收集并运行。

**Tech Stack:** Python 3.11, pytest, requests, pyyaml。不得引入 web3/eth-account/pymysql/redis 作为必需依赖。

---

## 写入范围

只能修改或删除：

- `G:\work\multi-feature_cheng\cheng-acceptance-tests\**`

不能修改：

- `G:\work\multi-feature_cheng\features\**`
- `G:\work\multi-feature_cheng\ministry-mock-suite\**`
- `G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\**`

## 接口范围

验收测试只围绕以下 URL 建骨架：

- `POST /api/ministry/receive`
- `POST /api/ministry/file`

以下 outbound 触发入口只保留为后续扩展说明，不在本计划里写强依赖测试：

- `POST /api/ministry/register/security-device`
- `POST /api/ministry/register/platform`
- `POST /api/ministry/register/all`
- `POST /api/ministry/upload/product-vul`
- `POST /api/ministry/upload/pwd-dict`
- `POST /api/ministry/statistics/command`

## 任务

### Task 1: 清理旧项目内容

**Files:**

- Delete: `framework/actors`
- Delete: `framework/ops/staking`
- Delete: `framework/journeys/staking`
- Delete: `framework/invariants/staking.py`
- Delete: `framework/invariants/staking_db.py`
- Delete: `framework/clients/evmrpc.py`
- Delete: `framework/clients/mysql.py`
- Delete: `framework/clients/staking_db.py`
- Delete: `tests/smoke/staking`
- Delete: `tests/blackbox/staking`
- Delete: `tests/whitebox/staking`
- Delete: `tests/scenario/staking`
- Delete: `tests/common/staking`
- Delete: `.pytest_cache`
- Delete: all `__pycache__` directories under this test suite
- Delete: old `reports/*`

- [ ] **Step 1: Verify root before deleting**

Run:

```powershell
$root = Resolve-Path "G:\work\multi-feature_cheng\cheng-acceptance-tests"
if ($root.Path -ne "G:\work\multi-feature_cheng\cheng-acceptance-tests") { throw "bad root: $root" }
```

Expected: no output and no exception.

- [ ] **Step 2: Delete only old project artifacts**

Run with explicit paths under `$root`; do not use wildcard paths outside this directory.

- [ ] **Step 3: Confirm no staking/web3 leftovers**

Run:

```powershell
rg -n "staking|web3|eth-account|EvmRpc|ActorPool|pymysql|redis|bsc|chainId" "G:\work\multi-feature_cheng\cheng-acceptance-tests"
```

Expected: no matches except intentionally documented historical note if retained in a changelog. Prefer no matches.

### Task 2: Rewrite package metadata and suites

**Files:**

- Modify: `pyproject.toml`
- Modify: `suites.yaml`
- Modify: `README.md`

- [ ] **Step 1: Update dependencies**

`pyproject.toml` must have only these required dependencies:

```toml
dependencies = [
    "pytest",
    "pyyaml",
    "requests",
]
```

Add pytest markers:

```toml
"requires_pg: 需要 PostgreSQL，本地默认跳过",
"integration: 需要真实后端或真实外部依赖，默认套件不跑",
```

- [ ] **Step 2: Update suites**

`suites.yaml` must include:

```yaml
suites:
  smoke:
    desc: 本地冒烟，默认无 PG/Redis 可跑
    select: "smoke and not integration and not requires_pg"
  contract:
    desc: 部侧协议契约测试，无 PG/Redis 可跑
    select: "contract and not integration and not requires_pg"
  feature:
    desc: 指定 feature 的验收测试
    select: "smoke or feature_{feature}"
    requires: [feature]
  integration:
    desc: 需要真实后端/PG/Redis 的集成测试
    select: "integration and not manual"
  full:
    desc: 全量自动测试，不含 manual
    select: "not manual"
```

- [ ] **Step 3: Rewrite README**

README 说明当前测试套用于漏洞平台部侧协议验收，默认不需要 PG/Redis，运行方式：

```powershell
python tools/run.py --suite smoke --env local
python tools/run.py --suite contract --env local
python -m pytest --collect-only
```

### Task 3: Simplify config and pytest wiring

**Files:**

- Modify: `configs/envs.yaml`
- Modify: `configs/env.local.example.yaml`
- Modify: `tests/conftest.py`
- Modify: `framework/config.py`
- Modify: `framework/clients/http.py`

- [ ] **Step 1: Config shape**

`configs/envs.yaml` must define `local` with:

```yaml
common:
  defaults:
    timeout_seconds: 10

envs:
  local:
    backend:
      base_url: "http://127.0.0.1:8000"
    mock:
      base_url: "http://127.0.0.1:18080"
```

- [ ] **Step 2: conftest must not import old actor/web3/db modules**

`tests/conftest.py` should only provide:

- directory-derived markers
- report generation
- `env`
- `backend_client`
- `mock_client`
- `evidence`
- skip rule for `requires_pg` unless `CHENG_ACCEPT_RUN_PG=1`
- skip rule for `integration` unless `CHENG_ACCEPT_RUN_INTEGRATION=1`

- [ ] **Step 3: HTTP client**

Keep a small requests client with `get/post/request`, JSON decode helper, and no PlanX envelope assumptions.

### Task 4: Add ministry test skeleton

**Files:**

- Create: `tests/common/ministry/cases.py`
- Create: `tests/smoke/ministry/test_entrypoints.py`
- Create: `tests/blackbox/ministry/test_receive_contract.py`
- Create: `tests/blackbox/ministry/test_file_contract.py`
- Create: `tests/whitebox/ministry/test_pg_placeholders.py`

- [ ] **Step 1: Common cases**

Create case metadata for:

- `policy_302`
- `test_data_307_tst_type_1`
- `device_cmd_309`
- `platform_event_303`
- `unknown_subtype_399`

These can be plain dicts without crypto implementation.

- [ ] **Step 2: Smoke tests**

Smoke tests should only verify test framework config and client construction. They must not fail if backend is not running.

- [ ] **Step 3: Contract placeholders**

Blackbox tests may be marked `integration` if they need a real backend. Contract shape tests that validate fixture fields should run locally without backend.

- [ ] **Step 4: PG placeholders**

Whitebox tests must be marked `requires_pg` and skipped by default.

### Task 5: Run and self-review

- [ ] **Step 1: Collect tests**

Run:

```powershell
python -m pytest --collect-only
```

Expected: collection succeeds.

- [ ] **Step 2: Run smoke**

Run:

```powershell
python tools/run.py --suite smoke --env local
```

Expected: pass or clean skip; no import errors for web3, pymysql, redis, actor, staking.

- [ ] **Step 3: Review**

Check:

- No old staking/web3 dependencies remain.
- Default suite does not require PG/Redis.
- Reports still generate under `reports/<timestamp>`.
- No files outside `cheng-acceptance-tests` changed.
