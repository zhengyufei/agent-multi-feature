# Gate Ministry Entry Contract Next Phase Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:subagent-driven-development` 或 `superpowers:executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在另一台可用 PC 上跑通本地 PostgreSQL、空 Redis、真实 `vul` 后端和 `cheng-mock-suite`，先产出 baseline evidence，再按 evidence 修复统一入口、响应 envelope、文件入口和合同测试。

**Architecture:** `vul` 后端是被测系统，`cheng-mock-suite` 模拟部侧监管平台并记录 evidence，`cheng-acceptance-tests` 暂时不作为第一执行入口。第一阶段只观察当前后端真实行为，不改代码；第二阶段用 `contract` 模式定位协议偏差；第三阶段再按 T1-T5 修改后端并补测试。

**Tech Stack:** Python 3.11, FastAPI/SQLAlchemy backend, PostgreSQL 18 local restore, empty local Redis, pytest, `cheng-mock-suite` protocol mock, JSON Lines evidence。

---

## 当前判断

当前 feature 的下一步不是马上改后端，而是先在可用 PC 上建立真实本地联调环境，并跑出当前后端 baseline evidence。

原因：

1. `cheng-mock-suite` 的协议级部侧监管平台 mock 已完成，并能在无 PG/Redis 情况下自测通过。
2. 真实后端还没有在本地 PG/Redis 环境下跑过统一入口联调。
3. 当前后端协议入口存在已知疑点，但需要 evidence 证明偏差的具体位置，避免靠猜测重构。
4. 该 feature 是后续郑宇飞任务和考核链路的前置 gate，先建立可重复验证路径比直接改代码更重要。

## 相关资料

优先阅读：

1. `G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\NEW_PC_HANDOFF_CONTEXT.md`
2. `G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\tasks.md`
3. `G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\mock-driven-refactor-verification-plan.md`
4. `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\README.md`
5. `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\docs\protocol-ministry-platform-mock.md`
6. `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\routers\inbound.py`
7. `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\routers\outbound.py`
8. `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\dispatcher.py`
9. `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\file_services.py`
10. `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\data_transfer_service.py`

## 前置环境

另一台 PC 假定可用：

| 组件 | 建议 |
| --- | --- |
| Python | 3.11 |
| PostgreSQL | 本地恢复远端 dump，库名建议 `vul_local` |
| Redis | 空本地实例即可，不需要从远端导出 |
| 后端端口 | `8000` 或项目配置端口 |
| mock 端口 | `18080` |

PostgreSQL dump 已生成在：

```text
G:\work\multi-feature_cheng\_local\db_dumps\vul_20260704_111332\vul.full.custom.dump
```

同目录的 `README.md` 记录了导出方式和 SHA256。复制到另一台 PC 后恢复到本地新库即可。

Redis 不需要迁移数据。当前代码中 Redis 主要用于 SSO/user 缓存、导入校验缓存、大数据临时分片和门户权限缓存；对当前 `gate-ministry-entry-contract` 的统一入口联调，空 Redis 足够。

## 环境变量建议

启动后端前覆盖：

```powershell
$env:ENV_FILE = '.env.dev'
$env:DB_HOST = '127.0.0.1'
$env:DB_PORT = '<本地 PostgreSQL 端口>'
$env:DB_USER = 'postgres'
$env:DB_PASSWORD = '<本地 PostgreSQL 密码，trust/空密码则置空>'
$env:DB_NAME = 'vul_local'
$env:REDIS_HOST = '127.0.0.1'
$env:REDIS_PORT = '6379'
$env:REDIS_DB = '2'
$env:REDIS_URL = 'redis://127.0.0.1:6379/2'
$env:UPSTREAM_BASE_URL = 'http://127.0.0.1:18080'
```

如果本地 Redis 没有密码：

```powershell
Remove-Item Env:\REDIS_PASSWORD -ErrorAction SilentlyContinue
```

## Task 0: 本地环境验证

**Files:**

