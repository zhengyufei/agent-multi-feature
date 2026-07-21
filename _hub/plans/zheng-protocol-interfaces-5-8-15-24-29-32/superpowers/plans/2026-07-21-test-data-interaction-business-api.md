# Test Data Interaction Business API Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 以已确认的“测试数据交互”Tab 目标文档为唯一页面契约，实现 10 个后端接口及其筛选、响应、文件和系统漏洞关联行为。

**Architecture:** 在现有协议接收/worker 之外增加三个薄业务适配层：页面查询层只负责数据库字段到前端契约的转换和脱敏；文件层复用既有入站 `FileTransferRecord` 与出站 `exportStages` 状态机，不建立第二条上传链；系统漏洞层通过交互记录的 `order_id_lst` 定位存量 `Task`，复用 `TaskSysVul` 作为关联关系。API 只做权限、参数和领域异常到 HTTP 的映射。保留 `/retry` 作为运维接口，不改前端，不新增数据库表或迁移。

**Tech Stack:** FastAPI、SQLModel/SQLAlchemy AsyncSession、Pydantic v2、PostgreSQL、pytest/httpx、现有部侧文件分片上传与制品保留机制

**Authoritative contract:** `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/PRIORITY_TABS_TARGET_API_GUIDE.md` 的“测试数据交互”章节。实现不得扩展第三个 Tab，也不得向页面响应暴露原始 ORM、签名、本地路径、租约或内部错误证据。

---

### Task 1: 固定页面列表、详情和请求/响应合同

**Files:**
- Create: `backend/tests/test_test_data_interaction_page_api.py`
- Create: `backend/app/services/test_data_interaction_page_service.py`
- Modify: `backend/app/schemas/test_data_interaction.py`
- Modify: `backend/app/api/test_data_interaction.py`

- [x] **Step 1: 写页面合同失败用例**

覆盖六种 `testType` 的 `availableActions`，五个业务筛选条件和时间范围，`order_id_lst -> parentTxnId`，camelCase 分页响应，详情仅返回 `parameters/lastReportTime`，以及 `/request-response` 一次返回脱敏后的请求和协议响应。

- [x] **Step 2: 运行聚焦用例并确认 RED**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_interaction_page_api.py -q`

Expected: FAIL，原因是目标 schema、服务或路由尚不存在，而不是测试夹具错误。

- [x] **Step 3: 增加页面专用 schema**

保留 `TestDataInteractionRead` 供运维 `/retry` 使用；新增页面列表项、分页、下发参数、详情和请求/响应模型。通过 Pydantic alias 固定 `testType/logType/execAction/parentTxnId/receiveTime/availableActions/pageSize/lastReportTime`，nullable 字段必须保留键并返回 `null`。

- [x] **Step 4: 实现页面查询和转换服务**

列表支持 `test_type/log_type/exec_action/parent_tx_id/received_start/received_end/page/page_size`，验证起止时间顺序并按记录 ID 倒序分页。动作矩阵固定为 `1/2/4 -> downloadFile`，`3/5/6 -> detail/reportFile/requestResponse`。

详情从已保存的协议请求生成页面摘要；无法可靠结构化的范围字段返回 `null`，未限定系统漏洞状态返回 `-1`。`parameters.detail` 使用经过校验、脱敏的完整说明。`lastReportTime` 只读取成功 `exportStages.completedAt`，不得用普通 `update_time` 冒充。

请求/响应接口从 `data_content` 构造请求证据，从 `tst_proc_rslt` 和 `file_data` 重建实际协议 ACK；不得把内部 `result_data` 当作协议响应。递归删除签名、认证字段、本地绝对路径、worker 租约、内部令牌和原始异常。

- [x] **Step 5: 接入 viewer 权限和三个页面 GET 路由**

列表、详情和请求/响应统一依赖 `require_ministry_outbound_viewer`，返回 `DataResponse[...]`；不存在返回 404，反向时间范围返回 422。`/retry` 路由及原始运维响应保持不变。

- [x] **Step 6: 运行聚焦用例并确认 GREEN**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_interaction_page_api.py -q`

Expected: PASS。

