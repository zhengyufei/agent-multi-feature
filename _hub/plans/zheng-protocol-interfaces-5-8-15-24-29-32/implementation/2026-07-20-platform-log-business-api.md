# 下级平台日志业务接口 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 让“下级平台日志上报”页面的查询、详情、下载和批量上报四个接口严格符合 `PRIORITY_TABS_TARGET_API_GUIDE.md`，并直接使用工信部数字枚举。

**Architecture:** 保留 `ledger_log` 的协议数字字段，不增加展示分类字段。API 层使用专用 Pydantic 响应模型输出 camelCase 页面契约；`PlatformLogReportService` 负责数据库筛选、协议 JSON 的唯一序列化和逐条上报结果，API 层只处理 HTTP 状态与文件流。详情展示和下载复用同一份 UTF-8 JSON 字节，不把 `log_content_file` 的配套数据文件误当成平台日志主文件。

**Tech Stack:** FastAPI、Pydantic v2、SQLModel/SQLAlchemy AsyncSession、PostgreSQL、pytest/httpx。

---

## 文件结构

- Create: `backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`：覆盖页面查询、枚举校验、详情、下载和逐条上报响应。
- Modify: `backend/app/schemas/device_management/platform_log.py`：定义 camelCase 列表、详情、文件和批量上报模型；请求体兼容 camelCase 与已有 snake_case。
- Modify: `backend/app/services/platform_log_report_service.py`：实现全部筛选、页面序列化、平台日志 JSON 生成以及批量结果聚合。
- Modify: `backend/app/api/miit_report_device_management_api.py`：声明数字枚举查询参数、详情/下载路由和目标响应模型。

### Task 1: 固化查询参数和响应契约

**Files:**
- Create: `backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`
- Modify: `backend/app/schemas/device_management/platform_log.py`

- [ ] **Step 1: 编写失败测试**

测试插入两条 `LedgerLog`，调用查询接口并断言响应只使用目标字段：

```python
assert item == {
    "id": record.id,
    "occurrenceTime": "2026-07-20T10:15:00",
    "logId": "LOG-001",
    "platformHash": "platform-hash",
    "platformIp": "10.10.0.8",
    "parentTxId": "TX-001",
    "logType": 1020,
    "logLevel": 3,
    "logAction": 1,
    "logResult": 0,
    "reportTime": "2026-07-20T10:30:00",
    "reportCode": "REPORT-001",
    "canViewDetail": True,
    "downloadable": True,
    "canReport": False,
}
assert payload["page"] == 1
assert payload["pageSize"] == 20
```

再参数化断言 `log_type=9999`、`log_action=999`、`log_level=4`、`log_result=2` 返回 HTTP 422。

- [ ] **Step 2: 运行测试并确认失败**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -q`

Expected: FAIL；当前响应仍为 snake_case，且缺少新的筛选参数和 camelCase 分页字段。

- [ ] **Step 3: 添加专用响应模型**

在 `platform_log.py` 中定义 `PlatformLogListItem`、`PlatformLogPage`、`PlatformLogFileSummary`、`PlatformLogDetail`、`PlatformLogReportItem` 和 `PlatformLogReportResult`；通过 `Field(serialization_alias="...")` 输出 `occurrenceTime`、`pageSize` 等字段。给 `PlatformLogReportBody` 配置 `ConfigDict(populate_by_name=True)`，并把 `log_ids`、`log_req_note` 的 validation alias 设置为 camelCase/snake_case 二选一。

- [ ] **Step 4: 运行模型测试**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -q`

Expected: 查询测试仍因服务/API 未实现而失败，但模型导入和请求体解析通过。

### Task 2: 实现 9 类业务筛选和目标列表响应

**Files:**
- Modify: `backend/app/services/platform_log_report_service.py`
- Modify: `backend/app/api/miit_report_device_management_api.py`
- Test: `backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`

- [ ] **Step 1: 扩充失败测试**

分别验证以下条件只返回匹配行：

