# 漏洞上报管理：前端产品页面接口对接指南

> 面向前端联调人员，按产品页面查找接口。本文只详细展开本轮最高优先级的三个 Tab；历史全量接口仍见 [URL_REQUEST_RESPONSE.md](./URL_REQUEST_RESPONSE.md)。

## 1. 阅读说明

### 1.1 信息基线

| 类型 | 基线 |
|---|---|
| 产品设计 | `_hub/docs/tmp/vul-design_offline/`，重点页面 `数据交互.html` |
| 前端页面 | `features/zheng-device-management/vul/frontend/`，`master` 提交 `68b615a` |
| 后端接口 | `features/zheng-device-management/vul/backend/` 当前本地 `master` |
| 历史接口文档 | 本目录 `URL_REQUEST_RESPONSE.md` |

产品原型和当前前端页面中的字段、按钮视为必须满足的页面契约。后端现状只用于判断接口是否已经具备，不用于删减页面需求。

### 1.2 状态标签

| 标签 | 含义 |
|---|---|
| `可联调` | 后端已有路由，当前契约可直接调用或只需前端做明确映射 |
| `需扩展` | 后端已有路由，但筛选条件、字段、枚举或返回结构不足 |
| `缺少接口` | 产品页面有明确动作，当前没有可复用的前端业务接口 |
| `仅运维使用` | 供失败恢复或人工处置，不属于产品页面主流程 |

注意：三个 Vue 页面当前均使用静态 mock 数据，没有接入真实请求。因此本文中的“可联调”只表示后端路由存在，不表示页面已经完成联调。

### 1.3 通用约定

- 浏览器访问的业务接口统一以 `/api` 开头。
- 时间示例使用 `YYYY-MM-DD HH:mm:ss`；若接口要求协议时间串，以接口字段说明为准。
- 分页接口优先采用 `page/page_size`；统计资源当前采用 `offset/limit`，前端不得混用。
- 示例中 `jsonc` 代码块用于解释字段，不能直接复制为请求体；紧随其后的“合法 JSON”可直接复制。
- 当前返回命名同时存在 `snake_case` 和 `camelCase`。页面字段映射必须在接口契约中明确，不能依赖口头约定。

## 2. 从产品页面快速找到接口

### 2.1 产品导航

| 产品一级区 | 产品二级区 / Tab | 前端位置 | 部委接口号 | 本文说明 |
|---|---|---|---|---|
| 工单指令 | 系统工单、任务工单等 | 漏洞上报管理相关页面 | 按工单类型 | 通过历史全量文档检索 |
| 任务指令 | 排查、整改、处置等任务 | 漏洞上报管理相关页面 | 按任务类型 | 通过历史全量文档检索 |
| 数据交互 | **下级平台日志上报** | `/vulnreport/device-management` → `SubPlatformLogReport.vue` | **31**，关联 32/33 | 本文第 3 章 |
| 数据交互 | **测试数据交互** | `/vulnreport/device-management` → `TestDataInteraction.vue` | **17/18/19/20/21/22** | 本文第 4 章 |
| 数据交互 | **业务统计上报** | `/vulnreport/device-management` → `BusinessStatisticsReport.vue` | **25/26/27** | 本文第 5 章 |
| 常态化上报 | 资产、漏洞、日志等常态上报 | 漏洞上报管理相关页面 | 按上报类型 | 通过历史全量文档检索 |

三个高优先级页面的共同路由为 `/vulnreport/device-management`，由 `frontend/src/views/vulnreport/DeviceManagement.vue` 切换 Tab。

### 2.2 三个高优先级 Tab 总览

| Tab | 产品接口范围 | 当前前端 | 当前后端 | 联调判断 |
|---|---:|---|---|---|
| 下级平台日志上报 | 31，文件关联 32/33 | 静态列表、静态上报与下载提示 | 已有列表、批量上报 | `需扩展` |
| 测试数据交互 | 17–22（含接口 20） | 静态列表、详情和操作提示 | 已有列表、详情、异常重试 | `需扩展` + `缺少接口` |
| 业务统计上报 | 25–27（含接口 25） | 静态列表，仅展示两个子 Tab | 已有 26/27 资源接口 | `需扩展` + `缺少接口` |

---

## 3. 下级平台日志上报

### 3.1 产品位置与用途

- 产品位置：`漏洞上报管理 → 数据交互 → 下级平台日志上报`
- 前端组件：`frontend/src/views/vulnreport/components/DeviceManagement/SubPlatformLogReport.vue`
- 部委接口：接口 31；文件类日志关联接口 32/33
- 页面目标：查询下级平台日志、查看详情和报文、下载关联文件，并按所选发生时间范围批量上报。

### 3.2 页面区域与动作

| 页面区域 | 页面字段 / 动作 | 对应接口 | 状态 |
|---|---|---|---|
| 查询区 | 发生时间、平台 IP、上报编号、日志类型、执行动作、日志等级、日志结果、上级事务编号、上报时间 | `GET /api/miit-report/device-management/platform-logs` | `需扩展` |
| 列表区 | 日志编号、平台 Hash/IP、上级事务编号、类型/等级/动作/结果、上报时间/编码、日志内容 | 同上 | `需扩展` |
| 操作区 | 选择发生时间开始、结束时间后上报范围内全部可上报日志 | `POST /api/miit-report/device-management/platform-logs/report` | `可联调`，需处理部分失败、并发占用和结果待确认 |
| 详情区 | 查看日志详情 | 无独立前端业务接口 | `缺少接口` |
| 详情区 | 查看原始请求、原始响应 | 无独立前端业务接口 | `缺少接口` |
| 详情区 | 下载文件型日志 | 无页面可直接调用的下载接口 | `缺少接口` |