- Read: `G:\work\multi-feature_cheng\_local\db_dumps\vul_20260704_111332\README.md`
- Read: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\.env.dev`
- No source code changes.

- [ ] **Step 1: 恢复 PostgreSQL**

在另一台 PC 的本地 PostgreSQL 上创建新库：

```powershell
createdb -h 127.0.0.1 -p <本地 PostgreSQL 端口> -U postgres vul_local
```

恢复 dump：

```powershell
pg_restore -h 127.0.0.1 -p <本地 PostgreSQL 端口> -U postgres -d vul_local --no-owner --no-privileges vul.full.custom.dump
```

预期：`pg_restore` exit code 为 `0`。

- [ ] **Step 2: 验证 PostgreSQL 表数量**

```powershell
psql -h 127.0.0.1 -p <本地 PostgreSQL 端口> -U postgres -d vul_local -Atc "select current_database(), count(*) from information_schema.tables where table_schema='public' and table_type='BASE TABLE';"
```

预期：

```text
vul_local|74
```

- [ ] **Step 3: 启动空 Redis**

启动本地 Redis，保持空实例即可。

验证：

```powershell
python - <<'PY'
import redis
r = redis.Redis(host='127.0.0.1', port=6379, db=2, decode_responses=True)
print(r.ping())
PY
```

预期：

```text
True
```

- [ ] **Step 4: 验证后端能连接本地 DB**

在 `vul/backend` 目录，设置上面的环境变量后运行：

```powershell
python - <<'PY'
import asyncio
from sqlalchemy import text
from app.database import engine

async def main():
    async with engine.connect() as conn:
        value = await conn.scalar(text('select 1'))
        table_count = await conn.scalar(text("select count(*) from information_schema.tables where table_schema='public' and table_type='BASE TABLE'"))
    print(value, table_count)
    await engine.dispose()

asyncio.run(main())
PY
```

预期：

```text
1 74
```

## Task 1: 不改代码跑 baseline evidence

**Files:**

- Read: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tools\run_protocol_refactor_check.py`
- Read: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tools\verify_protocol_ministry_platform.py`
- Output: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\reports\`
- No source code changes.

- [ ] **Step 1: 验证 mock 自身**

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python -m pytest
```

预期：

```text
26 passed
```

- [ ] **Step 2: 启动真实后端**

后端必须配置：

```text
UPSTREAM_BASE_URL=http://127.0.0.1:18080
```

启动后端，确认可访问：

```powershell
Invoke-RestMethod http://127.0.0.1:8000/api/ministry/receive
```

如果该路径只支持 `POST`，返回 `405` 也可以接受，说明服务在响应。

- [ ] **Step 3: 跑最小 observe 联调**

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case policy_302
```

预期：

- 命令生成 JSON 输出。
- 输出里包含 `record_file`。
- `report.ok` 在 observe 模式下优先用于判断基础联调是否跑通。

- [ ] **Step 4: 扩展 fixture 覆盖**

逐个执行：

```powershell
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case policy_302
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case test_data_307_tst_type_1
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case device_cmd_309
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case platform_event_303
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case unknown_subtype_399
```

预期：每个 case 都能生成 evidence。失败时先记录错误，不急着改代码。

- [ ] **Step 5: 触发 outbound 到 mock**

按当前后端已有触发入口逐个尝试：

```powershell
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --outbound-path /api/ministry/register/platform
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --outbound-path /api/ministry/register/security-device
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --outbound-path /api/ministry/register/all
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --outbound-path /api/ministry/upload/product-vul
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --outbound-path /api/ministry/upload/pwd-dict
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --outbound-path /api/ministry/statistics/command
```

预期：能观察后端是否调用 mock 的 `/ministry/receive`、`/ministry/file` 或旧 `/api/v1/platformFileUpload`。

## Task 2: 用 contract 模式归类偏差

**Files:**

- Output: `G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\baseline-evidence-summary.md`
- No backend source changes in this task.

- [ ] **Step 1: 对最新 evidence 跑 contract**

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python tools/verify_protocol_ministry_platform.py --mode contract --format markdown
```

预期：输出 markdown 报告。失败是允许的，因为当前阶段目标是识别偏差。

- [ ] **Step 2: 建立偏差归类文档**

创建：

```text
G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\baseline-evidence-summary.md
```

建议结构：

```markdown
# Baseline Evidence Summary

## 环境

- 后端分支：
- 后端启动命令：
- DB：
- Redis：
- mock branch：
- mock command：

## Observe 结果

| case/path | 结果 | evidence 文件 | 备注 |
| --- | --- | --- | --- |

## Contract 偏差

| 偏差 | 归属任务 | 后端位置 | 优先级 | 备注 |
| --- | --- | --- | --- | --- |

## 后续修复顺序

1. T1 routing
2. T2 response envelope
3. T3 file entry
4. T4 audit/idempotency
5. T5 contract tests
```

- [ ] **Step 3: 将偏差归类到 T1-T5**

归类规则：