### Task 2: 实现下发文件安全下载

**Files:**
- Create: `backend/tests/test_test_data_file_business_api.py`
- Create: `backend/app/services/test_data_file_business.py`
- Modify: `backend/app/schemas/test_data_interaction.py`
- Modify: `backend/app/api/test_data_interaction.py`

- [x] **Step 1: 写下载失败用例**

覆盖：仅 `testType=1/2/4` 可下载；单文件原始字节；多文件 ZIP；无匹配文件 404；传输/校验未完成 409；拒绝发送方向记录、未声明文件、越界路径、符号链接、非普通文件、重复成员名和响应头注入。

- [x] **Step 2: 运行下载用例并确认 RED**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_file_business_api.py -k download -q`

Expected: FAIL，原因是下载服务或路由尚不存在。

- [x] **Step 3: 实现只读文件解析服务**

按交互 `sequence -> 0-0-{sequence}`、声明的 `fileInfoLst` 和 `direction=RECEIVE` 精确关联已完成 `FileTransferRecord`。只允许受控上传目录内的普通文件；文件名使用校验后的 basename。单文件返回原文件，多文件生成临时 ZIP，并在响应结束后清理临时制品。

- [x] **Step 4: 接入下载路由**

新增 `GET /{interaction_id}/files/download`，依赖 viewer 权限，直接返回 `FileResponse`/流和正确的 `Content-Type`、UTF-8 `Content-Disposition`、`Content-Length`，不套 `DataResponse`。

- [x] **Step 5: 运行下载用例并确认 GREEN**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_file_business_api.py -k download -q`

Expected: PASS。

### Task 3: 实现出站文件上报状态门面

**Files:**
- Modify: `backend/tests/test_test_data_file_business_api.py`
- Modify: `backend/app/services/test_data_file_business.py`
- Modify: `backend/app/schemas/test_data_interaction.py`
- Modify: `backend/app/api/test_data_interaction.py`

- [x] **Step 1: 写上报行为失败用例**

覆盖：仅 `testType=3/5/6` 可调用；所有 stage 完成时返回 `completed/fileCount/reportTime/lastError`；重复调用零网络发送且结果稳定；`uncertain`/遗留 `sending` 返回 202 且禁止自动重发；仍在生成或上传返回 409；已清理本地制品的成功记录仍返回原成功证据。

- [x] **Step 2: 运行上报用例并确认 RED**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_file_business_api.py -k report -q`

Expected: FAIL，原因是状态汇总和路由尚不存在。

- [x] **Step 3: 实现现有状态机的幂等门面**

从 `result_data.exportStages` 汇总状态；`fileCount` 统计所有 stage 的成员数，`reportTime` 取最大的成功 `completedAt`。接口不调用第二套 uploader，不把运维 `/retry` 当作页面上报，也不因成功制品已清理而重发。明确失败只返回安全错误摘要，不暴露路径、堆栈或原始响应。

- [x] **Step 4: 接入 sender 权限和 POST 路由**

新增 `POST /{interaction_id}/files/report`，依赖 `require_ministry_outbound_sender`；成功使用 200，结果不确定使用 202，制品未就绪/类型不适用使用 409。响应使用 `DataResponse[TestDataFileReportResult]` 和目标 camelCase 字段。

- [x] **Step 5: 运行文件业务完整用例并确认 GREEN**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_file_business_api.py -q`

Expected: PASS。

### Task 4: 实现已关联系统漏洞和候选漏洞查询

**Files:**
- Create: `backend/tests/test_test_data_system_vulnerability_api.py`
- Create: `backend/app/services/test_data_system_vulnerability_service.py`
- Modify: `backend/app/schemas/test_data_interaction.py`
- Modify: `backend/app/api/test_data_interaction.py`

- [x] **Step 1: 写两张漏洞列表失败用例**

已关联列表覆盖五个目标筛选条件、分页、按漏洞 ID 去重和目标字段映射；候选列表覆盖六个目标筛选条件、`ProductVulnerability.vul_id` 模糊查询、部门/资产关系、账号/姓名格式、数字状态/脆弱性级别，并证明候选排除已关联记录。