当前组件的查询、上报和下载都是静态行为，证据位于 `SubPlatformLogReport.vue:281-447`。

页面调用顺序：

| 顺序 | 页面动作 | API | 当前状态 |
|---:|---|---|---|
| 1 | 按查询条件加载日志列表 | `GET /api/miit-report/device-management/platform-logs` | `需扩展` |
| 2 | 打开日志详情 | 当前无接口 | `缺少接口` |
| 3 | 查看原始请求/响应 | 当前无接口 | `缺少接口` |
| 4 | 下载文件型日志 | 当前无接口 | `缺少接口` |
| 5 | 选择发生时间范围并批量上报 | `POST /api/miit-report/device-management/platform-logs/report` | `可联调`；逐条返回成功、失败或待确认 |

### 3.3 页面字段映射

| 中文名称 | 前端字段 | 当前后端字段 | 当前类型 / 枚举 | 是否满足 | 说明 |
|---|---|---|---|---|---|
| 数据库主键 | `id` | `id` | integer | 是 | 仅用于详情、下载等行级操作，不作为批量上报入参 |
| 发生时间 | `occurrenceTime` | `time_stamp` | string | 部分 | 命名不同，且当前无时间筛选 |
| 日志编号 | `logId` | `log_id` | string | 部分 | 需固定映射 |
| 平台 Hash | `platformHash` | `dev_hash` | string | 部分 | 需固定映射 |
| 平台 IP | `platformIp` | `dev_ip` | string | 部分 | 当前无 IP 筛选 |
| 上级事务编号 | `parentTxId` | `order_id` | string | 部分 | 当前可按 `order_id` 筛选 |
| 日志类型 | `logType` | `log_type` | 后端整数 1000–1090 | 否 | 页面静态值和产品分类与后端枚举不一致 |
| 日志等级 | `logLevel` | `log_lvl` | 后端 1/2/3/255 | 否 | 页面展示 8 级 syslog 文本，需确定统一码表 |
| 执行动作 | `logAction` | `op_code` | integer | 部分 | 需提供中文枚举和值映射 |
| 日志结果 | `logResult` | `op_rslt` | integer | 部分 | 需提供中文枚举和值映射 |
| 上报时间 | `reportTime` | 当前记录中的上报时间字段 | datetime | 否 | 当前列表契约未固定字段 |
| 上报编码 | `reportCode` | `report_order_id` | string | 部分 | 页面“上报编号/编码”需统一称呼 |
| 日志内容 | `content` | 日志内容字段 | string/object | 部分 | 需规定详情展示格式和脱敏规则 |

### 3.4 当前接口：分页查询平台日志

**GET** `/api/miit-report/device-management/platform-logs`　`需扩展`

当前查询参数：

| 参数 | 类型 | 必填 | 中文说明 |
|---|---|---|---|
| `log_id` | string | 否 | 日志编号 |
| `order_id` | string | 否 | 上级事务编号 |
| `log_type` | integer | 否 | 日志类型码 |
| `page` | integer | 否 | 页码，默认 1 |
| `page_size` | integer | 否 | 每页数量，默认 20，最大 100 |

页面还需要但当前路由未接收：`occurred_from/occurred_to`、`platform_ip`、`report_order_id`、`log_level`、`op_code`、`op_result`、`reported_from/reported_to`。

请求示例：

```text
GET /api/miit-report/device-management/platform-logs?order_id=TX-20260720-001&log_type=1000&page=1&page_size=20
```

响应结构示例（字段以当前持久化模型为准，联调前需确认实际序列化结果）：

```jsonc
{
  "code": 200,                 // 业务状态码
  "msg": "success",           // 中文或英文提示
  "data": {
    "items": [
      {
        "id": 101,             // 数据库主键；详情、下载等行级操作使用
        "log_id": "LOG-001",  // 日志编号
        "time_stamp": "2026-07-20 10:15:00",
        "dev_hash": "sha256...",
        "dev_ip": "10.10.0.8",
        "order_id": "TX-20260720-001",
        "log_type": 1000,
        "log_lvl": 1,
        "op_code": 1,
        "op_rslt": 1,
        "report_order_id": "RPT-001"
      }
    ],
    "total": 1,
    "page_no": 1,
    "page_size": 20
  }
}
```

合法 JSON：

```json
{"code":200,"msg":"success","data":{"items":[{"id":101,"log_id":"LOG-001","time_stamp":"2026-07-20 10:15:00","dev_hash":"sha256...","dev_ip":"10.10.0.8","order_id":"TX-20260720-001","log_type":1000,"log_lvl":1,"op_code":1,"op_rslt":1,"report_order_id":"RPT-001"}],"total":1,"page_no":1,"page_size":20}}
```

### 3.5 当前接口：按发生时间范围上报平台日志

**POST** `/api/miit-report/device-management/platform-logs/report`　`可联调`

| 请求字段 | 类型 | 必填 | 中文说明 |
|---|---|---|---|
| `startTime` | datetime | 是 | 日志发生时间起点，包含该时刻 |
| `endTime` | datetime | 是 | 日志发生时间终点，包含该时刻；必须晚于 `startTime` |

带注释请求：

```jsonc
{
  "startTime": "2026-07-20T00:00:00", // 发生时间起点，闭区间
  "endTime": "2026-07-20T23:59:59"    // 发生时间终点，闭区间
}
```

合法 JSON：

