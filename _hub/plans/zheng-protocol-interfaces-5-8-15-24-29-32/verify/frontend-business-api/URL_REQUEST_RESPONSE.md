# 部侧接口3-8、11-12、15、17-19、21-22、24、26-27、29-32前后端业务 API 交付件

- 后端交付分支：`codex/20260713/zheng-ministry-interfaces-3-4-11-12-17-19-21-22-26-27`
- 历史分析基线：本地 `master@391e516`；当前可复跑版本由 [EVIDENCE](../EVIDENCE.md) 的 run ID 固定
- 前端基础地址：`${VITE_APP_BASE_API}`，下列 URL 均包含后端 `/api` 前缀
- 鉴权：页面登录后携带 `Authorization: Bearer <token>`
- 边界：前端不调用 `/api/ministry/receive`、协议兼容直连接口或部侧 `UPSTREAM_*` URL
- 说明：每个 URL 都独立列出参数、Request 和 Response，不要求读者跳转到其他接口补全结构

## 1. 前后端业务 URL 总表（不含部侧协议接口）

本表及其“新增、直接复用、复用但调整”统计只计算浏览器前端调用的后端业务 API，不包含 `/api/ministry/*`、协议兼容直连接口、`UPSTREAM_*` 或 `/provinceAPI/*` 部侧协议通道。