| 任务 | 偏差类型 |
| --- | --- |
| T1 | `/api/ministry/receive` 分发、`orderType/orderSubType`、`dataType/dataSubType`、unknown subtype fallback |
| T2 | `rspMsgCnt`、`X-Enc-*` 响应头、二次加密、public/private key 语义 |
| T3 | `/api/ministry/file`、`X-Enc-Key-G`、`X-Enc-Auth-Tag-File`、分片回执、`/api/v1/platformFileUpload` 偏差 |
| T4 | 原始报文记录、重复 orderID、重放、错误报文定位 |
| T5 | 后端合同测试和 acceptance 模板缺失 |

## Task 3: 后端修复 T1 routing

**Files:**

- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\dispatcher.py`
- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\registry.py`
- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\register_handler.py`
- Test: 后端现有 pytest 目录中新增或更新 unified entry routing contract tests。

- [ ] **Step 1: 写 routing failing test**

测试目标：

1. `orderType/orderSubType` 能分发。
2. `dataType/dataSubType` 能分发。
3. unknown subtype 返回明确错误。
4. unknown subtype 不进入错误 handler，也不 fallback 成默认成功。

命令示例：

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend
python -m pytest <新增 routing 测试路径> -q
```

预期：当前代码失败，失败点能对应 baseline evidence。

- [ ] **Step 2: 最小实现 routing 修复**

修复策略：

1. 从 outer envelope 或解密后的 inner payload 中规范提取 subtype。
2. 明确字段优先级：优先业务 payload 的 `dataType/dataSubType` 或 `orderType/orderSubType`，但不得互相误用。
3. registry 找不到 handler 时返回明确错误。
4. 保持已有 URL、request、response 兼容，不改外部路径。

- [ ] **Step 3: 跑 routing 测试和 observe case**

```powershell
python -m pytest <新增 routing 测试路径> -q
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case policy_302
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case test_data_307_tst_type_1
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case unknown_subtype_399
```

预期：routing 相关失败收敛，unknown subtype 行为明确。

## Task 4: 后端修复 T2 response envelope

**Files:**

- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\dispatcher.py`
- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\data_transfer_service.py`
- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\work_order_service.py`
- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\task_service.py`

- [ ] **Step 1: 写 response envelope failing test**

测试目标：

1. response outer 固定字段包含 `orderID/statusCode/statusText/rspMsgCnt`。
2. `rspMsgCnt` 与响应 `X-Enc-*` 头匹配。
3. 不发生二次加密。
4. caller public key、group public key、platform private key 语义清楚。

- [ ] **Step 2: 最小实现 response 修复**

修复策略：

1. 集中 response envelope 构造逻辑。
2. handler 只返回业务 inner payload，不直接拼最终加密响应。
3. 加密职责由统一出口完成。
4. 错误响应也走同一 envelope 规范。

- [ ] **Step 3: 跑 T1/T2 相关测试和 contract 检查**

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend
python -m pytest <routing 和 response 测试路径> -q
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python tools/verify_protocol_ministry_platform.py --mode contract --format markdown
```

预期：response envelope 类 failure 减少。

## Task 5: 后端修复 T3 file entry

**Files:**

- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\routers\inbound.py`
- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\file_services.py`
- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\formatters\upload_formatters.py`

- [ ] **Step 1: 写 file entry failing test**

测试目标：

1. `/api/ministry/file` 能接收 multipart 文件。
2. 能读取并传递 `X-Enc-Key-G`。
3. 能读取 `X-Enc-Auth-Tag-File`。
4. 分片未完成时返回规范回执。
5. 分片完成时返回 `receivedChunks` 和解包状态。

- [ ] **Step 2: 最小实现 file entry 修复**

修复策略：

1. 文件入口只修内部实现，不修改现有 URL。
2. 明确区分业务 JSON 的 `X-Enc-Auth-Tag` 和文件内容的 `X-Enc-Auth-Tag-File`。
3. `X-Enc-Key-G` 只作为集团密钥密文参与透传/解密语义，不把 public key 当 private key。
4. outbound 文件上报是否继续使用 `/api/v1/platformFileUpload` 先由 evidence 记录，最终 contract 目标按协议评估。