```json
{"startTime":"2026-07-20T00:00:00","endTime":"2026-07-20T23:59:59"}
```

响应示例：

```jsonc
{
  "code": 200,
  "msg": "平台日志上报成功",
  "data": {
    "status": "completed", // 整批处理状态
    "items": [
      {
        "id": 101, // 本次范围内的日志记录主键
        "status": "completed", // 单条处理状态
        "reportCode": "2-305-202607200001", // 上报编号
        "lastError": null // 失败或待确认原因
      }
    ]
  }
}
```

合法 JSON：

```json
{"code":200,"msg":"平台日志上报成功","data":{"status":"completed","items":[{"id":101,"status":"completed","reportCode":"2-305-202607200001","lastError":null}]}}
```

两个时间必须使用相同的时区形式，且 `startTime` 必须早于 `endTime`。后端按 `ledger_log.time_stamp` 闭区间选择未成功上报、未删除且当前允许上报的全部日志；不接收 `logIds`、`logReqNote`，不设置条数上限。响应逐条返回 `completed`、`uncertain` 或 `failed`，页面不能只根据 HTTP 状态或弹窗文字判断成功。范围内没有可上报日志时返回业务码 `400`；并发占用返回 409，网络结果待确认返回 202。

### 3.6 建议补齐的页面契约

以下 URL 是建议契约，不代表当前已经实现：

| 页面动作 | 建议 Method / URL | 建议返回 |
|---|---|---|
| 日志详情 | `GET /api/miit-report/device-management/platform-logs/{id}` | 页面列表字段、完整日志内容、文件信息、上报状态 |
| 查看请求 | `GET /api/miit-report/device-management/platform-logs/{id}/request` | 已脱敏的请求头和请求体 |
| 查看响应 | `GET /api/miit-report/device-management/platform-logs/{id}/response` | 已脱敏的状态码、响应头和响应体 |
| 下载文件 | `GET /api/miit-report/device-management/platform-logs/{id}/file` | 文件流及标准下载响应头 |
| 逐行结果与部分失败 | 已由当前上报 URL 实现 | 返回 `status` 与 `items[{id,status,reportCode,lastError}]` |

---

## 4. 测试数据交互

### 4.1 产品位置与六种测试类型

- 产品位置：`漏洞上报管理 → 数据交互 → 测试数据交互`
- 前端组件：`frontend/src/views/vulnreport/components/DeviceManagement/TestDataInteraction.vue`
- 部委接口：17–22，**包括接口 20**

| 接口号 | `tstType` | 产品测试类型 | 主要方向 | 页面主要动作 |
|---:|---:|---|---|---|
| 17 | 1 | 预警资产数据下发 | 上级 → 本级 | 详情、查看下发参数、结果上报 |
| 18 | 2 | VPT 系统漏洞定级数据下发 | 上级 → 本级 | 详情、关联/解除系统漏洞、结果上报 |
| 19 | 3 | 漏管台账日志查询请求 | 上级 → 本级 | 查看请求/响应、结果上报 |
| **20** | **4** | **VPT 文件下发** | 上级 → 本级 | 下发文件、详情、结果上报 |
| 21 | 5 | 系统漏洞查询 | 上级 → 本级 | 详情、查看请求/响应、结果上报 |
| 22 | 6 | 系统漏洞组合查询 | 上级 → 本级 | 详情、查看请求/响应、上报文件、结果上报 |

### 4.2 页面动作与当前支持状态

| 页面区域 | 页面字段 / 动作 | 当前接口 | 状态 |
|---|---|---|---|
| 查询区 | 测试类型、日志类型、执行动作、上级事务编号、接收时间 | `GET /api/test-data-interactions` | `需扩展` |
| 列表区 | 测试类型、日志类型、执行动作、上级事务编号、接收时间 | 同上 | `需扩展` |
| 详情区 | 下发参数、文件、系统漏洞、请求、响应、最后成功上报时间 | `GET /api/test-data-interactions/{id}` | `需扩展` |
| 异常处置 | 对失败或卡住记录重新执行 | `POST /api/test-data-interactions/{id}/retry` | `仅运维使用` |
| 操作区 | 下发文件、上报文件 | 无页面业务接口 | `缺少接口` |
| 操作区 | 更新、关联、解除系统漏洞 | 无页面业务接口 | `缺少接口` |
| 操作区 | 提交当前交互结果 | 无页面业务接口 | `缺少接口` |

当前组件的列表、详情和全部操作均为静态实现，证据位于 `TestDataInteraction.vue:298-494`。

页面调用顺序：

| 顺序 | 页面动作 | API | 当前状态 |
|---:|---|---|---|
| 1 | 按测试类型等条件加载列表 | `GET /api/test-data-interactions` | `需扩展` |
| 2 | 打开当前交互详情 | `GET /api/test-data-interactions/{id}` | `需扩展` |
| 3 | 查看请求/响应或处理文件 | 当前无页面业务接口 | `缺少接口` |
| 4 | 关联/解除系统漏洞 | 当前无页面业务接口 | `缺少接口` |
| 5 | 提交处理结果 | 当前无页面业务接口 | `缺少接口` |

`POST /api/test-data-interactions/{id}/retry` 只在异常处置时由运维另行调用，不插入上述产品主流程。

### 4.3 页面字段映射