- [x] **Step 2: 运行查询用例并确认 RED**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_system_vulnerability_api.py -k "list or candidate" -q`

Expected: FAIL，原因是页面漏洞适配服务或路由尚不存在。

- [x] **Step 3: 实现任务关系定位与批量查询**

解析 `order_id_lst`，定位未软删除的 `Task`，通过 `TaskSysVul` 得到当前已关联漏洞集合。用批量预取补齐 `ProductVulnerability`、`SysVulAsset/Asset/Organization`、`DetectionTool` 和 `SsoUser`，避免逐行 N+1。配置类名称回退 `SysVulnerability.vul_name`；nullable 字段保持键并返回 `null`。

- [x] **Step 4: 实现候选查询**

候选从存量 `SysVulnerability` 查询并排除当前任务集合。筛选严格使用文档字段；状态和级别按数字返回；`handlerName` 为 `username/nick_name`，姓名为空时只返回账号。

- [x] **Step 5: 接入两个 viewer GET 路由**

新增 `/{interaction_id}/system-vulnerabilities` 和 `/{interaction_id}/system-vulnerabilities/candidates`，返回统一 `items/total/page/pageSize`。交互不存在返回 404；缺少可关联协议任务时，已关联列表可返回空页，候选列表仍可浏览，但写操作必须返回 409。

- [x] **Step 6: 运行查询用例并确认 GREEN**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_system_vulnerability_api.py -k "list or candidate" -q`

Expected: PASS。

### Task 5: 实现关联与解除关联写操作

**Files:**
- Modify: `backend/tests/test_test_data_system_vulnerability_api.py`
- Modify: `backend/app/services/test_data_system_vulnerability_service.py`
- Modify: `backend/app/schemas/test_data_interaction.py`
- Modify: `backend/app/api/test_data_interaction.py`

- [x] **Step 1: 写关联写操作失败用例**

覆盖空 ID 列表、重复 ID、未知漏洞、仅有 `DetectionTask` 而没有可写 `Task`、多个匹配任务、重复调用幂等、解除只删 `TaskSysVul` 不删漏洞主数据，以及返回 `associatedIds/disassociatedId/total`。

- [x] **Step 2: 运行写操作用例并确认 RED**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_system_vulnerability_api.py -k "associate or disassociate" -q`

Expected: FAIL，原因是写服务或路由尚不存在。

- [x] **Step 3: 实现事务内幂等关联**

对所有匹配的有效 `Task`，只补不存在的 `TaskSysVul`；输入去重但保持首次出现顺序，未知 ID 整体拒绝，避免部分成功。`total` 始终按所有匹配任务的漏洞 ID 去重统计。利用行锁/再次存在性检查避免并发重复。

- [x] **Step 4: 实现解除关联**

删除所有匹配有效任务上指定漏洞的 `TaskSysVul`，不修改 `SysVulnerability`。不存在该关联返回 404；成功返回解除后的去重总数。

- [x] **Step 5: 接入 sender POST/DELETE 路由**

新增 associate 和 DELETE 路由，统一依赖 sender 权限并映射 404/409/422。已有 refresh 路由保留并补齐同等级权限，不改变“不调用漏扫工具、只读取任务结果”的既定语义。

- [x] **Step 6: 运行系统漏洞完整用例并确认 GREEN**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_system_vulnerability_api.py tests/test_test_data_task_refresh_adapter.py -q`

Expected: PASS。

### Task 6: PostgreSQL 真实模型和接口回归

**Files:**
- Modify: `backend/tests/test_additional_ministry_test_data_pg.py`
- Modify only if contract expectations changed: `backend/tests/test_frontend_reachable_resource_contract.py`

- [x] **Step 1: 写 PostgreSQL 集成失败用例**

在隔离 schema 中覆盖组合筛选、真实 `timestamp without time zone` 边界、`TaskSysVul` 多任务去重、候选排除、关联/解除事务和 `FileTransferRecord` 精确方向/事务匹配。

- [x] **Step 2: 运行新增 PG 用例并确认 RED**