```python
query_cases = {
    "occurrence_start=2026-07-20T10:00:00&occurrence_end=2026-07-20T11:00:00": "LOG-001",
    "platform_ip=10.10.0": "LOG-001",
    "report_code=REPORT-": "LOG-001",
    "log_type=1020": "LOG-001",
    "log_action=1": "LOG-001",
    "log_level=3": "LOG-001",
    "log_result=0": "LOG-001",
    "parent_tx_id=TX-00": "LOG-001",
    "report_start=2026-07-20T10:20:00&report_end=2026-07-20T10:40:00": "LOG-001",
}
```

- [ ] **Step 2: 运行测试并确认失败**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -k 'query' -q`

Expected: FAIL；当前服务只支持 `log_id/order_id/log_type`。

- [ ] **Step 3: 实现最小查询逻辑**

把 `list_logs()` 签名扩充为发生时间、平台 IP、上报编号、四个数字枚举、上级事务编号、上报时间和分页参数；分别映射到 `time_stamp/dev_ip/report_order_id/log_type/op_code/log_lvl/op_rslt/order_id/report_time`。字符串使用 `contains()`，时间范围使用闭区间，数字使用精确匹配。列表不生成完整 JSON，只批量读取最新 `MinistryOutboundAttempt` 以计算 `canReport`；协议字段完整的未删除日志均可查看详情和下载生成的 JSON。

- [ ] **Step 4: 在路由中声明协议枚举**

查询参数使用 `PlatformLogType`、`AuditAction`、`PlatformLogLevel`、`PlatformLogResult` 的 `Optional[IntEnum]` 类型，使非法数字由 FastAPI 返回 422；保留 `log_id/order_id` 作为旧调用兼容参数，但目标页面使用 `parent_tx_id`。

- [ ] **Step 5: 运行查询测试**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -k 'query' -q`

Expected: PASS。

### Task 3: 实现日志详情

**Files:**
- Modify: `backend/app/services/platform_log_report_service.py`
- Modify: `backend/app/api/miit_report_device_management_api.py`
- Test: `backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`

- [ ] **Step 1: 编写详情失败测试**

插入 `LedgerLog` 和对应内容表，断言 `GET /platform-logs/{id}` 返回 `id/logId/fileName/fileSize/contentType/content/downloadable`，其中 `contentType` 为 `json`，`content` 是完整、格式化后的协议日志 JSON 字符串；不存在和软删除记录均返回 404。内容中放入 `token/password/authorization` 后断言生成的日志制品不包含原始敏感值。

- [ ] **Step 2: 运行测试并确认失败**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -k 'detail' -q`

Expected: FAIL with HTTP 404/405，因为详情路由尚不存在。

- [ ] **Step 3: 实现详情服务和路由**

新增 `_log_json_artifact(record)`：复用 `_protocol_log(record)` 获取协议字段，将 `content` JSON 字符串解析为对象，经过 `sanitize_ministry_value()` 后用固定缩进、`ensure_ascii=False` 和 UTF-8 生成确定性字节；文件名由日志编号和发生日期生成。新增 `get_log_detail(record_id)` 返回文件名、字节长度和 `bytes.decode("utf-8")`。新增 `GET /platform-logs/{log_record_id}`；日志不存在返回 404，协议内容无法形成合法 JSON 返回 409。

- [ ] **Step 4: 运行详情测试**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -k 'detail' -q`

Expected: PASS。

### Task 4: 实现文件下载

**Files:**
- Modify: `backend/app/services/platform_log_report_service.py`
- Modify: `backend/app/api/miit_report_device_management_api.py`
- Test: `backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`

- [ ] **Step 1: 编写下载失败测试**

测试四种结果：有效日志返回文件流及 `Content-Disposition/Content-Type/Content-Length`，且响应字节与详情接口 `content.encode("utf-8")` 完全相同；日志不存在返回 404；协议内容不完整、无法生成 JSON 返回 409；无查看权限返回 403。

