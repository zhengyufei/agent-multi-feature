# Test Data Task Refresh Adapter Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 为测试数据交互详情页提供“更新系统漏洞”接口，通过 `orderIDLst` 复用存量任务管理并返回当前关联漏洞数量。

**Architecture:** 新建一个聚焦的适配服务，负责解析上级事务编号、定位 `Task`/`DetectionTask` 和统计 `TaskSysVul`；现有 API 文件仅负责 HTTP 错误映射与响应封装。接口不调用漏扫工具、不重新执行任务、不新增持久化结构。

**Tech Stack:** FastAPI、SQLModel/SQLAlchemy AsyncSession、Pydantic v2、PostgreSQL、pytest/httpx

---

### Task 1: 固定服务行为与路由合同

**Files:**
- Create: `backend/tests/test_test_data_task_refresh_adapter.py`
- Modify: `backend/app/api/test_data_interaction.py`
- Create: `backend/app/services/test_data_task_refresh.py`
- Modify: `backend/app/schemas/test_data_interaction.py`

- [x] **Step 1: 写服务失败用例**

用可控异步会话固定以下行为：`order_id_lst` 按逗号拆分去重；类型 5/6 可刷新；无编号、无任务和错误类型分别抛出明确领域异常；多个 `TaskSysVul` 关联按漏洞 ID 去重计数。

- [x] **Step 2: 运行用例并确认因模块不存在而失败**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_task_refresh_adapter.py -q`

Expected: FAIL，原因是 `app.services.test_data_task_refresh` 或刷新接口尚不存在。

- [x] **Step 3: 实现最小适配服务**

服务公开：

```python
class TestDataTaskRefreshService:
    async def refresh(self, interaction_id: int) -> TestDataTaskRefreshResult:
        ...
```

并定义 `InteractionNotFoundError`、`RefreshNotApplicableError`、`RelatedTaskUnavailableError`，分别承载 404/409 语义。

- [x] **Step 4: 增加响应模型与 API 路由**

响应模型使用 Python 字段 `refreshed_at`，别名 `refreshedAt`；路由：

```python
@router.post(
    "/{interaction_id}/system-vulnerabilities/refresh",
    response_model=DataResponse[TestDataTaskRefreshResult],
)
```

路由将领域异常映射为 404/409，并返回 `DataResponse.success(..., msg="更新系统漏洞成功")`。

- [x] **Step 5: 运行聚焦测试并确认通过**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_task_refresh_adapter.py -q`

Expected: PASS。

### Task 2: PostgreSQL 真实关联验证

**Files:**
- Modify: `backend/tests/test_additional_ministry_test_data_pg.py`

- [x] **Step 1: 写 PostgreSQL 真实关联用例**

在隔离 schema 中创建 `Task`、`DetectionTask`、`TaskSysVul` 所需表，插入一个类型 5 交互、两个上级任务和重复漏洞关联，调用适配服务并断言 `total` 为去重后的数量；同时验证软删除任务及其历史关联不会进入当前结果。

- [x] **Step 2: 运行 PostgreSQL 用例**

Run: `powershell -ExecutionPolicy Bypass -File D:\work\multi-feature_cheng\_hub\scripts\run-feature-backend-pytest.ps1 -FeatureId zheng-protocol-interfaces-5-8-15-24-29-32 tests/test_additional_ministry_test_data_pg.py -k task_refresh_adapter -q`

Expected: PASS；若失败，只允许修正真实模型或 PostgreSQL 查询兼容问题，不改变接口语义。

- [x] **Step 3: 仅修正真实数据库兼容问题**

保持设计不变，只调整 SQL 表达式、类型或测试建表顺序，使查询在 PostgreSQL 中按预期执行。

- [x] **Step 4: 重新运行 PostgreSQL 用例**

使用 Step 2 相同命令，Expected: PASS。

### Task 3: 文档、review 记录与回归验证

**Files:**
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/PRIORITY_TABS_TARGET_API_GUIDE.md`
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/manual-review-notes.md`

- [x] **Step 1: 更新接口语义**

将文档中“按冻结查询条件重新生成结果”改为“按 `orderIDLst` 获取存量任务管理的最新关联结果”，明确不重新扫描、不修改漏洞主数据。

- [x] **Step 2: 记录人工 review 决策**

追加一条 review 记录，说明旧解释已 superseded，并记录采用薄适配层及其边界。

- [x] **Step 3: 运行聚焦回归测试**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_task_refresh_adapter.py tests/test_frontend_reachable_resource_contract.py -q`

Expected: PASS。

- [x] **Step 4: 检查改动规则**

Run: `git diff --check`

并检查新增 Python 代码没有 `%` 格式化、`.format()`、`\\uXXXX` 人类可读字符串或裸 `datetime.now()` 写库。