| 中文名称 | 前端字段 | 当前后端字段 | 是否满足 | 说明 |
|---|---|---|---|---|
| 记录主键 | `id` | `id` | 是 | 详情和异常重试使用 |
| 测试类型 | `testType` | `tst_type` | 部分 | 需按 1–6 映射中文类型 |
| 日志类型 | `logType` | `log_type` | 部分 | 仅部分测试类型存在 |
| 执行动作 | `execAction` | `op_code` | 部分 | 需补充码表 |
| 上级事务编号 | `parentTxnId` | `order_id_lst` | 部分 | 不应误映射为当前交互自身 `order_id` |
| 接收时间 | `receiveTime` | `create_time` | 部分 | 需明确时区与展示格式 |
| 下发参数 | 页面详情对象 | `data_content` | 部分 | 当前为通用 JSON，缺少稳定页面 schema |
| 文件信息 | 页面文件对象 | `file_data` | 部分 | 需给出文件 ID、名称、状态、下载能力 |
| 系统漏洞 | 页面漏洞表格 | `data_content` / `result_data` 中的类型相关内容 | 否 | 当前没有六种类型统一的漏洞列表字段，也没有关联/解除接口 |
| 原始请求 | 页面请求详情 | 当前无固定页面字段 | 否 | 需要独立脱敏读取接口 |
| 原始响应 | 页面响应详情 | 当前无固定页面字段 | 否 | 需要独立脱敏读取接口 |
| 处理结果 | 页面状态/结果 | `result_data`、`tst_proc_rslt` | 部分 | 需形成可展示字段 |
| 最后成功上报时间 | `lastReportTime` | 当前无固定字段 | 否 | 页面明确要求 |

### 4.4 当前接口：测试交互列表

**GET** `/api/test-data-interactions`　`需扩展`

当前只支持 `status`、`page`、`page_size`。页面还需要 `tst_type`、`log_type`、`op_code`、`order_id_lst`、`received_from`、`received_to`。

请求示例：

```text
GET /api/test-data-interactions?status=1&page=1&page_size=20
```

响应示例：

```jsonc
{
  "items": [
    {
      "id": 301,
      "order_id": "LOCAL-301",                  // 当前交互编号
      "tst_type": 4,                             // 接口 20：VPT 文件下发
      "log_type": null,
      "order_id_lst": "UPSTREAM-20260720-01",   // 页面“上级事务编号”
      "op_code": 1,
      "file_data": {"fileId": "F-001"},
      "status": 1,
      "create_time": "2026-07-20T10:00:00"
    }
  ],
  "total": 1,
  "page": 1,
  "page_size": 20
}
```

合法 JSON：

```json
{"items":[{"id":301,"order_id":"LOCAL-301","tst_type":4,"log_type":null,"order_id_lst":"UPSTREAM-20260720-01","op_code":1,"file_data":{"fileId":"F-001"},"status":1,"create_time":"2026-07-20T10:00:00"}],"total":1,"page":1,"page_size":20}
```

### 4.5 当前接口：详情与异常重试

**GET** `/api/test-data-interactions/{interaction_id}`　`需扩展`

| 参数 | 位置 | 类型 | 必填 | 中文说明 |
|---|---|---|---|---|
| `interaction_id` | path | integer | 是 | 测试数据交互记录主键 |

返回 `TestDataInteractionRead` 的完整记录，包括 `file_data`、`data_content`、`result_data` 和错误/重试信息。当前这些字段是通用 JSON，前端无法仅凭字段名确定不同 `tstType` 的详情布局；联调前需为六种类型各冻结一份完整样例。

带注释响应：

```jsonc
{
  "id": 301,                              // 记录主键
  "order_id": "LOCAL-301",             // 当前交互事务编号
  "sequence": "1",                     // 协议序列号
  "tst_type": 4,                         // 测试类型；4 对应接口 20
  "log_type": null,                      // 日志类型；不适用时为空
  "order_id_lst": "UPSTREAM-20260720-01", // 上级事务编号
  "op_code": 1,                          // 执行动作码
  "tst_proc_rslt": null,                 // 测试处理结果码
  "file_data": {"fileId": "F-001"},   // 文件证据；结构随类型变化
  "data_content": {"target": "VPT"},  // 下发参数；结构随类型变化
  "result_data": null,                   // 当前处理结果
  "api_time_stamp": "20260720100000",
  "status": 1,                           // 当前处理状态码
  "attempt_count": 0,                    // 已执行次数
  "lease_until": null,
  "next_retry_time": null,
  "file_wait_deadline": null,
  "last_error": null,
  "create_time": "2026-07-20T10:00:00",
  "update_time": "2026-07-20T10:00:00"
}
```

合法 JSON：

```json
{"id":301,"order_id":"LOCAL-301","sequence":"1","tst_type":4,"log_type":null,"order_id_lst":"UPSTREAM-20260720-01","op_code":1,"tst_proc_rslt":null,"file_data":{"fileId":"F-001"},"data_content":{"target":"VPT"},"result_data":null,"api_time_stamp":"20260720100000","status":1,"attempt_count":0,"lease_until":null,"next_retry_time":null,"file_wait_deadline":null,"last_error":null,"create_time":"2026-07-20T10:00:00","update_time":"2026-07-20T10:00:00"}
```

状态行为：HTTP 200 展示详情；HTTP 404 提示“记录不存在或已删除”并返回列表。通用 JSON 字段不能直接当作稳定页面契约。

**POST** `/api/test-data-interactions/{interaction_id}/retry`　`仅运维使用`

路径参数同详情接口，无请求体。该接口只允许重试失败记录或租约已过期的运行中记录，不对应产品页面的“上报”按钮，也不能代替文件、漏洞关联或结果上报接口。响应仍是完整的 `TestDataInteractionRead`；下例展示重试后关键状态，未列字段与上方详情响应一致。

带注释响应：

