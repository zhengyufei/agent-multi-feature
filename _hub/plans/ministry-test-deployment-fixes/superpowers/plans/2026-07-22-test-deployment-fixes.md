# 测试环境联调问题修复 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将平台日志上报改为按发生时间范围选择，并提供不影响正式业务的统计/测试数据交互联调 SQL，最后按测试数据库实际枚举修订三个 Tab 文档。

**Architecture:** HTTP 层只暴露 `startTime/endTime`，业务层把时间范围解析为稳定排序的可上报日志 ID 后复用现有冻结快照和出站 attempt；模拟数据完全留在独立 SQL 中；枚举文档由测试数据库只读导出驱动。正式代码、测试数据与文档事实来源相互隔离。

**Tech Stack:** Python 3.11、FastAPI、Pydantic v2、SQLAlchemy/SQLModel、PostgreSQL、pytest、PowerShell。

---

### Task 1: 固化 feature 范围和测试环境

**Files:**
- Modify: `_hub/plans/ministry-test-deployment-fixes/feature.yaml`
- Modify: `_hub/plans/ministry-test-deployment-fixes/contract.md`
- Modify: `_hub/plans/ministry-test-deployment-fixes/tasks.md`

- [ ] **Step 1: 登记破坏性请求契约**

在 `feature.yaml` 增加：

```yaml
api_changes:
  - service: vul
    endpoint: "POST /api/miit-report/device-management/platform-logs/report"
    kind: modify
    compat: breaking
contract_changes:
  - service: vul
    resource: PlatformLogTimeRangeReport
    change: "删除 logIds/logReqNote，按 startTime/endTime 发生时间闭区间选择日志"
    tag: ministry-platform-log-time-range-v1
```

- [ ] **Step 2: 准备 feature Python 环境**

若 `features/ministry-test-deployment-fixes/.venv` 不存在，创建指向已验证环境的本地 junction：

```powershell
New-Item -ItemType Junction `
  -Path D:\work\multi-feature_cheng\features\ministry-test-deployment-fixes\.venv `
  -Target D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv
```

验证：

```powershell
D:\work\multi-feature_cheng\features\ministry-test-deployment-fixes\.venv\Scripts\python.exe --version
```

Expected: Python 3.11.x。

### Task 2: 平台日志时间范围上报 TDD

**Files:**
- Modify: `features/ministry-test-deployment-fixes/vul/backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`
- Modify: `features/ministry-test-deployment-fixes/vul/backend/tests/test_frontend_ministry_business_api.py`
- Modify: `features/ministry-test-deployment-fixes/vul/backend/app/schemas/device_management/platform_log.py`
- Modify: `features/ministry-test-deployment-fixes/vul/backend/app/api/miit_report_device_management_api.py`
- Modify: `features/ministry-test-deployment-fixes/vul/backend/app/services/platform_log_report_service.py`

- [ ] **Step 1: 写请求契约失败测试**

新增测试，期望下列请求返回 422：

```python
@pytest.mark.asyncio
async def test_platform_log_report_requires_time_range_and_rejects_legacy_fields(client):
    missing = await client.post(
        "/miit-report/device-management/platform-logs/report",
        json={},
    )
    legacy = await client.post(
        "/miit-report/device-management/platform-logs/report",
        json={"logIds": [1], "logReqNote": "legacy"},
    )
    reversed_period = await client.post(
        "/miit-report/device-management/platform-logs/report",
        json={
            "startTime": "2026-07-22T12:00:00",
            "endTime": "2026-07-22T11:00:00",
        },
    )
    assert missing.status_code == 422
    assert legacy.status_code == 422
    assert reversed_period.status_code == 422
```

- [ ] **Step 2: 运行 RED**

```powershell
& D:\work\multi-feature_cheng\_hub\scripts\run-feature-backend-pytest.ps1 `
  -FeatureId ministry-test-deployment-fixes `
  -Database codex_ministry_test_deployment_fixes `
  app/tests/api/miit_report_device_management/test_platform_log_business_api.py `
  -k "requires_time_range" -q
```

Expected: FAIL，因为旧 schema 仍要求 `logIds` 且允许旧字段。

