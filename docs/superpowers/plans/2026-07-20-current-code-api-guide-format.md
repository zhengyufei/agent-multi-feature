# Current-Code API Guide Formatting Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 新建一份采用参考格式、只反映当前代码实现的完整业务 API 基线文档，同时保持原 `URL_REQUEST_RESPONSE.md` 不变。

**Architecture:** 以旧文档的 Method/URL、参数和示例为内容输入，以 `master@68b615a` 后端路由/schema/service 为事实校验，以参考文档的“业务模块 → 中文接口名 → Method/URL → 参数表 → 示例 → 备注”结构重排。新文档独立生成，产品匹配和建议契约不进入当前事实基线。

**Tech Stack:** Markdown、PowerShell、Python JSON 解析器（Codex bundled runtime）、Git。

---

### Task 1: 固定原文档和接口清单

**Files:**
- Read: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/URL_REQUEST_RESPONSE.md`
- Read: `_hub/docs/平台接口文档.md`
- Read: `features/zheng-device-management/vul/backend/app/api/*.py`

- [ ] **Step 1: 记录原文档 Git blob**

Run:

```powershell
git hash-object _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/URL_REQUEST_RESPONSE.md
```

Expected: 输出一个 40 位 blob SHA；在最终验证中再次运行并要求一致。

- [ ] **Step 2: 提取旧文档 Method/URL 清单**

Run:

```powershell
rg -o '`(GET|POST|PUT|DELETE) /api/[^` ]+' _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/URL_REQUEST_RESPONSE.md
```

Expected: 能提取工单、任务、策略、安全设备、平台事件/状态/日志/文件、测试数据和统计资源 URL。

- [ ] **Step 3: 核对参考文档结构**

Run:

```powershell
rg -n '^#{1,4} |^\*\*(GET|POST|PUT|DELETE)\*\*|^\*\*请求参数\*\*|^\*\*响应示例\*\*' _hub/docs/平台接口文档.md
```

Expected: 确认参考文档以中文模块和中文接口名作为标题，Method/URL 位于接口卡片正文。

### Task 2: 生成当前代码接口基线文档

**Files:**
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/CURRENT_CODE_API_GUIDE.md`
- Do not modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/URL_REQUEST_RESPONSE.md`

- [ ] **Step 1: 写文档元信息和模块目录**

文档开头明确代码基线 `master@68b615a`、内容性质“当前实现”、原始内容来源和禁止混入的产品建议。目录按以下顺序：

```text
工单资源
任务资源
策略协商
安全设备指令
平台事件
平台状态
平台日志
平台文件
测试数据交互
统计资源
公共响应和前端处理约定
```

- [ ] **Step 2: 重排全部接口卡片**

每个接口固定写成：

````markdown
### N、中文接口名称

**GET** `/api/example`

**功能说明**

当前代码中的实际用途。

**查询参数**

| 参数 | 类型 | 必填 | 中文说明 |
|---|---|---|---|

**请求示例**

```text
GET /api/example?page=1
```

**响应字段**

| 字段 | 类型 | 中文说明 |
|---|---|---|

**响应示例（带注释）**

```jsonc
{"code": 200} // 当前业务状态码
```

**可复制 JSON**

```json
{"code": 200}
```
````

Method、URL、参数名、字段名和状态语义必须来自旧文档并经当前代码校验，不引用 `FRONTEND_PRODUCT_API_GUIDE.md` 的建议字段。

- [ ] **Step 3: 合并旧文档的追加章节**

将旧文档第 12 章的工单、任务、测试数据和统计资源分别并入对应一级业务模块。重复路由只保留一张接口卡片，并在卡片中合并当前实现的完整参数和响应说明。

- [ ] **Step 4: 写公共响应和状态说明**

只记录当前代码存在的 `DataResponse`、`DataPageResponse`、资源直返响应、HTTP/业务状态区别及前端处理约定，不写产品目标或未来统一格式。

### Task 3: 验证内容等价和示例有效

**Files:**
- Verify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/CURRENT_CODE_API_GUIDE.md`
- Verify unchanged: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/URL_REQUEST_RESPONSE.md`

- [ ] **Step 1: 比较 Method/URL 集合**

从旧文档和新文档提取并规范化所有 `/api/...` Method/URL，忽略示例查询值和重复项；新文档必须覆盖旧文档中的当前业务 URL，任何差异都要回到代码确认，不能直接补造。

- [ ] **Step 2: 校验合法 JSON**

使用 bundled Python 提取全部 `json` fenced block 并逐个调用 `json.loads`。

Expected: 解析失败数为 0。

- [ ] **Step 3: 扫描格式和占位内容**

Run:

```powershell
rg -n '占位|未完成章节|缺少接口|建议契约|建议 URL' _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/CURRENT_CODE_API_GUIDE.md
```

Expected: 无命中。

- [ ] **Step 4: 确认原文档和代码工作区未改**

Run:

```powershell
git status --short -- _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/URL_REQUEST_RESPONSE.md
git -C features/zheng-device-management/vul status --short
git -C features/ministry-interfaces-post-merge-review/vul status --short
```

Expected: 三项均无输出，并且原文档 blob 与 Task 1 一致。

### Task 4: 提交交付文件

**Files:**
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/CURRENT_CODE_API_GUIDE.md`

- [ ] **Step 1: 只暂存计划和新文档**

```powershell
git add docs/superpowers/plans/2026-07-20-current-code-api-guide-format.md _hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/CURRENT_CODE_API_GUIDE.md
git diff --cached --name-only
```

Expected: 只出现上述两个路径；如果计划已经单独提交，则只出现新文档。

- [ ] **Step 2: 提交**

```powershell
git commit -m "docs: add current-code API integration guide"
```

Expected: 提交成功，且不包含前端、后端、Axure 或原始接口文档修改。