```jsonc
{
  "id": 301,                              // 记录主键
  "order_id": "LOCAL-301",             // 当前交互事务编号
  "tst_type": 4,                         // 测试类型
  "status": 0,                           // 已重置为待处理
  "attempt_count": 0,                    // 重试计数重新开始
  "next_retry_time": "2026-07-20T10:31:00", // 下一次执行时间
  "last_error": null                     // 原错误已转入重试证据并清空
}
```

合法 JSON：

```json
{"id":301,"order_id":"LOCAL-301","tst_type":4,"status":0,"attempt_count":0,"next_retry_time":"2026-07-20T10:31:00","last_error":null}
```

状态行为：HTTP 200 表示已重新排队，页面应显示“已进入待处理”；HTTP 404 表示记录不存在；HTTP 409 表示记录当前不可重试，例如状态不是失败/租约过期、文件清理中或失败证据已清理，页面应展示后端 `detail`，不得提示重试成功。

### 4.6 建议补齐的页面契约

以下 URL 是建议契约，不代表当前已经实现：

| 页面动作 | 建议 Method / URL | 建议请求 / 返回重点 |
|---|---|---|
| 查看请求 | `GET /api/test-data-interactions/{id}/request` | 已脱敏的原始请求 |
| 查看响应 | `GET /api/test-data-interactions/{id}/response` | 已脱敏的原始响应 |
| 下载下发文件 | `GET /api/test-data-interactions/{id}/files/{file_id}` | 文件流、文件名、校验值 |
| 上传/上报文件 | `POST /api/test-data-interactions/{id}/files` | multipart 文件、文件用途、校验值 |
| 关联系统漏洞 | `POST /api/test-data-interactions/{id}/system-vulnerabilities` | 漏洞 ID 列表、操作人 |
| 解除关联 | `DELETE /api/test-data-interactions/{id}/system-vulnerabilities/{vul_id}` | 删除结果、剩余关联数 |
| 结果上报 | `POST /api/test-data-interactions/{id}/report` | 本次处理结果；返回成功、失败或受理中状态 |

---

## 5. 业务统计上报

### 5.1 产品位置与三类统计

- 产品位置：`漏洞上报管理 → 数据交互 → 业务统计上报`
- 前端组件：`frontend/src/views/vulnreport/components/DeviceManagement/BusinessStatisticsReport.vue`
- 部委接口：25–27，**包括接口 25**

| 接口号 | 产品子 Tab | 当前前端 | 当前后端 |
|---:|---|---|---|
| **25** | **指令统计表** | 有静态页面 | `缺少接口` |
| 26 | 台账统计表 | 有静态页面 | 已有统计资源接口 |
| 27 | 系统漏洞统计表 | 产品要求，但当前前端未展示此子 Tab | 已有统计资源接口 |

### 5.2 页面字段和操作

产品页面要求至少展示：上报时间、上报编号、指令/台账统计对象、本地系统漏洞数、本地资产数、本地通用漏洞数、字典弱口令数、排查处置资产数、未排查原因分布、上报人和下载文件。

| 页面动作 | 当前接口 | 状态 |
|---|---|---|
| 查询历史统计记录 | `GET /api/miit-report/statistics?interface_no=26|27` | `需扩展` |
| 选择时间范围并生成统计 | `POST /api/miit-report/statistics/{interface_no}` | 26/27 `可联调`，25 `缺少接口` |
| 查看详情 | `GET /api/miit-report/statistics/{interface_no}/{record_id}` | 26/27 `可联调` |
| 修改草稿 | `PUT /api/miit-report/statistics/{interface_no}/{record_id}` | 26/27 `可联调` |
| 上报 | `POST /api/miit-report/statistics/{interface_no}/{record_id}/report` | 26/27 `可联调` |
| 人工对账 | `POST /api/miit-report/statistics/{interface_no}/{record_id}/reconcile` | `仅运维使用` |
| 下载统计文件 | 无页面下载接口 | `缺少接口` |

当前组件仍为静态 mock，且只展示“指令统计表上报”和“台账统计表上报”两个子 Tab；产品要求的系统漏洞统计表不能从契约中删除。

页面调用顺序：

| 顺序 | 页面动作 | API | 当前状态 |
|---:|---|---|---|
| 1 | 按统计类型和查询条件加载历史记录 | `GET /api/miit-report/statistics` | 26/27 `需扩展`；25 `缺少接口` |
| 2 | 选择统计时间范围并生成统计草稿 | `POST /api/miit-report/statistics/{interface_no}` | 26/27 `可联调`；25 `缺少接口` |
| 3 | 必要时检查详情或修改草稿 | `GET/PUT /api/miit-report/statistics/{interface_no}/{record_id}` | 26/27 `可联调` |
| 4 | 使用草稿 `id` 执行上报 | `POST /api/miit-report/statistics/{interface_no}/{record_id}/report` | 26/27 `可联调` |
| 5 | 下载统计文件 | 当前无页面下载接口 | `缺少接口` |

因此页面一次“统计上报”至少需要编排第 2、4 步；列表、详情和下载不能用静态成功提示代替。

### 5.3 当前资源字段与页面差距

