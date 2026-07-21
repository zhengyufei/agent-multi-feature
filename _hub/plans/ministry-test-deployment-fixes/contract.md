# 契约 - ministry-test-deployment-fixes

即使没有跨 service 契约，也保留本文件。不适用的章节写“无”。

## 数据结构

平台日志上报请求删除 `logIds/logReqNote`，改为必填 `startTime/endTime`。响应结构不变。

## Service 接口

| 接口 | Provider | Consumer | Request / Response | 兼容性 |
|---|---|---|---|---|
| `POST /api/miit-report/device-management/platform-logs/report` | vul backend | vul frontend | `{startTime,endTime}` / 逐条结果 | 请求不向后兼容；响应兼容 |

## Events / Messages

| Channel | Producer | Consumer | Payload |
|---|---|---|---|
| | | | |

## 共享字段

| 字段 | Object | Producer | Consumer | 默认行为 |
|---|---|---|---|---|
| | | | | |

## 兼容性备注

- 新字段：`startTime`、`endTime`。
- 删除字段：`logIds`、`logReqNote`。
- Dual-write / dual-read：无。
- Versioning：原 URL 原地修改。
- 所有 service 升级前的行为：旧后端只接受 `logIds`；前后端必须同步切换请求体。

