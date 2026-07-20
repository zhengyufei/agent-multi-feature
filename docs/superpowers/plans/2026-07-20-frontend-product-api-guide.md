# Frontend Product API Guide Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 生成一份前端可按 Axure 产品页面查找的接口对接文档，并生成三个高优先级 Tab 的产品/前端/后端契约差距及调整建议。

**Architecture:** 保留原 `URL_REQUEST_RESPONSE.md` 作为历史完整交付件，新文档以 Axure 页面层级为主索引，以当前前端字段和页面动作为硬约束，以当前后端路由/schema 标记支持状态。主文档负责“怎么找、怎么调”，差距文档负责“当前为什么不能调、后端需要补什么”。

**Tech Stack:** Markdown、Axure 离线 HTML、Vue 3 页面源码、FastAPI 路由与 Pydantic schema、PowerShell/rg 文档校验。

---

### Task 1: 固定证据范围和页面/API 总索引

**Files:**
- Read: `_hub/docs/tmp/vul-design_offline/data/document.js`
- Read: `_hub/docs/tmp/vul-design_offline/数据交互.html`
- Read: `features/zheng-device-management/vul/frontend/src/views/vulnreport/DeviceManagement.vue`
- Read: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/supplements/ministry-full-interface-review-20260718/INTERFACE_MATRIX.md`
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/FRONTEND_PRODUCT_API_GUIDE.md`

- [ ] **Step 1: 建立主文档元信息和阅读规则**

写明产品原型、前端基线、后端基线、文档性质，以及四个状态标签：`可联调`、`需扩展`、`缺少接口`、`仅运维使用`。

- [ ] **Step 2: 建立产品页面总目录**

总目录至少包含：工单指令、任务指令、数据交互、常态化上报；每行列出产品位置、前端路由/组件、部侧接口号、业务 API 和支持状态。

- [ ] **Step 3: 建立三个高优先级 Tab 的快速入口**

固定映射：

```text
下级平台日志上报 -> 31（关联 32/33）
测试数据交互 -> 17/18/19/20/21/22
业务统计上报 -> 25/26/27
```

- [ ] **Step 4: 校验接口 20 和 25 已进入索引**

Run:

```powershell
rg -n '接口.?20|接口.?25|下级平台日志上报|测试数据交互|业务统计上报' _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/FRONTEND_PRODUCT_API_GUIDE.md
```

Expected: 三个 Tab 均命中，接口 20 和接口 25 均至少命中一次。

### Task 2: 编写下级平台日志上报章节

**Files:**
- Read: `features/zheng-device-management/vul/frontend/src/views/vulnreport/components/DeviceManagement/SubPlatformLogReport.vue`
- Read: `features/zheng-device-management/vul/backend/app/api/miit_report_device_management_api.py`
- Read: `features/zheng-device-management/vul/backend/app/models/ledger_log.py`
- Read: `features/zheng-device-management/vul/backend/app/core/constants.py`
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/FRONTEND_PRODUCT_API_GUIDE.md`

- [ ] **Step 1: 按页面区域列出字段和动作**

覆盖查询区、列表区、详情区和操作区，并包含发生时间、平台 IP、日志编号、日志类型、日志等级、执行动作、结果、上级事务编号、上报时间和上报编码。

- [ ] **Step 2: 写页面字段到 API 字段映射**

映射表列固定为：中文名称、前端字段、当前 API 字段、类型/枚举、是否满足、说明。

- [ ] **Step 3: 写现有 GET 和 POST 接口卡片**

接口卡片固定顺序：Method/URL、功能说明、查询或请求参数、带中文注释 `jsonc`、合法 JSON、响应字段、响应示例、状态码和页面行为。

- [ ] **Step 4: 标记未支持页面动作**

详情、查看请求/响应和文件下载若无可复用接口，明确标记为 `缺少接口`，不得伪造已实现 URL。

### Task 3: 编写测试数据交互章节

**Files:**
- Read: `features/zheng-device-management/vul/frontend/src/views/vulnreport/components/DeviceManagement/TestDataInteraction.vue`
- Read: `features/zheng-device-management/vul/backend/app/api/test_data_interaction.py`
- Read: `features/zheng-device-management/vul/backend/app/schemas/test_data_interaction.py`
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/FRONTEND_PRODUCT_API_GUIDE.md`

- [ ] **Step 1: 写六种产品测试类型对照表**

完整列出接口 17–22、`tstType=1..6`、中文产品名称、方向、页面主要动作，不遗漏接口 20。

- [ ] **Step 2: 写列表和详情字段映射**

覆盖测试类型、日志类型、执行动作、上级事务编号、接收时间、下发参数、文件、系统漏洞、请求/响应和最后上报时间。

