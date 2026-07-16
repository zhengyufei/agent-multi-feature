# 接口5/6、7/8、15、24、29-32前后端业务 API 交付件

- 后端交付分支：`codex/20260713/zheng-ministry-interfaces-3-4-11-12-17-19-21-22-26-27`
- 历史分析基线：本地 `master@391e516`；当前可复跑版本由 [EVIDENCE](../EVIDENCE.md) 的 run ID 固定
- 前端基础地址：`${VITE_APP_BASE_API}`，下列 URL 均包含后端 `/api` 前缀
- 鉴权：页面登录后携带 `Authorization: Bearer <token>`
- 边界：前端不调用 `/api/ministry/receive`、协议兼容直连接口或部侧 `UPSTREAM_*` URL
- 说明：每个 URL 都独立列出参数、Request 和 Response，不要求读者跳转到其他接口补全结构

## 1. URL 总表

| 部委接口 | Method | URL | 状态 | 页面动作 |
| --- | --- | --- | --- | --- |
| 5 | `GET` | [`/api/work-orders`](#api-work-orders-list) | **新增** | 工单列表 |
| 5 | `GET` | [`/api/work-orders/{work_order_id}`](#api-work-orders-detail) | **新增** | 工单详情 |
| 5 | `PUT` | [`/api/work-orders/{work_order_id}`](#api-work-orders-update) | **新增** | 保存处置结果 |
| 6 | `POST` | [`/api/work-orders/{work_order_id}/report`](#api-work-orders-report) | **新增** | 回传接口6 |
| 7 | `GET` | [`/api/tasks`](#api-tasks-list) | **已有复用，不改URL** | 任务列表 |
| 7 | `GET` | [`/api/tasks/{task_id}`](#api-tasks-detail) | **已有复用，不改URL** | 任务详情 |
| 7/8 | `PUT` | [`/api/tasks/{task_id}`](#api-tasks-update) | **已有复用，不改URL** | 保存101任务处置结果 |
| 8 | `POST` | [`/api/tasks/{task_id}/report`](#api-tasks-report) | **新增** | 回传接口8 |
| 15 | `GET` | [`/api/miit-report/device-management/policy`](#api-policy-get) | **已有复用，内部数据衔接修改** | 读取策略 |
| 15 | `POST` | [`/api/miit-report/device-management/policy`](#api-policy-save) | **已有复用，不改URL** | 保存并协商上报 |
| 15 | `GET` | [`/api/miit-report/device-management/policy/history`](#api-policy-history) | **已有复用，不改URL** | 协商历史 |
| 24 | `GET` | [`/api/detection-tools/registered-search`](#api-detection-tools-registered-search) | **已有复用，不改URL** | 查看安全设备和 `req_act` |
| 29 | `GET` | [`/api/miit-report/device-management/platform-events`](#api-platform-events-list) | **已有复用，不改URL** | 事件列表 |
| 29 | `POST` | [`/api/miit-report/device-management/platform-event`](#api-platform-event-create) | **已有复用，内部证据修改** | 填写并上报事件 |
| 30 | `GET` | [`/api/miit-report/device-management/monitor-data`](#api-monitor-data-get) | **已有复用，不改URL** | 读取平台状态 |
| 30 | `POST` | [`/api/miit-report/device-management/monitor-data?is_report=0`](#api-monitor-data-save) | **已有复用，不改URL** | 保存状态 |
| 30 | `POST` | [`/api/miit-report/device-management/monitor-data?is_report=1`](#api-monitor-data-report) | **已有复用，不改URL** | 上报状态 |
| 31 | `GET` | [`/api/miit-report/device-management/platform-logs`](#api-platform-logs-list) | **新增** | 日志列表和详情数据 |
| 31 | `POST` | [`/api/miit-report/device-management/platform-logs/report`](#api-platform-logs-report) | **新增** | 批量上报日志 |
| 32 | `GET` | [`/api/miit-report/device-management/report-files`](#api-report-files-list) | **已有复用，不改URL** | 文件列表 |
| 32 | `POST` | [`/api/miit-report/device-management/report-files/upload`](#api-report-files-upload) | **已有复用，不改URL** | 上传并保存文件 |
| 32 | `DELETE` | [`/api/miit-report/device-management/report-files/{report_file_id}`](#api-report-files-delete) | **已有复用，不改URL** | 删除未上报文件 |
| 32 | `POST` | [`/api/miit-report/device-management/report-files/{report_file_id}/report`](#api-report-files-report) | **已有复用，内部链路修改** | 上报元数据和文件分片 |

本轮新增 URL 共 7 个，其余 URL 均复用现有接口。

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

## 4. 接口15：策略协商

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
### 4.2 `POST /api/miit-report/device-management/policy`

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
| Body | `log_ids` | 是 | `integer[]`，长度 `1..100` | 日志数据库主键列表；后端去重 |
| Body | `log_req_note` | 否 | `string/null`，最大256 | 本次日志请求说明 |

**Request**

```http
POST /api/miit-report/device-management/platform-logs/report
Authorization: Bearer <token>
Content-Type: application/json

{"log_ids":[31,32],"log_req_note":"manual report"}
```

**Response 200**

```json
{
  "code": 200,
  "msg": "平台日志上报成功",
  "data": {
    "order_id": "2-305-2026071100000000001",
    "log_ids": [31,32],
    "report_time": "2026-07-11T19:33:00",
    "ministry_status_code": 0,
    "ministry_status_text": "success"
  }
}
```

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
5. 接口29的新增事件接口、接口15策略保存接口和接口30状态上报接口在一次请求中同时执行保存与上报，应直接展示后端 `msg`。

## 11. 验证状态

最终本地验证：

```text
Backend full                         1811 passed, 14 skipped
Mock full                             373 passed
Acceptance default                    345 passed, 49 skipped
Added-interface managed system         90 passed
Original-interface managed system      22 passed
Historical parse/system              7/14 passed
```

精确命令、run ID、数据库隔离方式和原始证据见 [EVIDENCE](../EVIDENCE.md)。这些是本地自证，不等同于生产部署或工信部联合调试。