| 中文名称 | 前端字段 | 当前 API 字段路径 | 类型 / 枚举 | 是否满足 | 说明 |
|---|---|---|---|---|---|
| 记录主键 | `id` | `id` | integer | 是 | 详情、修改、上报使用 |
| 统计类型 | 当前子 Tab | `interfaceNo` | 26/27 | 部分 | 当前后端不支持接口 25；当前前端缺系统漏洞统计子 Tab |
| 上报时间 | `reportTime` | `reportTime` | datetime/null | 部分 | 草稿阶段为空，完成上报后才有值 |
| 上报编号 | `reportNo` | `orderID` | string | 是 | 创建草稿时生成 |
| 指令对象 | `instructionObject` | 当前无字段 | string | 否 | 接口 25 整条资源链缺失 |
| 台账对象 | `ledgerObject` | `snapshot.tasStaObj.taskType/logType` | object | 部分 | 需冻结合并展示规则和中文码表 |
| 本地系统漏洞数量 | `localSysVulnCount` | `snapshot.statistics.numVulInfo` | integer | 部分 | 字段含义需与产品口径最终确认 |
| 本地资产数量 | `localAssetCount` | `snapshot.statistics.astNum` | integer | 是 | 页面显示整数 |
| 本地通用漏洞数量 | `localCommonVulnCount` | `snapshot.statistics.vulNum` | integer | 部分 | 需确认是否等同产品“通用漏洞”口径 |
| 字典弱口令数量 | `dictWeakPwdCount` | `snapshot.statistics.pwdNum` | integer | 是 | 页面显示整数 |
| 排查处置资产数量 | `disposalAssetCount` | `snapshot.statistics.prcAstNum` | integer | 是 | 页面显示整数 |
| 未排查原因及数量分布 | `uninspectReasonDistribution` | `snapshot.statistics.exRsnLst` + `snapshot.statistics.exRsnNumLst` | 两个定长 integer[] | 部分 | 前端需按相同下标和中文原因码表组合展示 |
| 上报人 | `reporter` | 当前资源响应无字段 | string | 否 | 当前序列化结果未返回上报人 |
| 下载文件 | 下载按钮 | 当前无字段和下载 URL | file | 否 | 需新增有权限校验的下载接口 |
| 统计时间范围 | 上报弹窗 `timeRange` | `procTime` | 29 字符协议串 | 部分 | 前端需把起止时间编码为协议串 |
| 上下文编码 | 当前页面无直接字段 | `ctxCode` | non-negative integer | 部分 | 需明确页面默认值和中文码表 |
| 业务状态 | 页面状态与按钮 | `status` | `received/draft/reporting/failed/rejected/uncertain/completed` | 部分 | 当前页面未展示真实状态 |
| 请求 / 响应报文 | 详情区 | `requestPayload/responsePayload` | object/null | 部分 | 展示前必须统一脱敏 |
| 阶段证据 | 无产品字段 | `stageEvidence` | object/null | 不适用 | `仅运维使用`，不直接暴露给产品页面 |

### 5.4 当前六个统计资源接口

| Method / URL | 用途 | 主要输入 |
|---|---|---|
| `POST /api/miit-report/statistics/{interface_no}` | 创建统计草稿和快照 | `interface_no=26|27`、`procTime`、`ctxCode` |
| `GET /api/miit-report/statistics` | 查询统计资源列表 | `interface_no`、`offset`、`limit` |
| `GET /api/miit-report/statistics/{interface_no}/{record_id}` | 查看统计详情 | 接口号、记录 ID |
| `PUT /api/miit-report/statistics/{interface_no}/{record_id}` | 修改草稿统计范围/上下文 | `procTime`、`ctxCode` 至少一项 |
| `POST /api/miit-report/statistics/{interface_no}/{record_id}/report` | 执行上报 | 无请求体 |
| `POST /api/miit-report/statistics/{interface_no}/{record_id}/reconcile` | 人工确认不确定结果 | 对账状态和说明，需权限 |

六个接口复用以下统计资源响应字段：

| 字段 | 类型 | 中文说明 |
|---|---|---|
| `id` | integer | 统计资源主键 |
| `interfaceNo` | 26/27 | 当前支持的部委接口号 |
| `orderID` / `sequence` | string | 上报事务编号与协议序列号 |
| `procTime` / `ctxCode` | string / integer | 统计时间范围与上下文编码 |
| `platformCode` / `orgCode` | string / string/null | 平台和机构编码 |
| `status` | string | 资源状态，见 5.11 |
| `statusCode` / `statusText` | integer/null / string/null | 部委返回码及说明 |
| `snapshot` | object/null | 创建草稿时固化的统计快照 |
| `requestPayload` / `responsePayload` | object/null | 实际上报报文；页面展示前必须脱敏 |
| `stageEvidence` | object/null | 运维阶段证据，不直接展示给普通页面用户 |
| `attemptCount` | integer | 上报尝试次数 |
| `currentStage` / `stageStartedAt` / `leaseUntil` | string/null | 当前执行阶段及租约信息 |
| `reportTime` / `updateTime` | datetime/null | 成功上报时间和资源更新时间 |

### 5.5 创建统计草稿

**POST** `/api/miit-report/statistics/{interface_no}`　26/27 `可联调`，25 `缺少接口`

| 字段 | 类型 | 必填 | 中文说明 |
|---|---|---|---|
| `interface_no` | path integer | 是 | 当前只允许 26 或 27 |
| `interfaceNo` | integer | 否 | 请求体中的接口号；若传入应与路径一致 |
| `procTime` | string | 是 | 29 字符的统计时间范围协议串 |
| `ctxCode` | integer | 是 | 统计上下文编码，非负整数 |

带注释请求：

```jsonc
{
  "interfaceNo": 26,                     // 台账统计表
  "procTime": "20260701000000-20260719235959", // 统计起止时间
  "ctxCode": 1                           // 上下文编码
}
```

合法 JSON：

```json
{"interfaceNo":26,"procTime":"20260701000000-20260719235959","ctxCode":1}
```