- [ ] **Step 3: 写现有三个资源接口卡片**

覆盖列表、详情、异常重试；将 `/retry` 放在异常处理小节，不放在产品主流程。

- [ ] **Step 4: 写缺少的产品动作说明**

逐项列出下发文件、上报文件、查看请求、查看响应、关联/解除系统漏洞和结果上报所需接口状态。

### Task 4: 编写业务统计上报章节

**Files:**
- Read: `features/zheng-device-management/vul/frontend/src/views/vulnreport/components/DeviceManagement/BusinessStatisticsReport.vue`
- Read: `features/zheng-device-management/vul/backend/app/api/statistics_report.py`
- Read: `features/zheng-device-management/vul/backend/app/schemas/statistics_report.py`
- Read: `features/zheng-device-management/vul/backend/app/services/statistics_report_resource_service.py`
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/FRONTEND_PRODUCT_API_GUIDE.md`

- [ ] **Step 1: 写接口 25/26/27 与产品子 Tab 对照表**

明确指令统计表、台账统计表、系统漏洞统计表，并注明当前前端只展示两个子 Tab、当前后端统计资源主要支持 26/27。

- [ ] **Step 2: 写统计页面字段映射**

覆盖上报时间、上报编号、统计对象、本地系统漏洞数、本地资产数、本地通用漏洞数、字典弱口令数、排查处置资产数、未排查原因分布、上报人和下载文件。

- [ ] **Step 3: 写当前六个统计资源接口卡片**

覆盖创建、列表、详情、修改、上报和对账，并解释页面一次“统计上报”与后端多步资源流程的对应关系。

- [ ] **Step 4: 写异常状态页面行为**

至少覆盖 HTTP `202`、`409`、`422`、`423`、`503`，不能统一描述为成功。

### Task 5: 编写高优先级 Tab 契约差距与调整建议

**Files:**
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/PRIORITY_TABS_API_GAPS.md`

- [ ] **Step 1: 写事实优先级和阅读说明**

明确产品原型和当前前端页面为硬约束；`建议契约` 不代表后端已经实现。

- [ ] **Step 2: 写日志接口差距**

覆盖筛选参数、camelCase/snake_case 映射、枚举冲突、列表主键、详情、请求/响应、文件下载和批量上报结果。

- [ ] **Step 3: 写测试数据接口差距**

覆盖列表筛选、页面详情模型、接口 20、文件动作、请求/响应、漏洞关联/解除、结果上报和异常重试定位。

- [ ] **Step 4: 写统计接口差距**

覆盖接口 25、三类统计映射、页面列表字段、筛选、下载文件、一次操作调用顺序和非成功状态。

- [ ] **Step 5: 为每项建议给出验收条件**

每项固定包含：产品/前端证据、当前现状、影响、建议 Method/URL、建议字段、验收条件。

### Task 6: 验证文档完整性和范围边界

**Files:**
- Verify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/FRONTEND_PRODUCT_API_GUIDE.md`
- Verify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/PRIORITY_TABS_API_GAPS.md`

- [ ] **Step 1: 扫描必要章节和接口号**

Run:

```powershell
rg -n '下级平台日志上报|测试数据交互|业务统计上报|接口.?20|接口.?25|jsonc|合法 JSON|可联调|需扩展|缺少接口' _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/FRONTEND_PRODUCT_API_GUIDE.md _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/PRIORITY_TABS_API_GAPS.md
```

Expected: 所有关键术语均命中。

- [ ] **Step 2: 扫描占位和过度声明**

Run:

```powershell
rg -n 'TBD|TODO|FIXME|待补|待办|生产联调成功|全部可用' _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/FRONTEND_PRODUCT_API_GUIDE.md _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/PRIORITY_TABS_API_GAPS.md
```

Expected: 无命中。

- [ ] **Step 3: 校验 Markdown 相对链接**

逐个解析两份文档中的本地相对链接，确认目标文件存在；Axure、前端、后端和历史文档证据链接均可解析。

- [ ] **Step 4: 核对代码工作区未被修改**

Run:

```powershell
git -C features/zheng-device-management/vul status --short
git -C features/ministry-interfaces-post-merge-review/vul status --short
```

Expected: 两个代码工作区均无本轮产生的修改。

- [ ] **Step 5: 提交文档**

```powershell
git add docs/superpowers/plans/2026-07-20-frontend-product-api-guide.md _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/FRONTEND_PRODUCT_API_GUIDE.md _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/PRIORITY_TABS_API_GAPS.md
git commit -m "docs: add product-oriented frontend API guide"
```