- [ ] **Step 3: 实现严格请求 schema**

将 `PlatformLogReportBody` 改为：

```python
class PlatformLogReportBody(BaseModel):
    model_config = ConfigDict(populate_by_name=True, extra="forbid")

    start_time: datetime = Field(alias="startTime")
    end_time: datetime = Field(alias="endTime")

    @model_validator(mode="after")
    def validate_period(self):
        start_aware = self.start_time.tzinfo is not None
        end_aware = self.end_time.tzinfo is not None
        if start_aware != end_aware:
            raise ValueError("startTime and endTime must use the same timezone form")
        if self.start_time >= self.end_time:
            raise ValueError("startTime must be before endTime")
        return self
```

- [ ] **Step 4: 运行 schema GREEN**

重复 Step 2。Expected: PASS。

- [ ] **Step 5: 写时间选择行为失败测试**

创建范围前、边界上、范围内、边界下、范围后五条日志，并把其中一条范围内记录设置为已成功上报。POST 仅传时间范围，断言：

```python
assert response.status_code == 200
assert [item["id"] for item in response.json()["data"]["items"]] == [
    start_boundary.id,
    inside.id,
    end_boundary.id,
]
assert already_reported.id not in reported_ids
```

再新增空范围测试，断言响应 envelope `code == 400`、上游 mock 未调用，并新增 mixed aware/naive 422 测试。

- [ ] **Step 6: 运行行为 RED**

```powershell
& D:\work\multi-feature_cheng\_hub\scripts\run-feature-backend-pytest.ps1 `
  -FeatureId ministry-test-deployment-fixes `
  -Database codex_ministry_test_deployment_fixes `
  app/tests/api/miit_report_device_management/test_platform_log_business_api.py `
  -k "time_range or empty_range" -q
```

Expected: FAIL，因为 API 尚未按时间查询。

- [ ] **Step 7: 实现按时间选取并复用现有上报**

在 `PlatformLogReportService` 增加：

```python
async def report_logs_in_range(self, start_time: datetime, end_time: datetime) -> dict:
    records = list(
        (
            await self.db.execute(
                select(LedgerLog)
                .where(
                    LedgerLog.time_stamp >= start_time,
                    LedgerLog.time_stamp <= end_time,
                    LedgerLog.report_time.is_(None),
                    LedgerLog.is_deleted.is_(False),
                )
                .order_by(LedgerLog.time_stamp, LedgerLog.id)
            )
        ).scalars().all()
    )
    # 查询每条资源最近 attempt；仅保留 _attempt_allows_report(...) 的记录。
    # 空集合抛出 ValueError("该时间范围内没有可上报日志")。
    return await self.report_logs(
        [record.id for record in reportable_records],
        None,
        proc_time=(start_time, end_time),
    )
```

给内部 `report_logs` 增加仅供调用方传入的 `proc_time: tuple[datetime, datetime] | None = None`；存在时用该范围生成协议 epoch 和稳定 attempt key，不存在时保留原内部测试调用行为。API 改为：

```python
result = await PlatformLogReportService(db).report_logs_in_range(
    request.start_time,
    request.end_time,
)
```

- [ ] **Step 8: 验证 selected range 写入 procTime**

新增 service 测试捕获 `MinistryOutboundAttemptService.create` 的 request，断言：

```python
    assert captured_request.procTime == (
        f"{db_datetime_to_protocol_epoch(start_time)}-"
        f"{db_datetime_to_protocol_epoch(end_time)}"
    )
```

期望值在测试中使用现有时间转换函数计算，避免手写 epoch 受时区影响。

- [ ] **Step 9: 更新旧 HTTP 测试并运行完整平台日志文件**

把所有 HTTP POST 的 `logIds` 改为覆盖各自 fixture 的独立时间范围；保留直接调用内部 `report_logs` 的安全/对账测试。

```powershell
& D:\work\multi-feature_cheng\_hub\scripts\run-feature-backend-pytest.ps1 `
  -FeatureId ministry-test-deployment-fixes `
  -Database codex_ministry_test_deployment_fixes `
  app/tests/api/miit_report_device_management/test_platform_log_business_api.py `
  tests/test_frontend_ministry_business_api.py -q
```

