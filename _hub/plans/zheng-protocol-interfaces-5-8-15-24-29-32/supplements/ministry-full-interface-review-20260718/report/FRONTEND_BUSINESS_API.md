# 前后端业务 API

本文件只列浏览器调用的业务资源，不包含部侧统一入口、文件分片入口和 `UPSTREAM_*`。
完整的必填/可选参数、Request 与 Response 示例继续以
[URL_REQUEST_RESPONSE.md](../../../verify/frontend-business-api/URL_REQUEST_RESPONSE.md) 为准。

## 接口到页面资源

| 部侧接口 | 页面资源 | 复用方式 |
| --- | --- | --- |
| 3-6 | `/api/work-orders`、`/api/work-orders/{id}`、`/api/work-orders/{id}/report` | 复用工单列表、详情、编辑、上报 |
| 7-14 | `/api/tasks`、`/api/tasks/{id}`、`/api/tasks/{id}/report` | 复用任务列表、详情、编辑、上报 |
| 15/16 | `/api/miit-report/device-management/policy-negotiations*` | 复用并调整策略资源 |
| 17-22 | `/api/test-data-interactions*` | 复用测试数据交互资源 |
| 23/24/28 | `/api/detection-tools*`、`/api/miit-report/device-management/device-info` | 复用设备和平台注册资源 |
| 25-27 | `/api/miit-report/statistics*` | 统一复用统计列表、详情、编辑、上报 |
| 29 | `/api/miit-report/device-management/platform-events*` | 复用并调整事件资源，支持 `Idempotency-Key` |
| 30 | `/api/miit-report/device-management/monitor-data` | 复用并调整状态资源，支持 `Idempotency-Key` |
| 31 | `/api/miit-report/device-management/platform-logs*` | 复用日志列表、详情、上报 |
| 32 | `/api/miit-report/device-management/report-files*` | 复用文件元数据、上传和上报资源 |

接口 1/2/33 没有独立页面资源。认证由后端维护，真实文件内容由后端文件通道处理。

## 共用出站记录

接口 16/23/28/29/30/31 共用以下浏览器管理接口：

| Method | URL | 用途 |
| --- | --- | --- |
| `GET` | `/api/miit-report/device-management/ministry-outbound-attempts` | 查询出站记录 |
| `GET` | `/api/miit-report/device-management/ministry-outbound-attempts/{id}` | 查看冻结请求与回执 |
| `POST` | `/api/miit-report/device-management/ministry-outbound-attempts/{id}/report` | 重试确定失败的记录 |
| `POST` | `/api/miit-report/device-management/ministry-outbound-attempts/{id}/reconcile` | 对账 `uncertain` 记录 |

页面只有在业务资源和 attempt 均显示 `completed` 时才能展示“已上报”。`uncertain` 必须展示为待对账，不能提供普通重试按钮。