Run: `powershell -ExecutionPolicy Bypass -File D:\work\multi-feature_cheng\_hub\scripts\run-feature-backend-pytest.ps1 -FeatureId zheng-protocol-interfaces-5-8-15-24-29-32 tests/test_additional_ministry_test_data_pg.py -k business_api -q`

Expected: 在实现兼容真实 PostgreSQL 前至少一个新增用例失败。

实际：新增 2 个真实 PostgreSQL `business_api` 核心用例首次运行即全部通过，记录为 baseline GREEN；现有实现已兼容真实 PostgreSQL，因此未人为制造 RED。

- [x] **Step 3: 只修正真实数据库兼容问题**

只允许调整 SQL 表达式、显式类型转换、锁和批量预取；不得改变已冻结页面契约，也不得新增关系表来绕过现有任务关系。

实际：baseline GREEN，未发现真实数据库兼容问题，生产代码无需调整。

- [x] **Step 4: 运行 PG 用例并确认 GREEN**

使用 Step 2 相同命令，Expected: PASS。

### Task 7: 完整验证与一次性代码 Review

**Files:**
- Modify only when a finding is confirmed: files changed by Tasks 1-6
- Update progress only: this plan file

- [x] **Step 1: 运行第二个 Tab 聚焦回归**

Run: `..\..\.venv\Scripts\python.exe -m pytest tests/test_test_data_interaction_page_api.py tests/test_test_data_file_business_api.py tests/test_test_data_system_vulnerability_api.py tests/test_test_data_task_refresh_adapter.py tests/test_frontend_reachable_resource_contract.py -q`

Expected: PASS。

Actual: PASS，`84 passed`。

- [x] **Step 2: 运行协议 worker 和 PostgreSQL 回归**

Run: `powershell -ExecutionPolicy Bypass -File D:\work\multi-feature_cheng\_hub\scripts\run-feature-backend-pytest.ps1 -FeatureId zheng-protocol-interfaces-5-8-15-24-29-32 tests/test_ministry_test_data_307_service.py tests/test_additional_ministry_test_data_pg.py -q`

Expected: PASS，证明页面适配没有破坏接口 307、文件状态机和真实数据库行为。

Actual: PASS，`146 passed`。

- [x] **Step 3: 运行静态与改动检查**

Run: `..\..\.venv\Scripts\python.exe -m ruff check app/api/test_data_interaction.py app/schemas/test_data_interaction.py app/services/test_data_interaction_page_service.py app/services/test_data_file_business.py app/services/test_data_system_vulnerability_service.py tests/test_test_data_interaction_page_api.py tests/test_test_data_file_business_api.py tests/test_test_data_system_vulnerability_api.py`

Run: `git diff --check`

并人工确认新增 Python 没有 `%` 格式化、`.format()`、`\\uXXXX` 人类可读字符串或裸 `datetime.now()` 写库。

Actual: Ruff 与 scoped `git diff --check` 均通过；仅有 Git 的 LF/CRLF 工作区提示。

- [x] **Step 4: 只做一轮整体代码 Review**

在 Tasks 1-6 全部完成后，使用 `superpowers:requesting-code-review` 对本计划产生的完整 scoped diff 做一次 review，重点检查契约一致性、权限、文件路径安全、重复发送、并发幂等、N+1 和对既有 307 worker 的回归。不要为每个 Task 分别 review，也不要启动 review loop。

Actual: 已完成唯一一轮整体 review；发现 `2 Important + 1 Minor`，无 Critical。问题分别是读取动作缺少类型复核、详情未解码已保存范围、A.8 查询状态未限制合法值。

- [x] **Step 5: 修复本轮确认的阻断问题并最终验证**

只修复该轮 review 中经核实的 Critical/Important 问题；随后重跑 Steps 1-3。不得再发起第二轮 review。记录剩余非阻断建议，暂停并等待第三个 Tab 的人工确认。

Actual: 三项均经核实后修复；新增动作类型复核、`vulInfoRange` 解码摘要和 A.8 `Literal` 参数约束。最终聚焦回归 `89 passed`，307/PG 回归 `146 passed`，Ruff 与 scoped `git diff --check` 通过。未发起第二轮 review。