Expected: PASS。

### Task 3: 联调数据 SQL

**Files:**
- Create: `features/ministry-test-deployment-fixes/vul/backend/sql/ops/test_deployment_fixture_data.sql`
- Create: `features/ministry-test-deployment-fixes/vul/backend/sql/ops/test_deployment_fixture_cleanup.sql`
- Create: `features/ministry-test-deployment-fixes/vul/backend/tests/test_test_deployment_fixture_sql.py`
- Modify: `_hub/plans/ministry-test-deployment-fixes/ops.md`

- [ ] **Step 1: 写 SQL 合同失败测试**

测试读取两个 SQL 文件并断言：

```python
assert "MOCK-DEPLOYMENT-20260722" in seed_sql
assert seed_sql.count("INSERT INTO public.command_statistics") == 3
assert seed_sql.count("INSERT INTO public.tas_statistics") == 3
assert seed_sql.count("INSERT INTO public.test_data_interaction") == 6
assert "WHERE NOT EXISTS" in seed_sql
assert "CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai'" in seed_sql
assert not re.search(r"\b(CREATE|ALTER|DROP)\s+(TABLE|TYPE|SCHEMA)\b", seed_sql, re.I)
assert cleanup_sql.count("MOCK-DEPLOYMENT-20260722") >= 3
```

- [ ] **Step 2: 运行 SQL 合同 RED**

```powershell
& D:\work\multi-feature_cheng\_hub\scripts\run-feature-backend-pytest.ps1 `
  -FeatureId ministry-test-deployment-fixes `
  -Database codex_ministry_test_deployment_fixes `
  tests/test_test_deployment_fixture_sql.py -q
```

Expected: FAIL，因为 SQL 文件不存在。

- [ ] **Step 3: 编写幂等 seed SQL**

SQL 使用事务并写入：

- `command_statistics` 三条：draft/completed/failed；`work_order_data_obj.localTotal` 使用真实页面可解析的分布字符串。
- `tas_statistics` 三条：draft/completed/failed；`tas_sta_obj.taskType/logType` 使用真实页面可解析的分布字符串。
- 两表均使用八项 `ex_rsn_lst=[0,1,2,3,4,5,6,99]` 和对应计数；`snapshot_payload.pageMetadata.reporter` 为 `mock联调用户`。
- `test_data_interaction` 六条：`2-307-9000000000000000001` 至 `...006`，类型 1..6 各一条；类型 5/6 的 `vulInfoRange` 使用合法 Base64 DSL：

```text
KGFzc2V0SW5mb1JhbmdlLnJuZ0lwIGxpa2UgJzE5Mi4xNjguJScgYW5kIHZ1bEluZm9TdGF0ID0gMSkgYW5kICh2dWxLZXlzLnZ1bFR5cGUgPSAxIG9yIHZ1bEtleXMudnVsVHlwZSA9IDYp
```

- [ ] **Step 4: 编写限定范围 cleanup SQL**

只允许以下条件：

```sql
DELETE FROM public.command_statistics
WHERE order_id LIKE 'MOCK-DEPLOYMENT-20260722-25-%';
DELETE FROM public.tas_statistics
WHERE order_id LIKE 'MOCK-DEPLOYMENT-20260722-26-%';
DELETE FROM public.test_data_interaction
WHERE order_id IN (
  '2-307-9000000000000000001',
  '2-307-9000000000000000002',
  '2-307-9000000000000000003',
  '2-307-9000000000000000004',
  '2-307-9000000000000000005',
  '2-307-9000000000000000006'
);
```

- [ ] **Step 5: 运行 SQL 合同 GREEN**

重复 Step 2。Expected: PASS。

- [ ] **Step 6: 在专用本地 PostgreSQL 验证幂等与清理**

使用 `codex_ministry_test_deployment_fixes`，连续执行 seed 两次，查询期望 `3/3/6`；执行 cleanup 后期望 `0/0/0`。不得连接 `192.168.1.201` 执行自动验证。

### Task 4: 测试库枚举审计与文档同步

**Files:**
- Create: `_hub/plans/ministry-test-deployment-fixes/verify/ENUM_CODE_AUDIT.md`
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/PRIORITY_TABS_TARGET_API_GUIDE.md`
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/CURRENT_CODE_API_GUIDE.md`
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/FRONTEND_PRODUCT_API_GUIDE.md`
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/URL_REQUEST_RESPONSE.md`
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/PRIORITY_TABS_API_GAPS.md`