- [ ] **Step 2: 运行测试并确认失败**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -k 'download' -q`

Expected: FAIL with HTTP 404/405，因为下载路由尚不存在。

- [ ] **Step 3: 实现安全下载**

服务通过与详情接口相同的 `_log_json_artifact(record)` 返回文件名和 UTF-8 字节。API 使用 `StreamingResponse(BytesIO(content))` 发送 `application/json` 文件，设置 RFC 5987 UTF-8 文件名和准确的 `Content-Length`；不读取任意本地路径。路由依赖 `require_ministry_outbound_viewer`。

- [ ] **Step 4: 运行下载测试**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -k 'download' -q`

Expected: PASS。

### Task 5: 对齐批量上报请求和逐条响应

**Files:**
- Modify: `backend/app/schemas/device_management/platform_log.py`
- Modify: `backend/app/services/platform_log_report_service.py`
- Modify: `backend/app/api/miit_report_device_management_api.py`
- Test: `backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`

- [ ] **Step 1: 编写批量上报失败测试**

用 `{"logIds": [valid_id, missing_id]}` 调用接口，断言 HTTP 200、总状态 `partially_succeeded`，并按请求顺序返回两条 item：有效记录为 `completed` 且含 `reportCode`，缺失记录为 `failed` 且含 `lastError`。再验证全体待确认返回 HTTP 202、全体失败返回业务错误。

- [ ] **Step 2: 运行测试并确认失败**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -k 'report' -q`

Expected: FAIL；当前请求仅接受 snake_case，并只返回整批结果。

- [ ] **Step 3: 实现逐条聚合**

`report_logs()` 先按请求顺序去重并标记不存在/协议内容无效的记录，再将有效记录组成一次接口 31 批量 attempt。把批次结果投影到每条有效日志，返回 `completed/failed/uncertain`；总状态按全成功、部分成功、全部待确认、全部失败聚合。API 对完成/部分成功返回 200，对全部待确认返回 202，对全部失败返回业务错误，并保持事务提交/回滚语义。

- [ ] **Step 4: 运行批量上报测试**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -k 'report' -q`

Expected: PASS。

### Task 6: 回归验证

**Files:**
- Test: `backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`
- Test: `backend/app/tests/api/miit_report_device_management/test_report_file.py`
- Test: `backend/tests/test_frontend_ministry_business_api.py`

- [ ] **Step 1: 运行新增测试**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_platform_log_business_api.py -q`

Expected: PASS。

- [ ] **Step 2: 运行相关既有回归**

Run: `.venv\Scripts\python.exe -m pytest app/tests/api/miit_report_device_management/test_report_file.py tests/test_frontend_ministry_business_api.py -q`

Expected: PASS；若存在与本 feature 无关的基线失败，记录完整测试名和失败证据，不把它误报为本次通过。

- [ ] **Step 3: 检查实际改动范围**

Run: `git diff --check` 以及 `git diff -- backend/app/api/miit_report_device_management_api.py backend/app/services/platform_log_report_service.py backend/app/schemas/device_management/platform_log.py backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`

Expected: 无空白错误；diff 只包含本计划涉及的接口、服务、模型和新测试。

### Round 50 review corrections

- 查询接口与详情、下载统一要求 `ministry_outbound:view` 权限。
- 分页按 `time_stamp DESC, id DESC` 稳定排序；列表上报编号优先读取最新 outbound attempt。
- 除 `logType=1010` 外，缺少协议内容的日志详情/下载返回 409，批量上报按单条失败处理。
- 页面详情和下载使用独立的严格展示脱敏策略，不改变协议重放审计保留业务明文的既有语义。
- 批量 `procTime` 使用有效日志发生时间的最小值/最大值；已成功日志幂等返回原上报编号，不重复发送。
- 上级成功回执后逐条核对本地投影，未写入 `report_order_id/report_time` 的记录不得返回 `completed`。
- Round 51 继续统一 `report_code` 查询与列表 latest-attempt 语义，并以资源 ID/hash 生成稳定批次身份，防止重复或并发提交重复发送。
- 当前新增业务接口测试为 `32 passed`，既有兼容用例为 `4 passed`，相关 Ruff 与 scoped `git diff --check` 通过。
