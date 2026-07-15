# 接口 3/4、11/12、17-19、21/22、26/27 前后端联调文档

- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- 前端只调用本文件的普通业务 REST API。
- `/api/ministry/receive`、`/api/ministry/file` 和 `UPSTREAM_*` 是后端协议通道，前端不直接调用。
- 本文件中的“新增/修改”以追加接口开发前的 feature 基线为准。
- 本地系统测试证据见 [REPORT.md](REPORT.md)，不等同于生产部侧联合调试。

## 1. URL 总表

| 资源 | 状态 | Method | URL | 页面用途 |
| --- | --- | --- | --- | --- |
| [工单列表](#work-order-list) | 已有修改 | `GET` | `/api/work-orders` | 接口 3 工单列表 |
| [工单详情](#work-order-detail) | 已有修改 | `GET` | `/api/work-orders/{work_order_id}` | 工单、产品漏洞、系统漏洞一次读取 |
| [工单保存](#work-order-update) | 已有修改 | `PUT` | `/api/work-orders/{work_order_id}` | 保存接口 4 所需处置数据 |
| [工单上报](#work-order-report) | 已有修改 | `POST` | `/api/work-orders/{work_order_id}/report` | 触发接口 4 |
| [工单对账](#work-order-reconcile) | 本 feature 新增 | `POST` | `/api/work-orders/{work_order_id}/report/reconcile` | 仅处理 uncertain，不重发 |
| [任务列表](#task-list) | 已有修改 | `GET` | `/api/tasks` | 接口 11/12 任务列表 |
| [任务详情](#task-detail) | 已有修改 | `GET` | `/api/tasks/{task_id}` | 任务、关联业务、文件记录 |
| [创建产品漏洞任务](#task-create-product) | 本 feature 新增 | `POST` | `/api/tasks/report/product-vul` | 创建接口 11 草稿 |
| [创建口令字典任务](#task-create-password) | 本 feature 新增 | `POST` | `/api/tasks/report/pwd-dict` | 创建接口 12 草稿 |
| [任务保存](#task-update) | 已有修改 | `PUT` | `/api/tasks/{task_id}` | 保存任务可编辑字段 |
| [关联产品漏洞](#task-associations) | 已有修改 | `POST` | `/api/tasks/{task_id}/associate/product-vul` | 接口 11 勾选漏洞 |
| [关联口令字典](#task-associations) | 已有修改 | `POST` | `/api/tasks/{task_id}/associate/pwd-dict` | 接口 12 勾选字典 |
| [解除产品漏洞关联](#task-associations) | 已有修改 | `DELETE` | `/api/tasks/{task_id}/associate/product-vul/{vul_id}` | 解除单条关联 |
| [解除口令字典关联](#task-associations) | 已有修改 | `DELETE` | `/api/tasks/{task_id}/associate/pwd-dict/{dict_id}` | 解除单条关联 |
| [任务上报](#task-report) | 已有修改 | `POST` | `/api/tasks/{task_id}/report` | 按 subtype 触发接口 11/12 |
| [任务对账](#task-reconcile) | 本 feature 新增 | `POST` | `/api/tasks/{task_id}/report/reconcile` | 文件或业务 uncertain 人工裁决 |
| [原始请求](#task-payloads) | 已有修改 | `GET` | `/api/tasks/{task_id}/request-payload` | 查看上报原文 |
| [原始响应](#task-payloads) | 已有修改 | `GET` | `/api/tasks/{task_id}/response-payload` | 查看部侧回执 |
| [测试数据列表](#test-data-list) | 本 feature 新增 | `GET` | `/api/test-data-interactions` | 接口 17/18/19/21/22 状态列表 |
| [测试数据详情](#test-data-detail) | 本 feature 新增 | `GET` | `/api/test-data-interactions/{interaction_id}` | 查看请求、文件、错误和结果 |
| [测试数据重试](#test-data-retry) | 本 feature 新增 | `POST` | `/api/test-data-interactions/{interaction_id}/retry` | 对可重试记录发起新尝试 |
| [统计创建](#statistics-create) | 本 feature 新增 | `POST` | `/api/miit-report/statistics/{interface_no}` | 创建接口 26/27 草稿 |
| [统计列表](#statistics-list) | 本 feature 新增 | `GET` | `/api/miit-report/statistics` | 按接口号查询 |
| [统计详情](#statistics-detail) | 本 feature 新增 | `GET` | `/api/miit-report/statistics/{interface_no}/{record_id}` | 查看草稿、快照和证据 |
| [统计保存](#statistics-update) | 本 feature 新增 | `PUT` | `/api/miit-report/statistics/{interface_no}/{record_id}` | 修改统计周期或上下文 |
| [统计上报](#statistics-report) | 本 feature 新增 | `POST` | `/api/miit-report/statistics/{interface_no}/{record_id}/report` | 触发接口 26/27 |
| [统计对账](#statistics-reconcile) | 本 feature 新增 | `POST` | `/api/miit-report/statistics/{interface_no}/{record_id}/reconcile` | uncertain 人工裁决 |

## 2. 通用响应

工单和任务使用通用响应信封：

```json
{
  "code": 200,
  "msg": "success",
  "data": {}
}
```

工单和任务列表使用分页信封：

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [],
    "total": 0,
    "page_no": 1,
    "page_size": 20
  }
}
```

测试数据和统计资源直接返回业务 JSON，不再套 `DataResponse`。前端必须同时处理 HTTP 状态：

| HTTP | 含义 |
| --- | --- |
| `200` | 成功或已完成 |
| `202` | 网络结果 uncertain，等待人工对账，不得自动重发 |
| `404` | 资源不存在 |
| `409` | 状态冲突、正在处理或必须先对账 |
| `422` | 字段/业务校验失败或部侧明确拒绝 |
| `423` | 统计记录被有效租约锁定 |
| `503` | 发送前失败或依赖不可用 |

## 3. 工单资源：接口 3/4

<a id="work-order-list"></a>
### 3.1 `GET /api/work-orders`

所有查询参数均可选：

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `order_id` | string | 否 | 模糊匹配部侧 orderID |
| `order_sub_type` | integer | 否 | 接口 3 使用 31/32/33/34 |
| `priority` | integer | 否 | 工单优先级 |
| `status` | integer | 否 | 本地处理状态 |
| `handle_method` | integer | 否 | 处置方式 |
| `page` | integer | 否，默认 1 | 最小 1 |
| `page_size` | integer | 否，默认 20 | 1..500 |

Request:

```http
GET /api/work-orders?order_sub_type=31&page=1&page_size=20
```

Response:

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [
      {
        "id": 106,
        "order_id": "1-31-2345022333471111557",
        "order_sub_type": 31,
        "priority": 3,
        "handle_method": 1020,
        "status": 0,
        "dispatch_time": "2026-07-15T20:53:56",
        "report_order_id": null,
        "report_time": null,
        "proc_time": "20260714000000-20260715000000",
        "additional_desc": "additional work order"
      }
    ],
    "total": 1,
    "page_no": 1,
    "page_size": 20
  }
}
```

<a id="work-order-detail"></a>
### 3.2 `GET /api/work-orders/{work_order_id}`

| 参数 | 位置 | 类型 | 必填 |
| --- | --- | --- | --- |
| `work_order_id` | path | integer | 是 |

Request:

```http
GET /api/work-orders/106
```

Response:

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 106,
    "order_id": "1-31-2345022333471111557",
    "order_type": 1,
    "order_sub_type": 31,
    "proc_time": "20260714000000-20260715000000",
    "status": 0,
    "handle_result": null,
    "src_tkt_procer": null,
    "src_tkt_procer_dept": null,
    "request_payload": {},
    "response_payload": null,
    "product_vulnerabilities": [],
    "sys_vulnerabilities": [
      {
        "id": 501,
        "vul_info_id": "ACCEPT-2345022333471111557",
        "vul_info_stat": "9"
      }
    ]
  }
}
```

<a id="work-order-update"></a>
### 3.3 `PUT /api/work-orders/{work_order_id}`

Body 字段均可选，但页面保存时至少发送一个实际变更字段；未知字段会被拒绝。

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `handler_user_id` | string | 否 | 本地处理人 |
| `src_tkt_role` / `dst_tkt_role` | integer 0..10 | 否 | 工单角色 |
| `src_tkt_procer` | string，最长 255 | 否 | 接口 4 上报前必需 |
| `src_tkt_procer_dept` | string，最长 255 | 否 | 接口 4 上报前必需 |
| `trans_id` | string，最长 255 | 否 | 事务标识 |
| `prc_vul_num` / `to_prc_ast_num` / `prc_ast_num` | integer >= 0 | 否 | 处置计数 |
| `ex_rsn_lst` / `ex_rsn_num_lst` | integer[8] | 否 | 原因码及数量固定槽位 |
| `eng_lst` | object | 否 | 扫描器列表 |
| `log_num` | integer >= 0 | 否 | 日志数 |
| `handle_result` | integer enum | 否；接口 4 上报前必需 | 工单结果 |
| `order_desc` | string，最长 2048 | 否 | 结果说明 |
| `product_vul_ids` | integer[] | 否 | 产品漏洞工单关联替换 |

Request:

```json
{
  "src_tkt_procer": "reviewer-a",
  "src_tkt_procer_dept": "security",
  "handle_result": 100,
  "prc_vul_num": 1,
  "to_prc_ast_num": 1,
  "prc_ast_num": 1,
  "ex_rsn_lst": [-1, -1, -1, -1, -1, -1, -1, -1],
  "ex_rsn_num_lst": [0, 0, 0, 0, 0, 0, 0, 0],
  "log_num": 0
}
```

Response: 与 [工单详情](#work-order-detail) 相同，`data` 返回保存后的完整工单及关联数据。

`dst_vul_info_stat` 和 `suc_vul_info_num` 是协议归属字段，页面不得提交：前者保持接口 3 入站请求中的固定十状态槽，后者在接口 4 上报时根据关联 `SysVulnerability.vul_info_stat` 自动派生。提交任一字段或其他未知字段均返回 `422`。接口 4 的目标状态还必须符合请求 subtype `31/32/33/34` 对应的处置工作流。

<a id="work-order-report"></a>
### 3.4 `POST /api/work-orders/{work_order_id}/report`

无 Request body。成功 Response:

```json
{
  "code": 200,
  "msg": "工单回传成功",
  "data": {
    "order_id": "1-41-2345022333471111557",
    "status": 2,
    "report_time": "2026-07-15T20:54:00",
    "ministry_status_code": 0,
    "ministry_status_text": "success."
  }
}
```

<a id="work-order-reconcile"></a>
### 3.5 `POST /api/work-orders/{work_order_id}/report/reconcile`

仅有对账权限的操作者可调用；只允许裁决当前 `uncertain` 尝试。

| 字段 | 类型 | 必填 |
| --- | --- | --- |
| `outcome` | `success` 或 `rejected` | 是 |
| `evidence.orderID` | string | 是 |
| `evidence.observedAt` | ISO datetime | 是 |
| `evidence.source` | string | 是 |
| `evidence.statusCode` | integer | 是 |
| `evidence.statusText` | string | 是 |
| `evidence.responseSummary` 或 `responseReference` | object / string | 至少一个 |
| `evidence.attemptToken` | integer >= 1 | 是 |
| `evidence.leaseToken` | UUID string | 是 |
| `evidence.requestDigest` | 64 位小写 SHA-256 | 是 |
| `evidence.stage` | `business` | 是 |

Request:

```json
{
  "outcome": "success",
  "evidence": {
    "orderID": "1-41-2345022333471111557",
    "observedAt": "2026-07-15T21:00:00+08:00",
    "source": "ministry-query",
    "statusCode": 0,
    "statusText": "success.",
    "responseSummary": {"confirmed": true},
    "attemptToken": 1,
    "leaseToken": "11111111-1111-1111-1111-111111111111",
    "requestDigest": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    "stage": "business"
  }
}
```

Response:

```json
{
  "code": 200,
  "msg": "工单回传对账完成",
  "data": {
    "order_id": "1-41-2345022333471111557",
    "report_status": "success",
    "report_time": "2026-07-15T21:00:00"
  }
}
```

## 4. 任务资源：接口 11/12

<a id="task-list"></a>
### 4.1 `GET /api/tasks`

查询参数全部可选：`order_id`、`tsk_priority`、`order_sub_type`、`tsk_scn`、`task_source`、`reported`、`status`、`dispatch_time_start/end`、`report_time_start/end`、`proc_method`、`page`、`page_size`。接口 11 使用 `order_sub_type=104`，接口 12 使用 `105`。

Request:

```http
GET /api/tasks?order_sub_type=104&page=1&page_size=20
```

Response:

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [
      {
        "id": 268,
        "order_id": "2-104-0732581115327549440",
        "order_type": 2,
        "order_sub_type": "104",
        "tsk_scn": "0",
        "status": "2",
        "status_code": 0,
        "status_text": "success.",
        "report_time": "2026-07-15T20:55:50"
      }
    ],
    "total": 1,
    "page_no": 1,
    "page_size": 20
  }
}
```

<a id="task-detail"></a>
### 4.2 `GET /api/tasks/{task_id}`

Path `task_id` 必填。Response:

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 268,
    "order_id": "2-104-0732581115327549440",
    "order_sub_type": "104",
    "tsk_scn": "0",
    "tsk_priority": "1",
    "tsk_info": "acceptance interface 11",
    "status": "2",
    "period_type": "CUSTOM",
    "file_records": [],
    "product_vul_list": [
      {"id": 9001, "vul_id": "ACCEPT-4997590957588091581"}
    ]
  }
}
```

<a id="task-create-product"></a>
### 4.3 `POST /api/tasks/report/product-vul`

无 body。可选 query `source_work_order_id`，用于复用来源工单 19 位序列。

```http
POST /api/tasks/report/product-vul?source_work_order_id=106
```

Response:

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 268,
    "order_id": "2-104-2345022333471111557",
    "order_sub_type": "104",
    "status": "0"
  }
}
```

<a id="task-create-password"></a>
### 4.4 `POST /api/tasks/report/pwd-dict`

无 query、无 body。Response:

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 269,
    "order_id": "2-105-0732581123372224512",
    "order_sub_type": "105",
    "status": "0"
  }
}
```

<a id="task-update"></a>
### 4.5 `PUT /api/tasks/{task_id}`

Body 字段均可选，但仅允许保存人工处置结果；未知字段返回 `422`。

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `tsk_info` | string | 否 | 页面填写的任务说明 |
| `file_data.poc_file_path` | string | 否；与 `poc_org_vul_id` 同时提交 | 接口 11 可选 POC 的后端可读文件路径 |
| `file_data.poc_org_vul_id` | string | 否；与 `poc_file_path` 同时提交 | 必须等于唯一关联产品漏洞的 `orgVulID` |
| `tsk_proc_indication` | integer | 否 | 任务处置指示 |
| `prc_vul_num` / `prc_pw_num` | integer | 否 | 已处理漏洞数 / 口令字典数 |
| `to_prc_ast_num` / `prc_ast_num` | integer | 否 | 待处理 / 已处理资产数 |
| `ex_rsn_lst` / `ex_rsn_num_lst` | object | 否 | 异常原因及数量 |
| `log_num` | integer | 否 | 日志数 |
| `vul_lst` | object | 否 | 接口 11 产品漏洞结果 |
| `vul_info_lst` | object | 否 | 接口 12 漏洞信息结果 |

`order_id`、`order_type`、`order_sub_type`、平台/组织标识、任务范围、`status`、`status_code`、`status_text`、回执和 `report_time` 均由协议接收或上报流程维护，页面不得覆盖。`file_data` 只接受上表两个 POC 字段；`ministry_upload`、文件 ID、租约、摘要和回执等未知嵌套字段返回 `422`，后端保存 POC 时会保留已有上传证据。

Request:

```json
{
  "tsk_info": "upload selected product vulnerabilities",
  "file_data": {
    "poc_file_path": "D:/approved-poc/CVE-2026-0001.py",
    "poc_org_vul_id": "CVE-2026-0001"
  },
  "tsk_proc_indication": 1,
  "prc_vul_num": 1,
  "to_prc_ast_num": 1,
  "prc_ast_num": 1,
  "ex_rsn_lst": {},
  "ex_rsn_num_lst": {},
  "log_num": 0
}
```

Response:

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 268,
    "order_id": "2-104-0732581115327549440",
    "tsk_info": "upload selected product vulnerabilities",
    "tsk_proc_indication": 1,
    "prc_vul_num": 1,
    "status": "0"
  }
}
```

任务处于 `prepared`、`file_uploading`、`business_uploading`、`file_uncertain`、`business_uncertain` 或 `completed` 时，页面保存返回 `409`，避免修改正在发送或已形成回执证据的数据。

<a id="task-associations"></a>
### 4.6 任务关联接口

产品漏洞 Request:

```json
{"vul_ids": [9001, 9002]}
```

口令字典 Request:

```json
{"dict_ids": [7001, 7002]}
```

成功 Response:

```json
{
  "code": 200,
  "msg": "关联成功",
  "data": {
    "task_id": 268,
    "associated_ids": [9001, 9002]
  }
}
```

DELETE 接口无 body，成功时返回被解除的 `task_id` 与 `vul_id` 或 `dict_id`。

<a id="task-report"></a>
### 4.7 `POST /api/tasks/{task_id}/report`

无 body。后端按任务 subtype 选择接口 11 或 12。

Response:

```json
{
  "code": 200,
  "msg": "任务回传成功",
  "data": {
    "orderID": "2-104-0732581115327549440",
    "statusCode": 0,
    "vulCount": 1,
    "transportOutcome": "success",
    "task_id": 268,
    "status": "2",
    "report_time": "2026-07-15T20:55:50"
  }
}
```

<a id="task-reconcile"></a>
### 4.8 `POST /api/tasks/{task_id}/report/reconcile`

结构与工单对账一致，差异如下：

| 字段 | 必填 | 规则 |
| --- | --- | --- |
| `evidence.stage` | 是 | `file` 或 `business` |
| `evidence.fileID` | 条件必填 | stage=file 必填；stage=business 禁止 |

Request:

```json
{
  "outcome": "rejected",
  "evidence": {
    "orderID": "2-104-0732581115327549440",
    "observedAt": "2026-07-15T21:00:00+08:00",
    "source": "ministry-query",
    "statusCode": 1,
    "statusText": "rejected",
    "responseReference": "ticket-20260715-01",
    "attemptToken": 1,
    "leaseToken": "11111111-1111-1111-1111-111111111111",
    "requestDigest": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    "stage": "business"
  }
}
```

Response:

```json
{
  "code": 200,
  "msg": "任务上报对账完成",
  "data": {
    "task_id": 268,
    "order_id": "2-104-0732581115327549440",
    "upload_status": "rejected",
    "report_time": null
  }
}
```

<a id="task-payloads"></a>
### 4.9 原始请求和响应

两个 GET 均只有必填 path `task_id`，无 body。

```json
{
  "code": 200,
  "msg": "查询成功",
  "data": {
    "orderType": 2,
    "orderSubType": 104,
    "timeStamp": "1784120150",
    "tskReqParams": {},
    "vulLst": {},
    "data": {}
  }
}
```

响应查询的 `data` 为部侧原始回执；没有记录时 `data=null`，HTTP 仍为 200。

## 5. 测试数据资源：接口 17/18/19/21/22

<a id="test-data-list"></a>
### 5.1 `GET /api/test-data-interactions`

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `status` | integer 0..3 | 否 | 状态过滤 |
| `page` | integer >= 1 | 否，默认 1 | 页码 |
| `page_size` | integer 1..200 | 否，默认 20 | 每页数 |

Response:

```json
{
  "items": [
    {
      "id": 264,
      "order_id": "2-307-2338569848626042424",
      "sequence": "2338569848626042424",
      "tst_type": 3,
      "log_type": 1020,
      "order_id_lst": "2-104-2338569848626042424",
      "op_code": 1,
      "tst_proc_rslt": 0,
      "file_data": {},
      "data_content": {},
      "result_data": {},
      "api_time_stamp": "1752500000",
      "status": 1,
      "attempt_count": 1,
      "lease_until": null,
      "next_retry_time": null,
      "file_wait_deadline": null,
      "last_error": null,
      "create_time": "2026-07-15T20:53:58",
      "update_time": "2026-07-15T20:53:58"
    }
  ],
  "total": 1,
  "page": 1,
  "page_size": 20
}
```

<a id="test-data-detail"></a>
### 5.2 `GET /api/test-data-interactions/{interaction_id}`

Path `interaction_id` 必填，无 body。Response 是列表 `items[0]` 的完整结构，不省略 `file_data/data_content/result_data`。

<a id="test-data-retry"></a>
### 5.3 `POST /api/test-data-interactions/{interaction_id}/retry`

Path `interaction_id` 必填，无 body。成功 Response:

```json
{
  "id": 264,
  "order_id": "2-307-2338569848626042424",
  "sequence": "2338569848626042424",
  "tst_type": 3,
  "log_type": 1020,
  "order_id_lst": "2-104-2338569848626042424",
  "op_code": 1,
  "tst_proc_rslt": 0,
  "file_data": {},
  "data_content": {},
  "result_data": {},
  "api_time_stamp": "1752500000",
  "status": 0,
  "attempt_count": 2,
  "lease_until": null,
  "next_retry_time": null,
  "file_wait_deadline": null,
  "last_error": null,
  "create_time": "2026-07-15T20:53:58",
  "update_time": "2026-07-15T21:02:00"
}
```

前端不能编辑部侧原始请求字段；这组资源只提供读取和显式 retry。

## 6. 统计资源：接口 26/27

<a id="statistics-create"></a>
### 6.1 `POST /api/miit-report/statistics/{interface_no}`

| 字段 | 位置 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- | --- |
| `interface_no` | path | 26 或 27 | 是 | 接口号 |
| `procTime` | body | 29 字符串 | 是 | `yyyyMMddHHmmss-yyyyMMddHHmmss` |
| `ctxCode` | body | integer >= 0 | 是 | 接口 26 为 0；接口 27 支持 0/1/2/5/6 |
| `interfaceNo` | body | 26 或 27 | 否 | 若提供必须与 path 一致 |

Request:

```json
{
  "interfaceNo": 27,
  "procTime": "20260712000000-20260714000000",
  "ctxCode": 2
}
```

Response:

```json
{
  "id": 25,
  "interfaceNo": 27,
  "orderID": "1-203-1234567890123456789",
  "sequence": "1234567890123456789",
  "procTime": "20260712000000-20260714000000",
  "ctxCode": 2,
  "platformCode": "CM",
  "orgCode": "187731",
  "status": "draft",
  "statusCode": null,
  "statusText": null,
  "requestPayload": null,
  "responsePayload": null,
  "snapshot": null,
  "stageEvidence": null,
  "attemptCount": 0,
  "currentStage": null,
  "stageStartedAt": null,
  "leaseUntil": null,
  "reportTime": null,
  "updateTime": "2026-07-15T20:55:52"
}
```

<a id="statistics-list"></a>
### 6.2 `GET /api/miit-report/statistics`

| 参数 | 类型 | 必填 |
| --- | --- | --- |
| `interface_no` | 26 或 27 | 是 |
| `offset` | integer >= 0 | 否，默认 0 |
| `limit` | integer 1..100 | 否，默认 50 |

Response:

```json
{
  "items": [
    {
      "id": 25,
      "interfaceNo": 27,
      "orderID": "1-203-1234567890123456789",
      "sequence": "1234567890123456789",
      "procTime": "20260712000000-20260714000000",
      "ctxCode": 2,
      "platformCode": "CM",
      "orgCode": "187731",
      "status": "draft",
      "statusCode": null,
      "statusText": null,
      "requestPayload": null,
      "responsePayload": null,
      "snapshot": null,
      "stageEvidence": null,
      "attemptCount": 0,
      "currentStage": null,
      "stageStartedAt": null,
      "leaseUntil": null,
      "reportTime": null,
      "updateTime": "2026-07-15T20:55:52"
    }
  ],
  "offset": 0,
  "limit": 50,
  "hasMore": false
}
```

<a id="statistics-detail"></a>
### 6.3 `GET /api/miit-report/statistics/{interface_no}/{record_id}`

`interface_no` 和 `record_id` 均为必填 path。Response 为 [统计创建](#statistics-create) 的完整资源结构。

<a id="statistics-update"></a>
### 6.4 `PUT /api/miit-report/statistics/{interface_no}/{record_id}`

`procTime`、`ctxCode` 均可选，但至少提供一个；显式 `null` 被拒绝。

```json
{
  "procTime": "20260713000000-20260715000000",
  "ctxCode": 5
}
```

Response 为更新后的完整资源结构。

<a id="statistics-report"></a>
### 6.5 `POST /api/miit-report/statistics/{interface_no}/{record_id}/report`

无 body。成功 Response:

```json
{
  "id": 25,
  "interfaceNo": 27,
  "orderID": "1-203-1234567890123456789",
  "sequence": "1234567890123456789",
  "procTime": "20260712000000-20260714000000",
  "ctxCode": 2,
  "platformCode": "CM",
  "orgCode": "187731",
  "status": "completed",
  "statusCode": 0,
  "statusText": "success.",
  "requestPayload": {},
  "responsePayload": {},
  "snapshot": {},
  "stageEvidence": {},
  "attemptCount": 1,
  "currentStage": null,
  "stageStartedAt": "2026-07-15T20:55:52",
  "leaseUntil": null,
  "reportTime": "2026-07-15T20:55:53",
  "updateTime": "2026-07-15T20:55:53"
}
```

<a id="statistics-reconcile"></a>
### 6.6 `POST /api/miit-report/statistics/{interface_no}/{record_id}/reconcile`

仅对账权限可调用。

| 字段 | 类型 | 必填 |
| --- | --- | --- |
| `orderID` | string | 是 |
| `statusCode` | integer | 是 |
| `statusText` | string | 否 |
| `chunkResponses` | array | 否 |
| `chunkResponses[].orderID` | string | 数组元素必填 |
| `chunkResponses[].statusCode` | integer | 数组元素必填 |
| `chunkResponses[].statusText` | string | 否 |

Request:

```json
{
  "orderID": "1-203-1234567890123456789",
  "statusCode": 0,
  "statusText": "success.",
  "chunkResponses": [
    {
      "orderID": "1-203-1234567890123456789",
      "statusCode": 0,
      "statusText": "file accepted"
    }
  ]
}
```

Response 为裁决后的完整统计资源；`status` 变为 `completed` 或 `rejected`。

## 7. 前端联调顺序

1. 接口 3：部侧样例进入统一入口后，页面用工单列表/详情确认数据和系统漏洞关联。
2. 页面保存工单处置结果，再触发接口 4；`202` 时只显示“待对账”，禁止自动重复上报。
3. 接口 11/12：创建任务、关联业务数据、保存、上报；上报期间按钮禁用，`409` 表示已有有效租约。
4. 接口 17/18/19/21/22：页面只读状态和结果；仅失败且服务允许时显示 retry。
5. 接口 26/27：先创建/编辑草稿，再上报；详情页展示 `snapshot`、`stageEvidence` 和原始回执。
6. 所有 `uncertain` 对账动作必须由有权限的人工操作，并提交可追溯证据。