- [ ] **Step 1: VPN 可用时只读导出测试库十类枚举**

使用 feature `.env.dev` 连接参数和隐藏密码，执行设计文档列出的十类查询。若连接超时，停止本 Task；不得改用本地旧库输出替代。

- [ ] **Step 2: 对照代码常量**

比较测试库 code 与：

- `backend/app/core/constants.py`
- `backend/app/enums/assessment.py`
- `backend/app/api/test_data_interaction.py`
- `backend/app/schemas/statistics_report.py`

把一致、仅名称不同、代码集合冲突分别写入 `ENUM_CODE_AUDIT.md`；本 Task 不修改代码常量。

- [ ] **Step 3: 修改平台日志上报文档**

五份文档中活动契约统一改为：

```json
{
  "startTime": "2026-07-22T00:00:00",
  "endTime": "2026-07-22T23:59:59"
}
```

删除 `logIds/logReqNote`、勾选列表、1..100 条描述；写明发生时间闭区间、无上限、无记录错误和响应保持不变。历史差距文档增加 superseded 说明。

- [ ] **Step 4: 按数据库逐项替换枚举码表**

四份活动文档中的十类 code/name/sort 顺序与测试库查询一致。不得保留同一分类的第二套“协议建议值”。

- [ ] **Step 5: 文档一致性验证**

```powershell
rg -n "logIds|log_ids|logReqNote|1 至 100|勾选.*上报" `
  D:\work\multi-feature_cheng\_hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\verify\frontend-business-api
```

Expected: 仅历史说明中出现，并明确标注已废弃；活动请求定义无旧字段。

### Task 5: 聚合验证与三轮 review loop

**Files:**
- Create: `_hub/plans/ministry-test-deployment-fixes/verify/REVIEW_CONTEXT.md`
- Create: `_hub/plans/ministry-test-deployment-fixes/verify/REVIEW_LOOP.md`
- Modify: `_hub/plans/ministry-test-deployment-fixes/tasks.md`
- Modify: `_hub/plans/ministry-test-deployment-fixes/ops.md`

- [ ] **Step 1: 运行聚合测试**

```powershell
& D:\work\multi-feature_cheng\_hub\scripts\run-feature-backend-pytest.ps1 `
  -FeatureId ministry-test-deployment-fixes `
  -Database codex_ministry_test_deployment_fixes `
  app/tests/api/miit_report_device_management/test_platform_log_business_api.py `
  tests/test_frontend_ministry_business_api.py `
  tests/test_test_deployment_fixture_sql.py -q
```

- [ ] **Step 2: 创建 review context**

记录 diff base `1fbd81d`、只影响 `vul` 后端/SQL和控制面文档、测试数据库禁写、枚举事实来自测试库、用户要求三轮且仅 P0 可加轮。

- [ ] **Step 3: 固定三名 reviewer 并完成 Round 1**

Reviewer A 审需求与契约；Reviewer B 审回归、并发、幂等和持久化；Reviewer C 审安全、运维、SQL 清理边界和数据安全。裁决并修复当前 feature 的 P0/P1/P2，运行最小验证。

- [ ] **Step 4: 复用相同 reviewer 完成 Round 2**

提供 Round 1 裁决、变更和测试结果，要求重新读取完整 diff，不只复查修复点。

- [ ] **Step 5: 复用相同 reviewer 完成 Round 3**

完成全部裁决。无 P0 时按用户要求停止，即使仍有已记录 P3；若存在 P0，继续追加轮次直到 P0 解决或需要用户决策。

- [ ] **Step 6: 更新任务和运维文档**

勾选已完成任务，在 `ops.md` 写入 seed/cleanup 文件链接、执行顺序、验证查询和“不得在生产执行”的提示。
