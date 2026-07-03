# 契约 - gate-ministry-entry-contract

## 数据结构

| 对象 | 字段 | 说明 |
| --- | --- | --- |
| outer request | `orderID/orgCode/ispCode/ctxCode/reqMsgCnt` | 工信部统一入口外层信封 |
| outer response | `orderID/statusCode/statusText/rspMsgCnt` | 工信部统一入口外层响应 |
| encryption headers | `X-Enc-Key/X-Enc-Key-G/X-Enc-Nonce/X-Enc-Auth-Tag` | 业务体加密响应头 |
| file headers | `X-Enc-Key/X-Enc-Key-G/X-Enc-Nonce/X-Enc-Auth-Tag/X-Enc-Auth-Tag-File` | 文件入口加密响应头 |
| routing key | `orderType/orderSubType` | 工单/任务类分发字段 |
| routing key | `dataType/dataSubType` | 数据传输类分发字段 |

## Service 接口

| 接口 | Provider | Consumer | Request / Response | 兼容性 |
| --- | --- | --- | --- | --- |
| `POST /api/ministry/receive` | vul | 工信部/部侧平台 | outer envelope + encrypted inner message | 向后兼容 direct API；统一入口按规范修正 |
| `POST /api/ministry/file` | vul | 工信部/部侧平台 | multipart `fileChunk` + encrypted metadata | 兼容规范文件通道 |

## 路由契约

| 场景 | 规范字段 | 目标 |
| --- | --- | --- |
| 5/6 工单 | `orderType=1, orderSubType=11/21` | 工单 handler |
| 7/8 任务 | `orderType=2, orderSubType=101` | 任务 handler |
| 15/16 策略 | `dataType=2, dataSubType=302` | 策略协商 handler |
| 17-22 测试数据 | `dataType=2, dataSubType=307` + `tstType=1..6` | 测试数据 handler |
| 23/24 设备 | `dataType=2, dataSubType=308/309` | 设备注册/指令 handler |
| 25/26/27 统计 | `dataType=1, dataSubType=201/202/203` | 统计/常态化 handler |
| 28-32 设备运行 | `dataType=2, dataSubType=301/303/304/305/306` | 平台注册/事件/状态/日志/文件 handler |
| 33 文件 | `dataType=0, dataSubType=0` | 文件入口 |

## Events / Messages

无 MQ 或异步消息契约。本 feature 不引入消息队列。

## 共享字段

| 字段 | Object | Producer | Consumer | 默认行为 |
| --- | --- | --- | --- | --- |
| `orderID` | outer envelope | 工信部/本平台 | 双方 | 幂等主键之一 |
| `dataType/dataSubType` | inner message | 工信部/本平台 | dispatcher/handler | 数据类接口主路由 |
| `orderType/orderSubType` | inner message | 工信部/本平台 | dispatcher/handler | 工单/任务主路由 |
| `sign` | inner message | 双方 | 双方 | 用 caller public key 验证 |
| `rspMsgCnt` | outer response | 本平台 | 工信部 | 加密后的 inner response |

## 兼容性备注

- 新字段：如果新增原始报文/幂等表，只影响内部存储。
- Dual-read：实现阶段可同时接受旧代码内部 `orderSubType` 和规范 `dataSubType`，但对外响应必须按规范字段。
- Versioning：本 feature 不引入公开版本号。
- 所有 service 升级前的行为：direct API 保留；旧 `/ministry/receive` 测试路径不再作为验收依据。