响应示例：

```jsonc
{
  "id": 501,
  "interfaceNo": 26,
  "orderID": "1-202-202607200000000001",
  "sequence": "202607200000000001",
  "procTime": "20260701000000-20260719235959",
  "ctxCode": 1,
  "platformCode": "PLATFORM-A",
  "status": "draft",                    // 草稿尚未上报
  "snapshot": {
    "statistics": {
      "numVulInfo": -1,
      "astNum": -1,
      "vulNum": -1,
      "pwdNum": -1,
      "prcAstNum": -1,
      "exRsnLst": [-1, -1, -1, -1, -1, -1, -1, -1],
      "exRsnNumLst": [0, 0, 0, 0, 0, 0, 0, 0]
    },
    "tasStaObj": {"taskType": "108:1", "logType": "103:1"}
  },
  "attemptCount": 0,
  "currentStage": null,
  "reportTime": null
}
```

合法 JSON：

```json
{"id":501,"interfaceNo":26,"orderID":"1-202-202607200000000001","sequence":"202607200000000001","procTime":"20260701000000-20260719235959","ctxCode":1,"platformCode":"PLATFORM-A","status":"draft","snapshot":{"statistics":{"numVulInfo":-1,"astNum":-1,"vulNum":-1,"pwdNum":-1,"prcAstNum":-1,"exRsnLst":[-1,-1,-1,-1,-1,-1,-1,-1],"exRsnNumLst":[0,0,0,0,0,0,0,0]},"tasStaObj":{"taskType":"108:1","logType":"103:1"}},"attemptCount":0,"currentStage":null,"reportTime":null}
```

响应为 5.4 所述统计资源。HTTP 200 表示草稿创建成功；HTTP 409 表示状态或资源冲突；HTTP 422 表示接口号、时间范围、上下文编码或额外字段不合法。前端只有收到 200 和资源 `id` 后才能进入上报步骤。

### 5.6 查询统计资源列表

**GET** `/api/miit-report/statistics?interface_no=26&offset=0&limit=20`　`需扩展`

| 查询参数 | 类型 | 必填 | 中文说明 |
|---|---|---|---|
| `interface_no` | 26/27 | 是 | 当前统计接口号 |
| `offset` | integer | 否 | 从第几条记录开始，默认 0 |
| `limit` | integer | 否 | 返回条数，默认 50，最大 100 |

无请求体。当前返回 `items/offset/limit/hasMore`，没有 `total`；页面若需要页码和总数，应扩展总数或明确采用“加载更多”。当前筛选只支持接口号，尚未覆盖页面所需的上报时间、上报编号、上报人和状态。

带注释响应：

```jsonc
{
  "items": [
    {
      "id": 501,                    // 统计资源主键
      "interfaceNo": 26,            // 台账统计
      "orderID": "1-202-202607200000000001",
      "status": "draft",          // 当前为草稿
      "snapshot": {"statistics": {"astNum": -1}} // 其余公共字段见 5.4
    }
  ],
  "offset": 0,
  "limit": 20,
  "hasMore": false                 // 是否还有下一批数据
}
```

合法 JSON：

```json
{"items":[{"id":501,"interfaceNo":26,"orderID":"1-202-202607200000000001","status":"draft","snapshot":{"statistics":{"astNum":-1}}}],"offset":0,"limit":20,"hasMore":false}
```

HTTP 200 展示列表；HTTP 422 表示接口号或分页参数不合法。空列表是正常结果，不应提示请求失败。

### 5.7 查看统计资源详情

**GET** `/api/miit-report/statistics/{interface_no}/{record_id}`　`可联调`

| 路径参数 | 类型 | 中文说明 |
|---|---|---|
| `interface_no` | 26/27 | 统计接口号，必须与记录类型一致 |
| `record_id` | integer | 统计资源主键 |

无请求体。HTTP 200 返回一条完整统计资源，字段和 JSON 结构见 5.4、5.5；HTTP 404 表示记录不存在或接口号不匹配；HTTP 422 表示路径参数不合法。详情页可显示业务字段和已脱敏报文，不应直接展示 `stageEvidence`。

### 5.8 修改统计草稿

**PUT** `/api/miit-report/statistics/{interface_no}/{record_id}`　`可联调`

路径参数同详情接口。请求体至少包含一个字段，显式传 `null` 或额外字段均会被拒绝。

| 请求字段 | 类型 | 必填 | 中文说明 |
|---|---|---|---|
| `procTime` | string | 二选一 | 29 字符统计时间范围协议串 |
| `ctxCode` | integer | 二选一 | 非负统计上下文编码 |

带注释请求：

```jsonc
{
  "procTime": "20260701000000-20260720235959", // 新统计时间范围
  "ctxCode": 2                                  // 新上下文编码
}
```

合法 JSON：

```json
{"procTime":"20260701000000-20260720235959","ctxCode":2}
```

HTTP 200 返回更新后的完整统计资源，结构见 5.4、5.5；HTTP 404 表示记录不存在；HTTP 409 表示当前状态不允许修改；HTTP 422 表示请求体为空、显式 `null`、字段非法或含额外字段。前端不得在 409/422 时覆盖原页面数据。

### 5.9 执行统计上报

**POST** `/api/miit-report/statistics/{interface_no}/{record_id}/report`　`可联调`

路径参数同详情接口，无请求体。页面一次“统计上报”对应后端至少两步：先创建草稿，再使用返回的 `id` 上报。若产品要求一次点击完成，前端需要编排两次请求，或后端新增组合接口并明确幂等规则。