- [ ] **Step 3: 跑 file observe/contract**

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --outbound-path /api/ministry/upload/product-vul
python tools/verify_protocol_ministry_platform.py --mode contract --format markdown
```

预期：文件入口偏差清晰；若旧 `/api/v1/platformFileUpload` 仍存在，contract 应继续标记为偏差，除非产品确认该路径是兼容保留路径。

## Task 6: 后端修复 T4 audit/idempotency

**Files:**

- Modify: 按实际方案确定，可能涉及 `models`、`services`、`sql`。
- Update: `G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\ops.md`

- [ ] **Step 1: 基于 evidence 判断是否必须本 feature 内完成**

如果 baseline 显示当前入口无法追踪错误报文、重复 `orderID` 会重复写业务表，T4 必须在本 feature 内做最小实现。

如果当前考核链路先只需要 routing/response/file，T4 可记录为后续 feature，但必须在 `ops.md` 中说明风险。

- [ ] **Step 2: 写 idempotency failing test**

测试目标：

1. 相同 `orderID` 重复请求不重复写核心业务表。
2. 错误 envelope 能落原始报文或错误日志。
3. 301-309、201-203 至少有统一策略。

- [ ] **Step 3: 最小实现审计和幂等**

原则：

1. 不做大范围日志平台。
2. 不引入新消息队列。
3. 只为当前统一入口建立可验收的原始报文、处理状态、幂等 key。

## Task 7: T5 contract tests 和最终 gate

**Files:**

- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\tests\`
- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-acceptance-tests\` only if backend tests cannot express cross-service contract.
- Output: `G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\EVIDENCE.md`

- [ ] **Step 1: 固化后端合同测试**

至少覆盖：

| 场景 | 入口 |
| --- | --- |
| 302 策略协商 | `/api/ministry/receive` |
| 307 测试数据交互 | `/api/ministry/receive` |
| 309 安全设备指令 | `/api/ministry/receive` |
| 303 下级平台事件 | `/api/ministry/receive` |
| unknown subtype | `/api/ministry/receive` |
| 文件入口 | `/api/ministry/file` |

- [ ] **Step 2: 跑后端 pytest**

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend
python -m pytest <后端相关测试路径> -q
```

预期：新增合同测试全部通过。

- [ ] **Step 3: 跑 mock suite**

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python -m pytest
```

预期：

```text
26 passed
```

如果 mock suite 后续增加测试，预期应更新为新的 pass 数量。

- [ ] **Step 4: 跑 mock-driven observe**

```powershell
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case policy_302
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case test_data_307_tst_type_1
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case device_cmd_309
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case platform_event_303
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case unknown_subtype_399
```

预期：所有 case 有 evidence，基础联调可重复。

- [ ] **Step 5: 跑 contract report**

```powershell
python tools/verify_protocol_ministry_platform.py --mode contract --format markdown --output G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\contract-report.md
```

预期：若仍有 failure，必须在 `EVIDENCE.md` 中说明是产品确认的兼容保留项，还是后续 feature。

- [ ] **Step 6: 写最终 EVIDENCE**

创建或更新：

```text
G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\EVIDENCE.md
```

必须包含：

1. 后端分支和 commit。
2. mock suite 分支和 commit。
3. PostgreSQL 恢复来源。
4. Redis 是否为空本地实例。
5. 后端启动命令或关键环境变量。
6. pytest 结果。
7. mock-driven observe 结果。
8. contract report 结论。
9. 剩余偏差和是否阻塞验收。

## 建议 commit 切分

建议按以下粒度提交：

1. `test: capture ministry baseline evidence`
2. `fix: normalize ministry inbound routing`
3. `fix: normalize ministry response envelope`
4. `fix: normalize ministry file entry`
5. `feat: add ministry entry audit and idempotency`
6. `test: add ministry entry contract tests`
7. `docs: record ministry gate verification evidence`

如果 T4 被判定为后续 feature，不提交第 5 项，但必须在 `EVIDENCE.md` 和 `ops.md` 中说明。

## 风险和边界

- 不修改已有外部 URL、request、response 字段名称，优先改内部实现。
- 不为了让当前代码通过而降低 mock 的 contract 标准。
- `observe` 可接受偏差 warning；`contract` 必须暴露偏差。
- Redis 用空本地实例即可；不要迁移远端 Redis。
- PostgreSQL 恢复只面向本地新库；不要对远端库执行任何写操作。
- 文件上报旧路径 `/api/v1/platformFileUpload` 是否保留，由 evidence 和产品确认决定；本 feature 不应静默删除兼容路径。

## Self-Review

- Spec coverage：覆盖另一台 PC 接手、DB/Redis 环境、baseline evidence、contract 偏差归类、T1-T5 后端修复和最终验收。
- Placeholder scan：无 `TBD`、`TODO`、`later` 这类占位词；涉及未知测试路径的部分明确要求基于后端现有 pytest 目录新增。
- Scope check：这是当前 feature 的下一阶段执行计划，不新建独立 feature；`测试数据/靶标 mock` 和 `安全设备/下级平台 mock` 不在本计划内。
- Type consistency：沿用当前 feature 的 T1-T7、observe/contract、evidence、mock suite 命名。