| 部委接口 | Method | URL | 状态 | 页面动作 |
| --- | --- | --- | --- | --- |
| 3/5 | `GET` | [`/api/work-orders`](#api-work-orders-list) | **本 feature 新增并扩展** | 系统/产品漏洞工单列表 |
| 3/5 | `GET` | [`/api/work-orders/{work_order_id}`](#api-work-orders-detail) | **本 feature 新增并扩展** | 系统/产品漏洞工单详情 |
| 3/5 | `PUT` | [`/api/work-orders/{work_order_id}`](#api-work-orders-update) | **本 feature 新增并扩展** | 保存工单处置结果 |
| 4/6 | `POST` | [`/api/work-orders/{work_order_id}/report`](#api-work-orders-report) | **本 feature 新增并扩展** | 回传系统/产品漏洞工单结果 |
| 7/11/12 | `GET` | [`/api/tasks`](#api-tasks-list) | **复用但调整** | 预警/上传任务列表 |
| 7/11/12 | `GET` | [`/api/tasks/{task_id}`](#api-tasks-detail) | **复用但调整** | 预警/上传任务详情 |
| 7/8/11/12 | `PUT` | [`/api/tasks/{task_id}`](#api-tasks-update) | **复用但调整** | 保存任务处置或上传数据 |
| 8/11/12 | `POST` | [`/api/tasks/{task_id}/report`](#api-tasks-report) | **本 feature 新增并扩展** | 回传预警结果或上报上传任务 |
| 15 | `GET` | [`/api/miit-report/device-management/policy`](#api-policy-get) | **已有复用，内部数据衔接修改** | 读取策略 |
| 16 | `POST` | [`/api/miit-report/device-management/policy`](#api-policy-save) | **已有复用，不改URL** | 保存并向部侧发起策略协商；发送 `dataSubType=302` |
| 15 | `GET` | [`/api/miit-report/device-management/policy/history`](#api-policy-history) | **已有复用，不改URL** | 协商历史 |
| 24 | `GET` | [`/api/detection-tools/registered-search`](#api-detection-tools-registered-search) | **已有复用，不改URL** | 查看安全设备和 `req_act` |
| 29 | `GET` | [`/api/miit-report/device-management/platform-events`](#api-platform-events-list) | **已有复用，不改URL** | 事件列表 |
| 29 | `POST` | [`/api/miit-report/device-management/platform-event`](#api-platform-event-create) | **已有复用，内部证据修改** | 填写并上报事件 |
| 30 | `GET` | [`/api/miit-report/device-management/monitor-data`](#api-monitor-data-get) | **已有复用，不改URL** | 读取平台状态 |
| 30 | `POST` | [`/api/miit-report/device-management/monitor-data?is_report=0`](#api-monitor-data-save) | **已有复用，不改URL** | 保存状态 |
| 30 | `POST` | [`/api/miit-report/device-management/monitor-data?is_report=1`](#api-monitor-data-report) | **已有复用，不改URL** | 上报状态 |
| 31 | `GET` | [`/api/miit-report/device-management/platform-logs`](#api-platform-logs-list) | **新增** | 日志列表和详情数据 |
| 31 | `POST` | [`/api/miit-report/device-management/platform-logs/report`](#api-platform-logs-report) | **修改** | 按发生时间范围上报日志 |
| 32 | `GET` | [`/api/miit-report/device-management/report-files`](#api-report-files-list) | **已有复用，不改URL** | 文件列表 |
| 32 | `POST` | [`/api/miit-report/device-management/report-files/upload`](#api-report-files-upload) | **已有复用，不改URL** | 上传并保存文件 |
| 32 | `DELETE` | [`/api/miit-report/device-management/report-files/{report_file_id}`](#api-report-files-delete) | **已有复用，不改URL** | 删除未上报文件 |
| 32 | `POST` | [`/api/miit-report/device-management/report-files/{report_file_id}/report`](#api-report-files-report) | **已有复用，内部链路修改** | 上报元数据和文件分片 |
| 4 | `POST` | [`/api/upload`](#work-order-file-upload) | **已有不动** | 上传工单处置附件 |
| 4 | `POST` | [`/api/work-orders/{work_order_id}/report/reconcile`](#work-order-reconcile) | **新增** | 对账 uncertain 上报结果 |
| 11 | `POST` | [`/api/tasks/report/product-vul`](#task-create-product) | **新增** | 创建产品漏洞上传草稿 |
| 12 | `POST` | [`/api/tasks/report/pwd-dict`](#task-create-password) | **新增** | 创建口令字典上传草稿 |
| 11 | `GET` | [`/api/tasks/{task_id}/associated-product-vuls`](#task-associated-product-list) | **已有修改** | 查询已选产品漏洞 |
| 12 | `GET` | [`/api/tasks/{task_id}/associated-pwd-dicts`](#task-associated-password-list) | **已有修改** | 查询已选口令字典 |
| 11 | `POST` | [`/api/tasks/{task_id}/associate/product-vul`](#task-associate-product) | **已有修改** | 关联产品漏洞 |
| 12 | `POST` | [`/api/tasks/{task_id}/associate/pwd-dict`](#task-associate-password) | **已有修改** | 关联口令字典 |
| 11 | `DELETE` | [`/api/tasks/{task_id}/associate/product-vul/{vul_id}`](#task-disassociate-product) | **已有修改** | 解除产品漏洞关联 |
| 12 | `DELETE` | [`/api/tasks/{task_id}/associate/pwd-dict/{dict_id}`](#task-disassociate-password) | **已有修改** | 解除口令字典关联 |
| 11/12 | `POST` | [`/api/tasks/{task_id}/report/reconcile`](#task-reconcile) | **新增** | 对账 uncertain 上报结果 |
| 11/12 | `GET` | [`/api/tasks/{task_id}/request-payload`](#task-payloads) | **已有修改** | 查看上报原文 |
| 11/12 | `GET` | [`/api/tasks/{task_id}/response-payload`](#task-payloads) | **已有修改** | 查看部侧回执 |
| 17-19/21/22 | `GET` | [`/api/test-data-interactions`](#test-data-list) | **新增** | 测试数据交互列表 |
| 17-19/21/22 | `GET` | [`/api/test-data-interactions/{interaction_id}`](#test-data-detail) | **新增** | 测试数据交互详情 |
| 17-19/21/22 | `POST` | [`/api/test-data-interactions/{interaction_id}/retry`](#test-data-retry) | **新增** | 重试可重试记录 |
| 26/27 | `POST` | [`/api/miit-report/statistics/{interface_no}`](#statistics-create) | **新增** | 创建统计草稿 |
| 26/27 | `GET` | [`/api/miit-report/statistics`](#statistics-list) | **新增** | 查询统计记录 |
| 26/27 | `GET` | [`/api/miit-report/statistics/{interface_no}/{record_id}`](#statistics-detail) | **新增** | 查看统计详情和快照 |
| 26/27 | `PUT` | [`/api/miit-report/statistics/{interface_no}/{record_id}`](#statistics-update) | **新增** | 保存统计周期和上下文 |
| 26/27 | `POST` | [`/api/miit-report/statistics/{interface_no}/{record_id}/report`](#statistics-report) | **新增** | 上报统计数据 |
| 26/27 | `POST` | [`/api/miit-report/statistics/{interface_no}/{record_id}/reconcile`](#statistics-reconcile) | **新增** | 对账 uncertain 上报结果 |

本文件是提供给前端的统一交付入口，按 `Method + URL` 唯一列出45个实际前后端接口：新增20个、直接复用11个、复用但调整14个。它既包含原接口5/6、7/8、15、24、29-32，也包含本轮追加的接口3/4、11/12、17-19、21/22、26/27；相同资源统一合并到 `/api/work-orders` 和 `/api/tasks`，不再按部侧接口号重复计数。

## 2. 接口5/6：产品漏洞工单

<a id="api-work-orders-list"></a>
### 2.1 `GET /api/work-orders`

**参数**

| 位置 | 参数 | 必填 | 类型/默认值 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Query | `order_id` | 否 | `string` | 指令ID，模糊查询 |
| Query | `order_sub_type` | 否 | `integer` | `11` 产品漏洞验证，`12` 产品漏洞修复 |
| Query | `priority` | 否 | `integer` | 工单优先级 |
| Query | `status` | 否 | `integer` | `0`待处理、`1`处理中、`2`已完成、`3`已驳回 |
| Query | `handle_method` | 否 | `integer` | 处置方式编码 |
| Query | `page` | 否 | `integer`，默认 `1`，最小 `1` | 页码 |
| Query | `page_size` | 否 | `integer`，默认 `20`，范围 `1..500` | 每页数量 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/work-orders?order_id=1-11-&order_sub_type=11&priority=1&status=0&handle_method=1&page=1&page_size=20
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [{
      "id": 9,
      "order_id": "1-11-2026071100000000001",
      "order_sub_type": 11,
      "priority": 1,
      "handle_method": 1,
      "status": 0,
      "dispatch_time": "2026-07-11T18:00:00",
      "report_order_id": null,
      "report_time": null,
      "proc_time": "20260711000000-20260712000000",
      "additional_desc": "产品漏洞验证"
    }],
    "total": 1,
    "page_no": 1,
    "page_size": 20
  }
}
```

<a id="api-work-orders-detail"></a>
### 2.2 `GET /api/work-orders/{work_order_id}`

**参数**

| 位置 | 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Path | `work_order_id` | 是 | `integer` | 工单数据库主键 |
| Query | - | - | - | 无 Query 参数 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/work-orders/9
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 9,
    "order_id": "1-11-2026071100000000001",
    "order_type": 1,
    "order_sub_type": 11,
    "source_platform": "MIIT",
    "target_platform": "LOCAL",
    "org_code": "110000",
    "isp_code": "01",
    "dispatch_time": "2026-07-11T18:00:00",
    "effective_start_time": "2026-07-11T00:00:00",
    "effective_end_time": "2026-07-12T00:00:00",
    "priority": 1,
    "handle_method": 1,
    "dispatcher_user_id": "miit-user",
    "handler_user_id": "42",
    "target_status": [1],
    "local_product_vul_count": 1,
    "tkt_ast_num": 1,
    "attachment": null,
    "coverage_rate": "100",
    "additional_desc": "产品漏洞验证",
    "product_vul_scope_desc": "指定产品漏洞",
    "handle_result": 0,
    "order_desc": "本地验证完成",
    "vul_info_range": null,
    "vul_range": null,
    "pw_dict_range": null,
    "src_tkt_role": 1,
    "dst_tkt_role": 2,
    "src_tkt_procer": "tester@example.com,Tester,13800000000",
    "src_tkt_procer_dept": "Security",
    "ex_rsn_lst": null,
    "ex_rsn_num_lst": null,
    "dst_vul_info_stat": null,
    "suc_vul_info_num": null,
    "dst_vul_stat": [1],
    "suc_vul_num": [1],
    "prc_vul_num": 1,
    "prc_pw_num": -1,
    "to_prc_ast_num": 0,
    "prc_ast_num": 1,
    "log_num": 0,
    "proc_time": "20260711000000-20260712000000",
    "time_perd": null,
    "timeout_ratio": "0",
    "dispatch_params": null,
    "handle_cycle": null,
    "repeat_cycle": null,
    "exec_count": 1,
    "total_count": 1,
    "handle_deadline": "2026-07-12T00:00:00",
    "attack_interaction_count": 1,
    "original_payload": "{\"orderID\":\"1-11-2026071100000000001\"}",
    "response_payload": null,
    "exploit_original_payload": "request payload",
    "exploit_response_payload": "response payload",
    "exp_custom_keywords": "target,port",
    "vpt_mod_id": null,
    "trans_id": "TRANS-001",
    "status": 0,
    "status_code": 0,
    "status_text": "success",
    "sign": null,
    "api_time_stamp": "20260711180000",
    "file_data": null,
    "report_order_id": null,
    "report_time": null,
    "create_time": "2026-07-11T18:00:01",
    "update_time": "2026-07-11T18:30:00",
    "product_vulnerabilities": [{
      "id": 101,
      "vul_id": "PV-001",
      "vul_name": "示例产品漏洞"
    }]
  }
}
```

**Response 404**

```json
{"detail":"Work order not found"}
```

<a id="api-work-orders-update"></a>
### 2.3 `PUT /api/work-orders/{work_order_id}`

**参数**

| 位置 | 参数 | 必填 | 类型/约束 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Header | `Content-Type` | 是 | `application/json` | 请求体类型 |
| Path | `work_order_id` | 是 | `integer` | 工单数据库主键 |
| Body | `handler_user_id` | 否 | `string/null` | 处置人用户ID |
| Body | `src_tkt_procer` | 否 | `string/null` | 处置人信息 |
| Body | `src_tkt_procer_dept` | 否 | `string/null` | 处置部门 |
| Body | `handle_result` | 否 | `integer/null`，范围 `0..2` | 处置结果 |
| Body | `order_desc` | 否 | `string/null`，最大2048 | 工单说明 |
| Body | `prc_vul_num` | 否；接口6上报前必填 | `integer/null`，范围 `0..9999` | 已处置产品漏洞数量 |
| Body | `dst_vul_stat` | 否；接口6上报前必填 | `integer[11]/null` | 固定对应状态码 `0..10` 的11个槽位；目标状态槽填该状态码，未使用槽填 `-1` |
| Body | `suc_vul_num` | 否；接口6上报前必填 | `integer[11]/null` | 每槽 `-1..9999`；与 `dst_vul_stat` 同序，目标状态槽填成功数量，未使用槽填 `-1` |
| Body | `attack_interaction_count` | 否 | `integer/null`，范围 `1..10` | 攻击交互次数 |
| Body | `exploit_original_payload` | 否 | `string/null` | 漏洞利用原始消息 |
| Body | `exploit_response_payload` | 否 | `string/null` | 漏洞利用返回消息 |
| Body | `exp_custom_keywords` | 否 | `string/null`，最大4096 | EXP可变关键字 |
| Body | `product_vul_ids` | 否 | `integer[]/null`，最多99个唯一ID | 关联产品漏洞数据库主键；传入时整体替换关联 |

所有 Body 字段均可选，但至少应提交一个实际需要修改的字段。

**Request**

```http
PUT /api/work-orders/9
Authorization: Bearer <token>
Content-Type: application/json

{
  "handler_user_id": "42",
  "src_tkt_procer": "tester@example.com,Tester,13800000000",
  "src_tkt_procer_dept": "Security",
  "handle_result": 0,
  "order_desc": "本地验证完成",
  "prc_vul_num": 1,
  "dst_vul_stat": [-1,1,-1,-1,-1,-1,-1,-1,-1,-1,-1],
  "suc_vul_num": [-1,1,-1,-1,-1,-1,-1,-1,-1,-1,-1],
  "attack_interaction_count": 1,
  "exploit_original_payload": "request payload",
  "exploit_response_payload": "response payload",
  "exp_custom_keywords": "target,port",
  "product_vul_ids": [101]
}
```

**Response 200**

```json
{
  "code": 200,
  "msg": "工单保存成功",
  "data": {
    "id": 9,
    "order_id": "1-11-2026071100000000001",
    "order_type": 1,
    "order_sub_type": 11,
    "handler_user_id": "42",
    "src_tkt_procer": "tester@example.com,Tester,13800000000",
    "src_tkt_procer_dept": "Security",
    "handle_result": 0,
    "order_desc": "本地验证完成",
    "prc_vul_num": 1,
    "dst_vul_stat": [-1,1,-1,-1,-1,-1,-1,-1,-1,-1,-1],
    "suc_vul_num": [-1,1,-1,-1,-1,-1,-1,-1,-1,-1,-1],
    "attack_interaction_count": 1,
    "exploit_original_payload": "request payload",
    "exploit_response_payload": "response payload",
    "exp_custom_keywords": "target,port",
    "status": 0,
    "report_order_id": null,
    "report_time": null,
    "product_vulnerabilities": [{"id":101,"vul_id":"PV-001","vul_name":"示例产品漏洞"}]
  }
}
```

上述11个槽位顺序固定为产品漏洞状态码 `0,1,2,3,4,5,6,7,8,9,10`。接口6还会校验目标状态必须与接口5原始 `dstVulStat` 一致，并校验目标槽成功数量不大于 `prc_vul_num`；因此不能缩短数组、重排槽位或用空数组代替。

<a id="api-work-orders-report"></a>
### 2.4 `POST /api/work-orders/{work_order_id}/report`

**参数**

| 位置 | 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Path | `work_order_id` | 是 | `integer` | 已完成页面保存的工单主键 |
| Query | - | - | - | 无 Query 参数 |
| Body | - | - | - | POST 无请求体 |

**Request**

```http
POST /api/work-orders/9/report
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "工单回传成功",
  "data": {
    "order_id": "1-21-2026071100000000001",
    "status": 2,
    "report_time": "2026-07-11T19:30:00",
    "ministry_status_code": 0,
    "ministry_status_text": "success"
  }
}
```

接口5的 `1-11-*` 转为接口6的 `1-21-*`；`1-12-*` 转为 `1-22-*`。

## 3. 接口7/8：产品漏洞预警任务

<a id="api-tasks-list"></a>
### 3.1 `GET /api/tasks`

**参数**

| 位置 | 参数 | 必填 | 类型/默认值 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Query | `order_id` | 否 | `string` | 指令ID，模糊查询 |
| Query | `tsk_priority` | 否 | `string` | 任务优先级 |
| Query | `order_sub_type` | 否 | `string` | 本场景使用 `101` |
| Query | `tsk_scn` | 否 | `string` | 任务场景 |
| Query | `task_source` | 否 | `string` | 任务来源 |
| Query | `reported` | 否 | `boolean` | `true`已上报，`false`未上报 |
| Query | `status` | 否 | `string` | `0`未上报，`2`已上报 |
| Query | `dispatch_time_start` | 否 | `string`，ISO时间 | 下发开始时间 |
| Query | `dispatch_time_end` | 否 | `string`，ISO时间 | 下发结束时间 |
| Query | `report_time_start` | 否 | `string`，ISO时间 | 上报开始时间 |
| Query | `report_time_end` | 否 | `string`，ISO时间 | 上报结束时间 |
| Query | `proc_method` | 否 | `string` | 处置方式 |
| Query | `page` | 否 | `integer`，默认 `1` | 页码 |
| Query | `page_size` | 否 | `integer`，默认 `20`，范围 `1..500` | 每页数量 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/tasks?order_sub_type=101&reported=false&status=0&page=1&page_size=20
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [{
      "id": 8,
      "order_id": "2-101-2026071100000000001",
      "order_type": 2,
      "order_sub_type": "101",
      "source_platform": "MIIT",
      "target_platform": "LOCAL",
      "org_code": "110000",
      "isp_code": "01",
      "ctx_code": "1",
      "tsk_scn": "2",
      "seq": 1,
      "rng": "1",
      "tsk_priority": "1",
      "tsk_info": "产品漏洞预警任务",
      "trans_id": "TRANS-101",
      "proc_method": "1",
      "ast_unit_num": 1,
      "tsk_vul_num": 1,
      "tsk_ast_num": 1,
      "vul_info_range": null,
      "proc_time": "20260711000000-20260712000000",
      "perd": null,
      "unit": null,
      "eng_lst": null,
      "time_perd": null,
      "tsk_proc_indication": null,
      "prc_vul_num": -1,
      "prc_pw_num": -1,
      "to_prc_ast_num": -1,
      "prc_ast_num": -1,
      "ex_rsn_lst": null,
      "ex_rsn_num_lst": null,
      "log_num": -1,
      "vul_lst": null,
      "vul_info_lst": null,
      "file_data": null,
      "proc_time_range": null,
      "sign": null,
      "api_time_stamp": "20260711180000",
      "status": "0",
      "status_code": 0,
      "status_text": "success",
      "task_source": "ministry",
      "dispatch_time": "2026-07-11T18:00:00",
      "report_time": null,
      "create_time": "2026-07-11T18:00:01",
      "update_time": "2026-07-11T18:00:01",
      "is_deleted": false,
      "vpt_mod_id": null,
      "src_tkt_role": 1,
      "dst_tkt_role": 2,
      "dst_vul_info_stat": null,
      "tkt_sla": null,
      "request_payload": null,
      "response_payload": null
    }],
    "total": 1,
    "page_no": 1,
    "page_size": 20
  }
}
```

<a id="api-tasks-detail"></a>
### 3.2 `GET /api/tasks/{task_id}`

**参数**

| 位置 | 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Path | `task_id` | 是 | `integer` | 任务数据库主键 |
| Query | - | - | - | 无 Query 参数 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/tasks/8
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 8,
    "order_id": "2-101-2026071100000000001",
    "order_type": 2,
    "order_sub_type": "101",
    "source_platform": "MIIT",
    "target_platform": "LOCAL",
    "org_code": "110000",
    "isp_code": "01",
    "ctx_code": "1",
    "tsk_scn": "2",
    "seq": 1,
    "rng": "1",
    "tsk_priority": "1",
    "tsk_info": "产品漏洞预警任务",
    "trans_id": "TRANS-101",
    "proc_method": "1",
    "ast_unit_num": 1,
    "tsk_vul_num": 1,
    "tsk_ast_num": 1,
    "vul_info_range": null,
    "proc_time": "20260711000000-20260712000000",
    "perd": null,
    "unit": null,
    "eng_lst": null,
    "time_perd": null,
    "tsk_proc_indication": null,
    "prc_vul_num": -1,
    "prc_pw_num": -1,
    "to_prc_ast_num": -1,
    "prc_ast_num": -1,
    "ex_rsn_lst": null,
    "ex_rsn_num_lst": null,
    "log_num": -1,
    "vul_lst": null,
    "vul_info_lst": null,
    "file_data": null,
    "proc_time_range": null,
    "sign": null,
    "api_time_stamp": "20260711180000",
    "status": "0",
    "status_code": 0,
    "status_text": "success",
    "task_source": "ministry",
    "dispatch_time": "2026-07-11T18:00:00",
    "report_time": null,
    "create_time": "2026-07-11T18:00:01",
    "update_time": "2026-07-11T18:00:01",
    "is_deleted": false,
    "vpt_mod_id": null,
    "src_tkt_role": 1,
    "dst_tkt_role": 2,
    "dst_vul_info_stat": null,
    "tkt_sla": null,
    "request_payload": null,
    "response_payload": null,
    "file_records": []
  }
}
```

<a id="api-tasks-update"></a>
### 3.3 `PUT /api/tasks/{task_id}`

**参数**

| 位置 | 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Header | `Content-Type` | 是 | `application/json` | 请求体类型 |
| Path | `task_id` | 是 | `integer` | 任务数据库主键 |
| Body | `order_sub_type` | 否 | `string/null` | 任务类型 |
| Body | `source_platform` / `target_platform` | 否 | `string/null` | 来源/目标平台 |
| Body | `org_code` / `isp_code` / `ctx_code` | 否 | `string/null` | 组织、运营商、业务编码 |
| Body | `tsk_scn` / `rng` / `tsk_priority` | 否 | `string/null` | 场景、范围、优先级 |
| Body | `seq` | 否 | `integer/null` | 序列号 |
| Body | `tsk_info` / `trans_id` / `proc_method` | 否 | `string/null` | 任务说明、传输ID、处置方式 |
| Body | `ast_unit_num` | 否 | `integer/null` | 资产单元数 |
| Body | `task_source` | 否 | `string/null` | 任务来源 |
| Body | `file_data` | 否 | `object/null` | 文件信息 |
| Body | `sign` / `api_time_stamp` | 否 | `string/null` | 签名、时间戳 |
| Body | `status` / `status_text` | 否 | `string/null` | 状态、响应文本 |
| Body | `status_code` | 否 | `integer/null` | 响应状态码 |
| Body | `tsk_proc_indication` | 否 | `integer/null` | 任务处理指示 |
| Body | `prc_vul_num` / `prc_pw_num` | 否 | `integer/null` | 已处置漏洞/弱口令数 |
| Body | `to_prc_ast_num` / `prc_ast_num` | 否 | `integer/null` | 待处置/已处置资产数 |
| Body | `ex_rsn_lst` / `ex_rsn_num_lst` | 否 | `object/null` | 未排查原因及数量 |
| Body | `log_num` | 否 | `integer/null` | 日志数量 |
| Body | `vul_lst` / `vul_info_lst` | 否 | `object/null` | 产品/系统漏洞数据快照 |
| Body | `report_time` | 否 | `string/null`，ISO时间 | 上报时间 |

**Request**

```http
PUT /api/tasks/8
Authorization: Bearer <token>
Content-Type: application/json

{
  "tsk_proc_indication": 100,
  "prc_vul_num": 1,
  "prc_pw_num": -1,
  "to_prc_ast_num": 1,
  "prc_ast_num": 1,
  "ex_rsn_lst": {"items": [-1,-1,-1,-1,-1,-1,-1,-1]},
  "ex_rsn_num_lst": {"items": [-1,-1,-1,-1,-1,-1,-1,-1]},
  "log_num": 0,
  "vul_info_lst": {"vulNum":0,"comVulLst":[]},
  "status": "1"
}
```

**Response 200**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 8,
    "order_id": "2-101-2026071100000000001",
    "order_type": 2,
    "order_sub_type": "101",
    "tsk_info": "产品漏洞预警任务",
    "tsk_proc_indication": 100,
    "prc_vul_num": 1,
    "prc_pw_num": -1,
    "to_prc_ast_num": 1,
    "prc_ast_num": 1,
    "ex_rsn_lst": {"items":[-1,-1,-1,-1,-1,-1,-1,-1]},
    "ex_rsn_num_lst": {"items":[-1,-1,-1,-1,-1,-1,-1,-1]},
    "log_num": 0,
    "vul_info_lst": {"vulNum":0,"comVulLst":[]},
    "status": "1",
    "report_time": null,
    "update_time": "2026-07-11T19:00:00"
  }
}
```

<a id="api-tasks-report"></a>
### 3.4 `POST /api/tasks/{task_id}/report`

**参数**

| 位置 | 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Path | `task_id` | 是 | `integer` | `order_sub_type=101` 的任务主键 |
| Query | - | - | - | 无 Query 参数 |
| Body | - | - | - | POST 无请求体 |

**Request**

```http
POST /api/tasks/8/report
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "任务回传成功",
  "data": {
    "task_id": 8,
    "order_id": "2-101-2026071100000000001",
    "status": "2",
    "report_time": "2026-07-11T19:31:00",
    "ministry_status_code": 0,
    "ministry_status_text": "success"
  }
}
```

## 4. 接口15/16：策略协商

接口15是部侧发起、平台接收的策略协商；接口16是前端保存后由平台向部侧发起的策略协商。两者共用策略数据与历史查询，但 `POST` 上报动作对应接口16。

<a id="api-policy-get"></a>
### 4.1 `GET /api/miit-report/device-management/policy`

**参数**

| 位置 | 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Query | - | - | - | 无 Query 参数 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/miit-report/device-management/policy
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "获取成功",
  "data": [{
    "perd_type": 1,
    "syc_perd": 60,
    "syc_num": 100,
    "rept_perd": 30,
    "rept_num": 50,
    "last_negociation_time": "2026-07-11T19:00:00"
  }]
}
```

<a id="api-policy-save"></a>
### 4.2 `POST /api/miit-report/device-management/policy`（接口16）

**参数**

| 位置 | 参数 | 必填 | 类型/约束 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Header | `Content-Type` | 是 | `application/json` | 请求体类型 |
| Body | `perd_type` | 是 | `integer` | 协商业务类型；码表 `SyncCycleType` |
| Body | `syc_perd` | 是 | `integer`，范围 `0..7200` | 同步周期；`0`表示不限制 |
| Body | `syc_num` | 是 | `integer`，最小 `0` | 每周期同步数量上限 |
| Body | `rept_perd` | 是 | `integer`，范围 `0..3600` | 上报周期；`0`表示不限制 |
| Body | `rept_num` | 是 | `integer`，最小 `0` | 每周期上报数量上限 |
| Body | `last_negociation_time` | 否 | `string/null`，ISO时间 | 后端会覆盖为本次协商时间，前端通常不传 |

**Request**

```http
POST /api/miit-report/device-management/policy
Authorization: Bearer <token>
Content-Type: application/json

{"perd_type":1,"syc_perd":60,"syc_num":100,"rept_perd":30,"rept_num":50}
```

**Response 200**

```json
{
  "code": 200,
  "msg": "策略保存成功",
  "data": {
    "perd_type": 1,
    "syc_perd": 60,
    "syc_num": 100,
    "rept_perd": 30,
    "rept_num": 50,
    "last_negociation_time": "2026-07-11T19:00:00"
  }
}
```

<a id="api-policy-history"></a>
### 4.3 `GET /api/miit-report/device-management/policy/history`

**参数**

| 位置 | 参数 | 必填 | 类型/默认值 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Query | `type_filter` | 否 | `integer` | `1`接收、`2`上报 |
| Query | `category` | 否 | `integer` | 协商业务类型 `SyncCycleType` |
| Query | `start_time` | 否 | `string`，ISO时间 | 协商开始时间 |
| Query | `end_time` | 否 | `string`，ISO时间 | 协商结束时间 |
| Query | `page` | 否 | `integer`，默认 `1` | 页码 |
| Query | `page_size` | 否 | `integer`，默认 `10` | 每页数量 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/miit-report/device-management/policy/history?type_filter=2&category=1&start_time=2026-07-01T00:00:00&end_time=2026-07-31T23:59:59&page=1&page_size=10
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [{
      "id": 5,
      "type": 2,
      "negotiation_time": "2026-07-11 19:00:00",
      "syc_perd": 60,
      "syc_num": 100,
      "rept_perd": 30,
      "rept_num": 50,
      "perd_type": 1,
      "order_id": "2-302-2026071100000000001",
      "create_time": "2026-07-11 19:00:00"
    }],
    "total": 1,
    "page_no": 1,
    "page_size": 10
  }
}
```

## 5. 接口24：安全设备指令

<a id="api-detection-tools-registered-search"></a>
### 5.1 `GET /api/detection-tools/registered-search`

**参数**

| 位置 | 参数 | 必填 | 类型/默认值 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Query | `device_hash` | 否 | `string` | 设备Hash，模糊查询 |
| Query | `is_registered` | 否 | `string` | `yes/1/true/True`查已注册；其他非空值查未注册 |
| Query | `register_time_start` | 否 | `string`，ISO时间 | 注册开始时间 |
| Query | `register_time_end` | 否 | `string`，ISO时间 | 注册结束时间 |
| Query | `page` | 否 | `integer`，默认 `1` | 页码 |
| Query | `page_size` | 否 | `integer`，默认 `20` | 每页数量 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/detection-tools/registered-search?device_hash=device-hash&is_registered=yes&register_time_start=2026-07-01T00:00:00&register_time_end=2026-07-31T23:59:59&page=1&page_size=20
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "last_success_register_time": "2026-07-11 18:00:00",
    "items": [{
      "id": 3,
      "tool_name": "scanner-01",
      "device_hash": "device-hash-001",
      "brand": "1",
      "protocol": "https",
      "ip": "192.168.1.10",
      "port": 443,
      "token": null,
      "account": "admin",
      "password": null,
      "server_room_id": "room-01",
      "mac_address": "00:11:22:33:44:55",
      "plugin_version": "1.0.0",
      "security_version": "2.0.0",
      "scan_range_ip": "192.168.1.0/24",
      "eng_type": "1",
      "plugin_version_update_time": "2026-07-10 12:00:00",
      "need_register": "yes",
      "status": 1,
      "is_deleted": false,
      "enable": true,
      "remark": null,
      "device_code": "DEV-001",
      "device_type": "scanner",
      "vendor": "vendor-01",
      "device_model": "model-01",
      "plug_ins_count": 10,
      "pocs_count": 20,
      "exps_count": 5,
      "eng_vul_count": 100,
      "reg_status": 1,
      "reg_result": 0,
      "req_act": 1,
      "platform_code": "LOCAL",
      "install_time": "20260701120000",
      "factory_version": "1.0",
      "cur_version": "2.0",
      "is_virtual": 0,
      "version_type": "release",
      "login_url": "https://192.168.1.10",
      "vul_version": "2026.07",
      "create_time": "2026-07-01 12:00:00",
      "register_time": "2026-07-11 17:59:00",
      "last_success_register_time": "2026-07-11 18:00:00",
      "update_time": "2026-07-11 18:00:00",
      "vendor_id": 1,
      "brand_name": "示例品牌"
    }],
    "total": 1,
    "page_no": 1,
    "page_size": 20
  }
}
```

## 6. 接口29：平台事件

<a id="api-platform-events-list"></a>
### 6.1 `GET /api/miit-report/device-management/platform-events`

**参数**

| 位置 | 参数 | 必填 | 类型/默认值 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Query | `order_id` | 否 | `string` | 上报编码，模糊查询 |
| Query | `event_type` | 否 | `integer` | 事件类型 |
| Query | `start_time` | 否 | `string`，ISO时间 | 创建开始时间 |
| Query | `end_time` | 否 | `string`，ISO时间 | 创建结束时间 |
| Query | `page` | 否 | `integer`，默认 `1` | 页码 |
| Query | `page_size` | 否 | `integer`，默认 `10`，范围 `1..50` | 每页数量 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/miit-report/device-management/platform-events?order_id=2-303-&event_type=1&start_time=2026-07-01T00:00:00&end_time=2026-07-31T23:59:59&page=1&page_size=10
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [{
      "id": 12,
      "dev_hash": "platform-dev-001",
      "event_id": 1,
      "event_source": "platform-dev-001",
      "event_description": "平台配置发生变更",
      "event_args": "{\"config\":\"policy\"}",
      "status": 1,
      "order_id": "2-303-2026071100000000001",
      "report_time": "2026-07-11T19:32:00",
      "reporter_id": "42",
      "reporter_name": "Tester",
      "create_time": "2026-07-11T19:31:59",
      "update_time": "2026-07-11T19:32:00"
    }],
    "total": 1,
    "page_no": 1,
    "page_size": 10
  }
}
```

<a id="api-platform-event-create"></a>
### 6.2 `POST /api/miit-report/device-management/platform-event`

**参数**

| 位置 | 参数 | 必填 | 类型/约束 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌；用于记录上报人 |
| Header | `Content-Type` | 是 | `application/json` | 请求体类型 |
| Body | `dev_hash` | 是 | `string`，长度 `1..64` | 设备Hash |
| Body | `event_id` | 是 | `integer` | 事件类型码 |
| Body | `event_source` | 是 | `string`，长度 `1..255` | 事件标识 |
| Body | `event_description` | 是 | `string`，长度 `1..255` | 事件描述 |
| Body | `event_args` | 否 | `string/null`，最大255 | 事件参数；JSON内容也按字符串传递 |

**Request**

```http
POST /api/miit-report/device-management/platform-event
Authorization: Bearer <token>
Content-Type: application/json

{
  "dev_hash": "platform-dev-001",
  "event_id": 1,
  "event_source": "platform-dev-001",
  "event_description": "平台配置发生变更",
  "event_args": "{\"config\":\"policy\"}"
}
```

**Response 200**

```json
{
  "code": 200,
  "msg": "平台事件添加成功",
  "data": {
    "id": 12,
    "dev_hash": "platform-dev-001",
    "event_id": 1,
    "event_source": "platform-dev-001",
    "event_description": "平台配置发生变更",
    "event_args": "{\"config\":\"policy\"}",
    "status": 1,
    "order_id": "2-303-2026071100000000001",
    "report_time": "2026-07-11T19:32:00",
    "reporter_id": "42",
    "reporter_name": "Tester",
    "create_time": "2026-07-11T19:31:59",
    "update_time": "2026-07-11T19:32:00"
  }
}
```

## 7. 接口30：平台状态

<a id="api-monitor-data-get"></a>
### 7.1 `GET /api/miit-report/device-management/monitor-data`

**参数**

| 位置 | 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Query | - | - | - | 无 Query 参数 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/miit-report/device-management/monitor-data
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "获取成功",
  "data": {
    "device_info": {
      "device_mac": "00:11:22:33:44:55",
      "device_hash": "platform-dev-001",
      "device_ip": "192.168.1.20",
      "device_type": 1,
      "device_status": 1,
      "product_vuln_version": "2026.07",
      "device_name": "省侧漏洞管理平台",
      "product_name": "VUL",
      "hardware_virtual": 1,
      "factory_version": "1.0",
      "platform_current_version": "2.0",
      "device_management_url": "https://192.168.1.20",
      "install_time": "20260701000000",
      "last_update_time": "20260711000000",
      "version_type": "release",
      "device_hardware_model": "server-x"
    },
    "monitor_data": {
      "device_status": 1,
      "cpu_info": 20,
      "cf_card_info": 10,
      "flow_info": 50,
      "device_type": "1",
      "memory_info": 30,
      "disk_info": 40,
      "other_info": null
    },
    "interface_flows": [{
      "nic_name": "eth0",
      "avg_rx_packets": 10,
      "avg_tx_packets": 20,
      "stat_time_period": "20260711000000~20260711235959",
      "interval_rx_bytes": 1000,
      "interval_tx_bytes": 2000,
      "interval_rx_packets": 100,
      "interval_tx_packets": 200,
      "avg_rx_bits": 100,
      "avg_tx_bits": 200
    }],
    "last_report_time": "2026-07-11 19:40:00"
  }
}
```

<a id="api-monitor-data-save"></a>
### 7.2 `POST /api/miit-report/device-management/monitor-data?is_report=0`（只保存）

**参数**

| 位置 | 参数 | 必填 | 类型/约束 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Header | `Content-Type` | 是 | `application/json` | 请求体类型 |
| Query | `is_report` | 否 | `integer`，默认 `0`，仅 `0/1` | 本节传 `0`，只保存不上报 |
| Body | `monitor_data` | 是 | `object` | 监控数据对象 |
| Body | `monitor_data.device_status` | 是 | `integer` | 设备运行状态码 |
| Body | `monitor_data.cpu_info` | 是 | `number`，范围 `0..100` | CPU占用率 |
| Body | `monitor_data.cf_card_info` | 是 | `number`，范围 `0..100` | CF卡占用率 |
| Body | `monitor_data.flow_info` | 是 | `number`，最小 `0` | 流量，bps |
| Body | `monitor_data.device_type` | 是 | `string`，最大64 | 设备类型 |
| Body | `monitor_data.memory_info` | 是 | `number`，范围 `0..100` | 内存占用率 |
| Body | `monitor_data.disk_info` | 是 | `number`，范围 `0..100` | 磁盘占用率 |
| Body | `monitor_data.other_info` | 否 | `string/null`，最大512 | 其他信息 |
| Body | `interface_flows` | 是 | `array` | 网卡流量列表；可传空数组 |
| Body | `interface_flows[].nic_name` | 是 | `string`，长度 `1..128` | 网卡名称 |
| Body | `interface_flows[].avg_rx_packets` | 是 | `number >= 0` | 平均每秒收包数 |
| Body | `interface_flows[].avg_tx_packets` | 是 | `number >= 0` | 平均每秒发包数 |
| Body | `interface_flows[].stat_time_period` | 否 | `string/null`，最大64 | 统计时间段 |
| Body | `interface_flows[].interval_rx_bytes` | 是 | `number >= 0` | 间隔内总接收字节数 |
| Body | `interface_flows[].interval_tx_bytes` | 是 | `number >= 0` | 间隔内总发送字节数 |
| Body | `interface_flows[].interval_rx_packets` | 是 | `number >= 0` | 间隔内总接收包数 |
| Body | `interface_flows[].interval_tx_packets` | 是 | `number >= 0` | 间隔内总发送包数 |
| Body | `interface_flows[].avg_rx_bits` | 是 | `number >= 0` | 平均每秒接收bit数 |
| Body | `interface_flows[].avg_tx_bits` | 是 | `number >= 0` | 平均每秒发送bit数 |

**Request**

```http
POST /api/miit-report/device-management/monitor-data?is_report=0
Authorization: Bearer <token>
Content-Type: application/json

{
  "monitor_data": {
    "device_status": 1,
    "cpu_info": 20,
    "cf_card_info": 10,
    "flow_info": 50,
    "device_type": "1",
    "memory_info": 30,
    "disk_info": 40,
    "other_info": ""
  },
  "interface_flows": [{
    "nic_name": "eth0",
    "avg_rx_packets": 10,
    "avg_tx_packets": 20,
    "stat_time_period": "20260711000000~20260711235959",
    "interval_rx_bytes": 1000,
    "interval_tx_bytes": 2000,
    "interval_rx_packets": 100,
    "interval_tx_packets": 200,
    "avg_rx_bits": 100,
    "avg_tx_bits": 200
  }]
}
```

**Response 200**

```json
{
  "code": 200,
  "msg": "监控数据保存成功",
  "data": {
    "device_info": null,
    "monitor_data": {"device_status":1,"cpu_info":20,"cf_card_info":10,"flow_info":50,"device_type":"1","memory_info":30,"disk_info":40,"other_info":""},
    "interface_flows": [{"nic_name":"eth0","avg_rx_packets":10,"avg_tx_packets":20,"stat_time_period":"20260711000000~20260711235959","interval_rx_bytes":1000,"interval_tx_bytes":2000,"interval_rx_packets":100,"interval_tx_packets":200,"avg_rx_bits":100,"avg_tx_bits":200}],
    "last_report_time": null
  }
}
```

<a id="api-monitor-data-report"></a>
### 7.3 `POST /api/miit-report/device-management/monitor-data?is_report=1`（保存并上报）

**参数**

| 位置 | 参数 | 必填 | 类型/约束 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Header | `Content-Type` | 是 | `application/json` | 请求体类型 |
| Query | `is_report` | 是 | `integer`，固定 `1` | 保存并触发接口30上报 |
| Body | `monitor_data` | 是 | `object` | 完整监控数据对象 |
| Body | `monitor_data.device_status` | 是 | `integer` | 设备运行状态码 |
| Body | `monitor_data.cpu_info` / `cf_card_info` / `memory_info` / `disk_info` | 是 | `number`，范围 `0..100` | 资源占用率 |
| Body | `monitor_data.flow_info` | 是 | `number >= 0` | 流量，bps |
| Body | `monitor_data.device_type` | 是 | `string`，最大64 | 设备类型 |
| Body | `monitor_data.other_info` | 否 | `string/null`，最大512 | 其他信息 |
| Body | `interface_flows` | 是 | `array` | 至少应包含一个网卡；上报使用首项 |
| Body | `interface_flows[].nic_name` | 是 | `string`，长度 `1..128` | 网卡名称 |
| Body | `interface_flows[].avg_rx_packets` / `avg_tx_packets` | 是 | `number >= 0` | 平均收发包数 |
| Body | `interface_flows[].stat_time_period` | 否 | `string/null`，最大64 | 统计时间段 |
| Body | `interface_flows[].interval_rx_bytes` / `interval_tx_bytes` | 是 | `number >= 0` | 间隔收发字节数 |
| Body | `interface_flows[].interval_rx_packets` / `interval_tx_packets` | 是 | `number >= 0` | 间隔收发包数 |
| Body | `interface_flows[].avg_rx_bits` / `avg_tx_bits` | 是 | `number >= 0` | 平均收发bit数 |

**Request**

```http
POST /api/miit-report/device-management/monitor-data?is_report=1
Authorization: Bearer <token>
Content-Type: application/json

{
  "monitor_data": {"device_status":1,"cpu_info":20,"cf_card_info":10,"flow_info":50,"device_type":"1","memory_info":30,"disk_info":40,"other_info":""},
  "interface_flows": [{"nic_name":"eth0","avg_rx_packets":10,"avg_tx_packets":20,"stat_time_period":"20260711000000~20260711235959","interval_rx_bytes":1000,"interval_tx_bytes":2000,"interval_rx_packets":100,"interval_tx_packets":200,"avg_rx_bits":100,"avg_tx_bits":200}]
}
```

**Response 200**

```json
{
  "code": 200,
  "msg": "监控数据保存成功并已上报",
  "data": {
    "device_info": null,
    "monitor_data": {"device_status":1,"cpu_info":20,"cf_card_info":10,"flow_info":50,"device_type":"1","memory_info":30,"disk_info":40,"other_info":""},
    "interface_flows": [{"nic_name":"eth0","avg_rx_packets":10,"avg_tx_packets":20,"stat_time_period":"20260711000000~20260711235959","interval_rx_bytes":1000,"interval_tx_bytes":2000,"interval_rx_packets":100,"interval_tx_packets":200,"avg_rx_bits":100,"avg_tx_bits":200}],
    "last_report_time": "2026-07-11 19:40:00"
  }
}
```

## 8. 接口31：平台日志

<a id="api-platform-logs-list"></a>
### 8.1 `GET /api/miit-report/device-management/platform-logs`

**参数**

| 位置 | 参数 | 必填 | 类型/默认值 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Query | `log_id` | 否 | `string` | 协议日志ID，模糊查询 |
| Query | `order_id` | 否 | `string` | 已上报的指令ID，模糊查询 |
| Query | `log_type` | 否 | `integer` | 日志类型码 |
| Query | `page` | 否 | `integer`，默认 `1` | 页码 |
| Query | `page_size` | 否 | `integer`，默认 `20`，范围 `1..100` | 每页数量 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/miit-report/device-management/platform-logs?log_id=20260711&order_id=2-305-&log_type=1020&page=1&page_size=20
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [{
      "id": 31,
      "log_id": "2026071100000000001",
      "time_stamp": "2026-07-11T12:00:00",
      "dev_hash": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
      "login_account": "tester",
      "login_ip": "192.168.1.30",
      "dev_ip": "192.168.1.20",
      "order_id": "2-101-2026071100000000001",
      "l2_code": "L2-01",
      "bk_item_id": "BK-001",
      "log_type": 1020,
      "log_lvl": 3,
      "op_code": 1,
      "op_rslt": 0,
      "hash": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
      "chain_hash": "cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc",
      "content": {"tskName":"scan task","tskId":"TASK-001"},
      "report_order_id": null,
      "report_time": null
    }],
    "total": 1,
    "page_no": 1,
    "page_size": 20
  }
}
```

<a id="api-platform-logs-report"></a>
### 8.2 `POST /api/miit-report/device-management/platform-logs/report`

**参数**

| 位置 | 参数 | 必填 | 类型/约束 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Header | `Content-Type` | 是 | `application/json` | 请求体类型 |
| Body | `startTime` | 是 | `datetime` | 日志发生时间起点，闭区间 |
| Body | `endTime` | 是 | `datetime` | 日志发生时间终点，闭区间；必须晚于 `startTime` |

**Request**

```http
POST /api/miit-report/device-management/platform-logs/report
Authorization: Bearer <token>
Content-Type: application/json

{"startTime":"2026-07-20T00:00:00","endTime":"2026-07-20T23:59:59"}
```

**响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
| --- | --- | --- | --- |
| 整批状态 | `data.status` | string | `completed`、`partially_succeeded`、`uncertain` 或 `failed` |
| 逐条结果 | `data.items` | object[] | 按发生时间、日志记录ID升序排列 |
| 日志记录ID | `data.items[].id` | integer | 本地 `ledger_log.id` |
| 单条状态 | `data.items[].status` | string | `completed`、`uncertain` 或 `failed` |
| 上报编号 | `data.items[].reportCode` | string/null | 成功或待确认时可能返回 |
| 失败原因 | `data.items[].lastError` | string/null | 成功时为 `null` |

**Response 200**

```json
{
  "code": 200,
  "msg": "平台日志上报成功",
  "data": {
    "status": "completed",
    "items": [
      {
        "id": 31,
        "status": "completed",
        "reportCode": "2-305-2026071100000000001",
        "lastError": null
      }
    ]
  }
}
```

`startTime`、`endTime` 必须使用相同的时区形式，且 `startTime` 必须早于 `endTime`。后端选择发生时间位于该闭区间内、未成功上报且当前允许上报的全部日志，不接收 `logIds`、`logReqNote`，不设置条数上限。范围内没有可上报日志时 HTTP 仍为 200，响应业务码为 `400`；并发占用返回 409，网络结果待确认返回 202。

## 9. 接口32：平台文件

<a id="api-report-files-list"></a>
### 9.1 `GET /api/miit-report/device-management/report-files`

**参数**

| 位置 | 参数 | 必填 | 类型/默认值 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Query | `object_id` | 否 | `string` | 关联对象ID，模糊查询 |
| Query | `svc_type` | 否 | `integer` | 文件业务类型 `FileType` |
| Query | `order_id` | 否 | `string` | 上报ID，模糊查询 |
| Query | `start_time` | 否 | `string`，ISO时间 | 上传开始时间 |
| Query | `end_time` | 否 | `string`，ISO时间 | 上传结束时间 |
| Query | `page` | 否 | `integer`，默认 `1` | 页码 |
| Query | `page_size` | 否 | `integer`，默认 `10`，范围 `1..50` | 每页数量 |
| Body | - | - | - | GET 无请求体 |

**Request**

```http
GET /api/miit-report/device-management/report-files?object_id=TASK-001&svc_type=1&order_id=2-306-&start_time=2026-07-01T00:00:00&end_time=2026-07-31T23:59:59&page=1&page_size=10
Authorization: Bearer <token>
```

**Response 200**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [{
      "id": 18,
      "svc_type": 1,
      "object_id": "TASK-001",
      "uploader": "Tester",
      "uploader_id": "42",
      "upload_time": "2026-07-11T19:00:00",
      "reporter": "Tester",
      "reporter_id": "42",
      "report_time": "2026-07-11T19:35:00",
      "file_id": 9001,
      "file_name": "result.json",
      "data_type": "json",
      "reserved": "",
      "order_id": "0-0-2026071100000000001",
      "business_order_id": "2-306-2026071100000000001",
      "protocol_file_id": "67abfa3ee4754a7ca331e4a65ef43d90",
      "report_status": "completed",
      "report_attempt_count": 1,
      "report_request_digest": "5d863c2c3e75f468c082f9dc14f622a425f81c203c72df756e4d55003e990d01",
      "last_error": null,
      "file_response_payload": {"outcome":"success","stage":"file"},
      "metadata_response_payload": {"outcome":"success","stage":"metadata"},
      "report_lease_token": null,
      "report_lease_until": null,
      "update_time": "2026-07-11T19:35:00",
      "create_time": "2026-07-11T19:00:00"
    }],
    "total": 1,
    "page_no": 1,
    "page_size": 10
  }
}
```

<a id="api-report-files-upload"></a>
### 9.2 `POST /api/miit-report/device-management/report-files/upload`

**参数**

| 位置 | 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌；用于记录上传人 |
| Header | `Content-Type` | 是 | `multipart/form-data` | 由浏览器自动附带 boundary |
| Form | `svc_type` | 是 | `integer` | 文件业务类型 `FileType` |
| Form | `file` | 是 | `binary` | 要上传的文件 |
| Form | `reserved` | 条件必填 | `string/null` | `svc_type=-1` 时必填；其他类型必须为空，最长8字符 |
| Form | `data_type` | 否 | `json/xml/txt/file` | 省略时按扩展名推导；填写时必须匹配扩展名 |
| Form | `object_id` | 条件必填 | `string/null` | 类型1、3、4、5、6、8、9、11、12、13必填；类型2、7、10可省略；`reserved=bsxx`时必须为`2-306-19位序列` |

单文件默认上限为 **100 MiB**，由后端配置 `MINISTRY_FILE_MAX_EXTRACTED_ENTRY_BYTES` 控制。超过上限时在 OSS 和业务表写入前返回 HTTP 413：

```json
{"detail":"file exceeds the configured single-file limit"}
```

**Request**

```http
POST /api/miit-report/device-management/report-files/upload
Authorization: Bearer <token>
Content-Type: multipart/form-data; boundary=<browser-generated>

svc_type=-1
reserved=custom
data_type=json
file=@result.json;type=application/json
```

**Response 200**

```json
{
  "code": 200,
  "msg": "文件上传成功",
  "data": {
    "id": 18,
    "svc_type": -1,
    "data_type": "json",
    "object_id": null,
    "uploader": "Tester",
    "uploader_id": "42",
    "upload_time": "2026-07-11T19:00:00",
    "reporter": null,
    "reporter_id": null,
    "report_time": null,
    "file_id": 9001,
    "file_name": "result.json",
    "reserved": "custom",
    "order_id": null,
    "business_order_id": null,
    "protocol_file_id": null,
    "report_status": "pending",
    "report_attempt_count": 0,
    "report_request_digest": null,
    "last_error": null,
    "file_response_payload": null,
    "metadata_response_payload": null,
    "report_lease_token": null,
    "report_lease_until": null,
    "update_time": "2026-07-11T19:00:00",
    "create_time": "2026-07-11T19:00:00"
  }
}
```

<a id="api-report-files-delete"></a>
### 9.3 `DELETE /api/miit-report/device-management/report-files/{report_file_id}`

**参数**

| 位置 | 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌 |
| Path | `report_file_id` | 是 | `integer` | 文件记录数据库主键 |
| Query | - | - | - | 无 Query 参数 |
| Body | - | - | - | DELETE 无请求体 |

**Request**

```http
DELETE /api/miit-report/device-management/report-files/18
Authorization: Bearer <token>
```

**Response 200**

```json
{"code":200,"msg":"文件删除成功","data":null}
```

**删除冲突 Response 409**

```json
{"detail":"文件已经上报"}
```

`file_uploaded`、`file_uncertain`、`metadata_uncertain`、有效上报租约等仍需保留或对账的状态同样返回 HTTP 409，响应结构为 FastAPI `detail`，不得按 HTTP 200 或业务 `code` 处理。

<a id="api-report-files-report"></a>
### 9.4 `POST /api/miit-report/device-management/report-files/{report_file_id}/report`

**参数**

| 位置 | 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- | --- |
| Header | `Authorization` | 是 | `Bearer <token>` | 登录令牌；用于记录上报人 |
| Path | `report_file_id` | 是 | `integer` | 已上传且尚未上报的文件记录主键 |
| Query | - | - | - | 无 Query 参数 |
| Body | - | - | - | POST 无请求体 |

**Request**

```http
POST /api/miit-report/device-management/report-files/18/report
Authorization: Bearer <token>
```

**Response 200**

```json
{"code":200,"msg":"文件上报成功","data":null}
```

后端执行顺序：生成同一个 `file_id`，先压缩、加密并发送文件分片；文件阶段成功后发送接口32的 `dataSubType=306` 文件元数据；两步均成功后才保存 `order_id/report_time`。

**上报阶段失败响应**

| HTTP | 响应结构 | 含义 | 前端处理 |
| --- | --- | --- | --- |
| `202` | `{"code":202,"msg":"...","data":null}` | 文件或元数据请求结果不确定 | 禁止直接重试，先执行对账 |
| `409` | `{"detail":"..."}` | 正在上报、租约冲突或要求对账 | 刷新状态后按提示处理 |
| `422` | 上游明确拒绝为 `{"code":422,"msg":"...","data":null}`；本地协议校验为 `{"detail":"..."}` | 上游明确拒绝或本地历史记录不符合当前协议 | 同时按 HTTP 状态和响应字段解析，修正数据后再提交 |
| `503` | `{"code":503,"msg":"...","data":null}` | 请求确定未发送或发送前失败 | 可按页面提示重试 |

列表和上传响应中的 `report_status`、`report_attempt_count`、`last_error`、`file_response_payload`、`metadata_response_payload`、`report_lease_token`、`report_lease_until` 均为真实响应字段。前端应使用这些字段展示上报阶段、控制重试/删除按钮并进入对账流程，不得只依赖 `order_id/report_time`。

## 10. 前端处理约定

1. 页面统一先判断 HTTP 状态，再判断 JSON `code`；部分业务失败保持 HTTP 200 并通过 `code/msg` 表达。
2. 列表分页字段固定读取 `data.items`、`data.total`、`data.page_no`、`data.page_size`。
3. 可选字段允许返回 `null`；前端表单不要把 `null` 自动转换为协议含义不同的 `0`、空数组或空对象。
4. 保存动作成功不等于部侧上报成功；只有 `/report` 或 `is_report=1` 成功，才显示“已上报”。
5. 接口29的新增事件接口、接口16策略保存上报接口和接口30状态上报接口在一次请求中同时执行保存与上报，应直接展示后端 `msg`。

## 11. 验证状态

最终本地验证：

```text
Backend full                         1811 passed, 14 skipped
Mock full                             373 passed
Acceptance default                    345 passed, 49 skipped
Added-interface managed system         90 passed
Original-interface managed system      22 passed
Historical log parser                  7 passed
Historical system replay              14 passed
```

精确命令、run ID、数据库隔离方式和原始证据见 [EVIDENCE](../EVIDENCE.md)。这些是本地自证，不等同于生产部署或工信部联合调试。
---

<!-- BEGIN ADDITIONAL MINISTRY FRONTEND API -->
## 12. 追加接口3/4、11/12、17-19、21/22、26/27


- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- 前端只调用本文件的普通业务 REST API。
- `/api/ministry/receive`、`/api/ministry/file` 和 `UPSTREAM_*` 是后端协议通道，前端不直接调用。
- 本文件中的“新增/修改”以追加接口开发前的 feature 基线为准。
- 本地系统测试证据见 [新增接口系统测试报告](../local-mock-interface-report/additional-ministry-interfaces/REPORT.md)，不等同于生产部侧联合调试。

### 12.1 URL 总表

| 资源 | 状态 | Method | URL | 页面用途 |
| --- | --- | --- | --- | --- |
| [工单列表](#work-order-list) | 已有修改 | `GET` | `/api/work-orders` | 接口 3 工单列表 |
| [工单详情](#work-order-detail) | 已有修改 | `GET` | `/api/work-orders/{work_order_id}` | 工单、产品漏洞、系统漏洞一次读取 |
| [工单附件上传](#work-order-file-upload) | 已有不动 | `POST` | `/api/upload` | 上传接口 4 附件并取得 `ossFileId` |
| [工单保存](#work-order-update) | 已有修改 | `PUT` | `/api/work-orders/{work_order_id}` | 保存接口 4 所需处置数据 |
| [工单上报](#work-order-report) | 已有修改 | `POST` | `/api/work-orders/{work_order_id}/report` | 触发接口 4 |
| [工单对账](#work-order-reconcile) | 本 feature 新增 | `POST` | `/api/work-orders/{work_order_id}/report/reconcile` | 仅处理 uncertain，不重发 |
| [任务列表](#task-list) | 已有修改 | `GET` | `/api/tasks` | 接口 11/12 任务列表 |
| [任务详情](#task-detail) | 已有修改 | `GET` | `/api/tasks/{task_id}` | 任务、关联业务、文件记录 |
| [创建产品漏洞任务](#task-create-product) | 本 feature 新增 | `POST` | `/api/tasks/report/product-vul` | 创建接口 11 草稿 |
| [创建口令字典任务](#task-create-password) | 本 feature 新增 | `POST` | `/api/tasks/report/pwd-dict` | 创建接口 12 草稿 |
| [任务保存](#task-update) | 已有修改 | `PUT` | `/api/tasks/{task_id}` | 保存任务可编辑字段 |
| [关联产品漏洞列表](#task-associated-product-list) | 已有修改 | `GET` | `/api/tasks/{task_id}/associated-product-vuls` | 分页读取接口 11 已选漏洞 |
| [关联口令字典列表](#task-associated-password-list) | 已有修改 | `GET` | `/api/tasks/{task_id}/associated-pwd-dicts` | 分页读取接口 12 已选字典 |
| [关联产品漏洞](#task-associate-product) | 已有修改 | `POST` | `/api/tasks/{task_id}/associate/product-vul` | 接口 11 勾选漏洞 |
| [关联口令字典](#task-associate-password) | 已有修改 | `POST` | `/api/tasks/{task_id}/associate/pwd-dict` | 接口 12 勾选字典 |
| [解除产品漏洞关联](#task-disassociate-product) | 已有修改 | `DELETE` | `/api/tasks/{task_id}/associate/product-vul/{vul_id}` | 解除单条关联 |
| [解除口令字典关联](#task-disassociate-password) | 已有修改 | `DELETE` | `/api/tasks/{task_id}/associate/pwd-dict/{dict_id}` | 解除单条关联 |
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

### 12.2 通用响应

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

### 12.3 工单资源：接口 3/4

<a id="work-order-list"></a>
#### 12.3.1 `GET /api/work-orders`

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
#### 12.3.2 `GET /api/work-orders/{work_order_id}`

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
    "inbound_file_data": null,
    "file_data": {
      "numFiles": 1,
      "numTgzs": 1,
      "fileInfoLst": [
        {
          "name": "interface-4-evidence.json",
          "dataType": "json",
          "objectID": "ACCEPT-2345022333471111557",
          "svcType": 4,
          "reserved": "",
          "ossFileId": 901
        }
      ]
    },
    "file_upload_state": null,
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

<a id="work-order-file-upload"></a>
#### 12.3.3 `POST /api/upload`

接口 4 有附件时，前端必须先上传文件，再把返回的 `file_id` 作为 `ossFileId`
提交给工单保存接口。请求为 `multipart/form-data`：

| 参数 | 位置 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- | --- |
| `files` | form-data | file[] | 是 | 一个或多个实际附件 |
| `business_type` | query | string | 是 | 固定为 `report_workorder` |
| `business_id` | query | string | 是 | 当前 `work_order_id` 的十进制字符串 |
| `description` | query | string | 是 | 文件用途说明 |

Request:

```http
POST /api/upload?business_type=report_workorder&business_id=106&description=interface%204%20evidence
Content-Type: multipart/form-data

files=@interface-4-evidence.json;type=application/json
```

Response:

```json
{
  "code": 200,
  "msg": "全部 1 个文件上传成功",
  "data": [
    {
      "file_id": 901,
      "file_name": "interface-4-evidence.json",
      "status": "success",
      "message": "上传成功"
    }
  ]
}
```

只有 `status=success` 且 `file_id` 非空的条目可以进入后续 `file_data`。上传失败的
条目不得保存或上报。

<a id="work-order-update"></a>
#### 12.3.4 `PUT /api/work-orders/{work_order_id}`

Body 字段均可选，但页面保存时至少发送一个实际变更字段；未知字段会被拒绝。

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `handler_user_id` | string | 否 | 本地处理人 |
| `src_tkt_role` / `dst_tkt_role` | integer 0..10 | 否 | 工单角色 |
| `src_tkt_procer` | string，最长 255 | 否 | 接口 4 上报前必需 |
| `src_tkt_procer_dept` | string，最长 255 | 否 | 接口 4 上报前必需 |
| `trans_id` | string，最长 255 | 否 | 事务标识 |
| `prc_vul_num` / `to_prc_ast_num` / `prc_ast_num` | integer `0..9999` | 否 | 接口4四位处置计数 |
| `ex_rsn_lst` / `ex_rsn_num_lst` | integer[8] | 否 | 原因码及数量固定槽位；数量槽只能为 `-1` 或 `0..9999` |
| `eng_lst` | object | 否 | 扫描器列表 |
| `log_num` | integer `0..9999` | 否 | 接口4四位日志数 |
| `handle_result` | integer enum | 否；接口 4 上报前必需 | `0`=全部失败，`1`=全部成功，`2`=部分成功 |
| `order_desc` | string，最长 2048 | 否 | 结果说明 |
| `product_vul_ids` | integer[] | 否 | 产品漏洞工单关联替换 |
| `file_data` | object | 否 | 接口 4 文件清单；结构见下方，`ossFileId` 来自工单附件上传接口 |

`file_data` 必须完整提交 `numFiles`、`numTgzs` 和 `fileInfoLst`。每个
`fileInfoLst` 元素必须包含 `name/dataType/objectID/svcType/reserved/ossFileId`；
接口 4 仅允许 `svcType=3/4/5/11/13`。当 `log_num > 0` 时，清单中必须至少有
一个 `svcType=11` 的日志文件。详情接口分别用 `inbound_file_data`、`file_data`、
`file_upload_state` 返回入站文件、页面选择的出站文件和后端维护的上传状态；页面
只能编辑 `file_data`，不得回写另外两项。

`ossFileId` 必须对应 `business_type=report_workorder` 且 `business_id` 等于当前
`work_order_id` 的 OSS 文件；文件名还必须与 `name` 一致。不存在、属于其他业务或
其他工单、重复引用、文件名不一致、单文件或总大小超限都会返回 `400`。

Request:

```json
{
  "src_tkt_procer": "reviewer-a",
  "src_tkt_procer_dept": "security",
  "handle_result": 1,
  "prc_vul_num": 1,
  "to_prc_ast_num": 1,
  "prc_ast_num": 1,
  "ex_rsn_lst": [-1, -1, -1, -1, -1, -1, -1, -1],
  "ex_rsn_num_lst": [0, 0, 0, 0, 0, 0, 0, 0],
  "log_num": 0,
  "file_data": {
    "numFiles": 1,
    "numTgzs": 1,
    "fileInfoLst": [
      {
        "name": "interface-4-evidence.json",
        "dataType": "json",
        "objectID": "ACCEPT-2345022333471111557",
        "svcType": 4,
        "reserved": "",
        "ossFileId": 901
      }
    ]
  }
}
```

Response: 与 [工单详情](#work-order-detail) 相同，`data` 返回保存后的完整工单及关联数据。

`dst_vul_info_stat` 和 `suc_vul_info_num` 是协议归属字段，页面不得提交：前者保持接口 3 入站请求中的固定十状态槽，后者在接口 4 上报时根据关联 `SysVulnerability.vul_info_stat` 自动派生。提交任一字段或其他未知字段均返回 `422`。接口 4 的目标状态还必须符合请求 subtype `31/32/33/34` 对应的处置工作流。

<a id="work-order-report"></a>
#### 12.3.5 `POST /api/work-orders/{work_order_id}/report`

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
#### 12.3.6 `POST /api/work-orders/{work_order_id}/report/reconcile`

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
| `evidence.stage` | `file` 或 `business` | 是 |
| `evidence.fileID` | string | `stage=file` 时必填；`stage=business` 时禁止 |

文件阶段必须使用本次发送证据中的 `0-0-<19位相同序列>` 作为
`evidence.orderID`，并提交同一证据中的 `fileID`；业务阶段使用
`1-41..44-<19位相同序列>`，不得提交 `fileID`。页面必须原样提交详情中的
`attemptToken/leaseToken/requestDigest` 对账身份，不得自行生成。

Business-stage success Request:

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

File-stage success Request（确认文件已完整接收后，工单回到 `pending`，随后重新触发
上报以发送业务报文）：

```json
{
  "outcome": "success",
  "evidence": {
    "orderID": "0-0-2345022333471111557",
    "observedAt": "2026-07-15T21:00:00+08:00",
    "source": "ministry-file-query",
    "statusCode": 0,
    "statusText": "success.",
    "responseSummary": {"receivedChunks": [1], "unpackStatus": "completed"},
    "attemptToken": 1,
    "leaseToken": "11111111-1111-1111-1111-111111111111",
    "requestDigest": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    "stage": "file",
    "fileID": "0123456789abcdef0123456789abcdef"
  }
}
```

File-stage success Response:

```json
{
  "code": 200,
  "msg": "工单回传对账完成",
  "data": {
    "order_id": "0-0-2345022333471111557",
    "report_status": "pending",
    "report_time": null
  }
}
```

File-stage rejected Request（部侧明确拒绝文件后，工单进入 `rejected`）：

```json
{
  "outcome": "rejected",
  "evidence": {
    "orderID": "0-0-2345022333471111557",
    "observedAt": "2026-07-15T21:00:00+08:00",
    "source": "ministry-file-query",
    "statusCode": 131,
    "statusText": "file rejected",
    "responseReference": "ministry-audit/file-query-1",
    "attemptToken": 1,
    "leaseToken": "11111111-1111-1111-1111-111111111111",
    "requestDigest": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    "stage": "file",
    "fileID": "0123456789abcdef0123456789abcdef"
  }
}
```

File-stage rejected Response:

```json
{
  "code": 200,
  "msg": "工单回传对账完成",
  "data": {
    "order_id": "0-0-2345022333471111557",
    "report_status": "rejected",
    "report_time": null
  }
}
```

Business-stage success Response:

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

### 12.4 任务资源：接口 11/12

<a id="task-list"></a>
#### 12.4.1 `GET /api/tasks`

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
#### 12.4.2 `GET /api/tasks/{task_id}`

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
#### 12.4.3 `POST /api/tasks/report/product-vul`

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
#### 12.4.4 `POST /api/tasks/report/pwd-dict`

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
#### 12.4.5 `PUT /api/tasks/{task_id}`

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
#### 12.4.6 任务关联接口

两个 GET 接口都先校验 `task_id` 对应的未删除任务是否存在；不存在时返回 HTTP `404`、`detail="Task not found"`。以下响应值沿用本文件已有接口 11/12 示例，仅用于说明完整字段结构，不代表新增测试记录。

<a id="task-associated-product-list"></a>
##### 12.4.6.1 `GET /api/tasks/{task_id}/associated-product-vuls`

| 参数 | 位置 | 类型 | 必填 | 约束/说明 |
| --- | --- | --- | --- | --- |
| `task_id` | path | integer | 是 | 任务主键 |
| `page` | query | integer | 否 | 默认 `1`，最小 `1` |
| `page_size` | query | integer | 否 | 默认 `20`，范围 `1..100` |
| `vul_name` | query | string | 否 | 产品漏洞名称 `LIKE` 模糊匹配 |
| `vul_id` | query | string | 否 | 产品漏洞编号 `LIKE` 模糊匹配 |
| `vul_stat` | query | integer enum | 否 | 产品漏洞状态码，取值 `0..10` |

Request:

```http
GET /api/tasks/268/associated-product-vuls?page=1&page_size=20&vul_id=ACCEPT-&vul_stat=0
```

Response:

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [
      {
        "id": 9001,
        "vul_name": "acceptance product vulnerability",
        "vul_id": "ACCEPT-4997590957588091581",
        "lcl_id": "LOCAL-957588091581",
        "data_source_type": null,
        "vul_stat": 0,
        "vul_level": 4,
        "bsl_vul_val": 7.5,
        "bsl_date": "2026-07-14",
        "create_time": null,
        "update_time": null
      }
    ],
    "total": 1,
    "page_no": 1,
    "page_size": 20
  }
}
```

`items` 按 `ProductVulnerability.create_time DESC` 排序，每项使用上例列出的完整 `ProductVulSchema` 字段。

<a id="task-associated-password-list"></a>
##### 12.4.6.2 `GET /api/tasks/{task_id}/associated-pwd-dicts`

| 参数 | 位置 | 类型 | 必填 | 约束/说明 |
| --- | --- | --- | --- | --- |
| `task_id` | path | integer | 是 | 任务主键 |
| `page` | query | integer | 否 | 默认 `1`，最小 `1` |
| `page_size` | query | integer | 否 | 默认 `20`，范围 `1..100` |

该路由没有名称、类型或状态筛选参数，按 `weak_password_dict.id DESC` 排序。

Request:

```http
GET /api/tasks/269/associated-pwd-dicts?page=1&page_size=20
```

Response:

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [
      {
        "id": 7001,
        "dict_name": "<dictionary name>",
        "dict_type": null,
        "applicable_protocols": null,
        "dict_content": null,
        "file_url": null,
        "file_id": null,
        "ministry_order_id": null,
        "remark": null,
        "status": "wait_reported",
        "create_time": null,
        "register_time": null,
        "update_time": null
      }
    ],
    "total": 1,
    "page_no": 1,
    "page_size": 20
  }
}
```

路由对 `PasswordDict` 执行 `model_dump(exclude_none=False)`，因此上例列出的字段都会出现，未赋值的可选字段返回 `null`，`dict_content` 也在实际响应内。

<a id="task-associate-product"></a>
##### 12.4.6.3 `POST /api/tasks/{task_id}/associate/product-vul`

Request:

```json
{"vul_ids": [9001, 9002]}
```

Response 计数语义示例（请求中的一条已关联、一条新关联；不是测试结果）：

```json
{
  "code": 200,
  "msg": "已关联 2 条产品漏洞（新增 1）",
  "data": {
    "task_id": 268,
    "associated_count": 2,
    "new_count": 1,
    "already_count": 1
  }
}
```

<a id="task-associate-password"></a>
##### 12.4.6.4 `POST /api/tasks/{task_id}/associate/pwd-dict`

Request:

```json
{"dict_ids": [7001, 7002]}
```

Response 计数语义示例（请求中的一条已关联、一条新关联；不是测试结果）：

```json
{
  "code": 200,
  "msg": "已关联 2 条口令字典（新增 1）",
  "data": {
    "task_id": 269,
    "associated_count": 2,
    "new_count": 1,
    "already_count": 1
  }
}
```

两个 POST 的 `associated_count` 都等于请求 ID 去重后的数量，`new_count` 是本次新写入数量，`already_count = associated_count - new_count`。任务不存在返回 `404`；任务 subtype 不匹配或处于发送中、待对账、已完成等不可编辑状态时返回 `422` 或 `409`。

<a id="task-disassociate-product"></a>
##### 12.4.6.5 `DELETE /api/tasks/{task_id}/associate/product-vul/{vul_id}`

无 body。关联存在或已经不存在都返回相同的幂等成功结构：

```json
{
  "code": 200,
  "msg": "已解除关联",
  "data": {"task_id": 268, "vul_id": 9001}
}
```

<a id="task-disassociate-password"></a>
##### 12.4.6.6 `DELETE /api/tasks/{task_id}/associate/pwd-dict/{dict_id}`

无 body。关联存在或已经不存在都返回相同的幂等成功结构：

```json
{
  "code": 200,
  "msg": "已解除关联",
  "data": {"task_id": 269, "dict_id": 7001}
}
```

<a id="task-report"></a>
#### 12.4.7 `POST /api/tasks/{task_id}/report`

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
#### 12.4.8 `POST /api/tasks/{task_id}/report/reconcile`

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
#### 12.4.9 原始请求和响应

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

### 12.5 测试数据资源：接口 17/18/19/21/22

<a id="test-data-list"></a>
#### 12.5.1 `GET /api/test-data-interactions`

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
#### 12.5.2 `GET /api/test-data-interactions/{interaction_id}`

Path `interaction_id` 必填，无 body。Response 是列表 `items[0]` 的完整结构，不省略 `file_data/data_content/result_data`。

<a id="test-data-retry"></a>
#### 12.5.3 `POST /api/test-data-interactions/{interaction_id}/retry`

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

### 12.6 统计资源：接口 26/27

<a id="statistics-create"></a>
#### 12.6.1 `POST /api/miit-report/statistics/{interface_no}`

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
#### 12.6.2 `GET /api/miit-report/statistics`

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
#### 12.6.3 `GET /api/miit-report/statistics/{interface_no}/{record_id}`

`interface_no` 和 `record_id` 均为必填 path。Response 为 [统计创建](#statistics-create) 的完整资源结构。

<a id="statistics-update"></a>
#### 12.6.4 `PUT /api/miit-report/statistics/{interface_no}/{record_id}`

`procTime`、`ctxCode` 均可选，但至少提供一个；显式 `null` 被拒绝。

```json
{
  "procTime": "20260713000000-20260715000000",
  "ctxCode": 5
}
```

Response 为更新后的完整资源结构。

<a id="statistics-report"></a>
#### 12.6.5 `POST /api/miit-report/statistics/{interface_no}/{record_id}/report`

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
#### 12.6.6 `POST /api/miit-report/statistics/{interface_no}/{record_id}/reconcile`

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

### 12.7 前端联调顺序

1. 接口 3：部侧样例进入统一入口后，页面用工单列表/详情确认数据和系统漏洞关联。
2. 页面保存工单处置结果，再触发接口 4；`202` 时只显示“待对账”，禁止自动重复上报。
3. 接口 11/12：创建任务、关联业务数据、保存、上报；上报期间按钮禁用，`409` 表示已有有效租约。
4. 接口 17/18/19/21/22：页面只读状态和结果；仅失败且服务允许时显示 retry。
5. 接口 26/27：先创建/编辑草稿，再上报；详情页展示 `snapshot`、`stageEvidence` 和原始回执。
6. 所有 `uncertain` 对账动作必须由有权限的人工操作，并提交可追溯证据。

<!-- END ADDITIONAL MINISTRY FRONTEND API -->