响应为更新后的完整统计资源，字段见 5.4；其中 `status`、`statusCode`、`statusText`、`reportTime` 和 `attemptCount` 决定页面结果。HTTP 200 表示获得确定结果；HTTP 202 表示结果不确定；HTTP 404 表示记录不存在；HTTP 409 表示状态冲突或重复操作；HTTP 422 表示部委拒绝或请求非法；HTTP 423 表示记录被其他上报占用；HTTP 503 表示外部调用失败。

### 5.10 人工对账不确定结果

**POST** `/api/miit-report/statistics/{interface_no}/{record_id}/reconcile`　`仅运维使用`

路径参数同详情接口，并要求具备部委对账权限。该接口只处理需要人工确认的不确定状态，不属于产品页面正常上报流程。

| 请求字段 | 类型 | 必填 | 中文说明 |
|---|---|---|---|
| `orderID` | string | 是 | 被确认的部委事务编号 |
| `statusCode` | integer | 是 | 人工核实后的非负部委状态码 |
| `statusText` | string | 否 | 状态说明 |
| `chunkResponses` | object[] | 否 | 文件分块响应；元素包含 `orderID/statusCode/statusText` |

带注释请求：

```jsonc
{
  "orderID": "1-202-202607200000000001", // 待对账事务编号
  "statusCode": 0,                 // 人工确认的部委结果码
  "statusText": "人工确认成功",
  "chunkResponses": null           // 无分块响应时为空
}
```

合法 JSON：

```json
{"orderID":"1-202-202607200000000001","statusCode":0,"statusText":"人工确认成功","chunkResponses":null}
```

HTTP 200 返回对账后的完整统计资源；HTTP 403 表示当前用户无对账权限；HTTP 404 表示记录不存在；HTTP 409 表示记录不处于可对账状态或证据不匹配；HTTP 422 表示请求字段非法；HTTP 423 表示资源被占用。产品页面不应暴露此按钮。

### 5.11 状态码与页面行为

| HTTP 状态 | 典型含义 | 页面行为 |
|---:|---|---|
| 200 | 已获得确定结果 | 按响应中的 `status` 展示完成或业务结果 |
| 202 | 上报结果不确定 / 仍需确认 | 显示“处理中/待确认”，允许刷新，不能提示成功 |
| 409 | 状态冲突或重复操作 | 提示刷新当前记录，禁止盲目重试 |
| 422 | 部委拒绝或请求校验失败 | 展示可理解的失败原因，保留记录供修正 |
| 423 | 记录被其他处理占用 | 提示稍后刷新，不重复提交 |
| 503 | 外部服务或上报失败 | 展示失败并保留重试入口，不能提示成功 |

### 5.12 建议补齐的页面契约

以下为建议，不代表当前已经实现：

| 缺口 | 建议调整 |
|---|---|
| 接口 25 缺失 | 将 `StatisticsInterfaceNo`、创建/查询/详情/修改/上报链路扩展到 25，并定义指令统计快照 schema |
| 三类统计字段无法直接展示 | 为列表返回稳定的页面摘要字段：`reportTime/reportNo/statisticsType/statisticsObject/reporter/status/fileAvailable` |
| 筛选不足 | 列表增加统计类型、上报时间范围、上报编号、上报人、状态筛选 |
| 下载缺失 | 增加 `GET /api/miit-report/statistics/{interface_no}/{record_id}/file` |
| 一次点击对应多步资源操作 | 明确由前端编排“创建 → 上报”，或新增幂等组合接口；两种方案只能选定一种作为正式契约 |

---

## 6. 联调顺序与验收口径

建议按以下顺序联调，避免页面先接入后反复改字段：

1. 冻结三类页面字段映射和枚举码表，尤其是日志类型/等级以及 `snake_case` 与 `camelCase`。
2. 先补齐三个列表接口的查询条件和稳定响应，让页面真实展示数据。
3. 接入详情、请求/响应查看和文件下载/上传。
4. 接入批量日志上报、测试结果上报、统计“创建 → 上报”流程。
5. 验证 202、409、422、423、503 等非成功状态，取消页面统一“成功”提示。

完成联调至少满足：

- 产品页面每个查询项都实际参与请求，并能影响查询结果。
- 每个列表字段都有稳定响应字段和中文枚举，不依赖 mock 数据。
- 每个按钮都有明确 API，或被清晰标记为当前版本不开放；不能保留假成功提示。
- 接口 20（VPT 文件下发）和接口 25（指令统计表）有真实可验证的业务链路。
- 请求/响应详情完成统一脱敏，下载接口校验当前用户是否有权访问该记录。
- 上报类操作能区分全部成功、部分成功、失败、拒绝、处理中和结果不确定。

## 7. 相关资料

- 历史全量请求/响应文档：[URL_REQUEST_RESPONSE.md](./URL_REQUEST_RESPONSE.md)
- Axure 离线原型：`_hub/docs/tmp/vul-design_offline/start.html`
- 主页面层级：`_hub/docs/tmp/vul-design_offline/数据交互.html`
- 前端路由：`features/zheng-device-management/vul/frontend/src/router/index.js:170-175`
- 三个页面组件：`features/zheng-device-management/vul/frontend/src/views/vulnreport/components/DeviceManagement/`
- 日志后端路由：`features/zheng-device-management/vul/backend/app/api/miit_report_device_management_api.py:753-783`
- 测试数据后端路由：`features/zheng-device-management/vul/backend/app/api/test_data_interaction.py:11-77`
- 统计后端路由：`features/zheng-device-management/vul/backend/app/api/statistics_report.py:50-148`
