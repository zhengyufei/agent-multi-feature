# 业务统计上报 Tab 后端适配设计

## 设计基线

本设计实现已由人工 review 确认的 `verify/frontend-business-api/PRIORITY_TABS_TARGET_API_GUIDE.md` 第四章。页面仅覆盖接口 25“指令统计表上报”和接口 26“台账统计表上报”；接口 27 继续保留在既有常态化上报资源链中。

## 方案比较与决定

1. **新增页面适配服务并复用现有统计资源服务（采用）**：页面服务负责筛选、摘要、一次性上报和下载，既有服务继续负责快照、租约、协议发送和对账。边界清晰，风险最小。
2. 直接扩张 `statistics_report_resource_service.py`：文件已接近两千行，继续加入页面展示和 HTTP 语义会混合职责。
3. 让前端编排“创建草稿 → 按记录上报”：能复用现有接口，但违反已确认的一次页面操作只调用一个业务接口的契约。

## API 与兼容性

- `GET /api/miit-report/statistics`：新页面使用 `interface_no=25|26`、筛选条件和 `page/page_size`，返回 `DataResponse` 包裹的产品分页字段。
- 旧前端显式传 `offset/limit` 时继续返回原资源分页结构，并继续允许接口 27，避免本轮未修改的前端立即失效。
- `POST /api/miit-report/statistics/{interface_no}/report`：仅允许 25/26；把 `startTime/endTime` 转为协议 `procTime`，内部依次创建冻结快照、保存上报人并调用既有上报服务。
- `GET /api/miit-report/statistics/{interface_no}/{record_id}/download`：仅允许 25/26；下载实际持久化的 `request_payload` JSON。报文尚未生成返回 409，不存在返回 404。
- 原有创建、详情、编辑、按记录上报和对账接口保持不变。

## 页面摘要

- `reportNo` 使用稳定的本地/协议 `order_id`。
- `statisticsObject` 对接口 25 格式化 `workOrderDataObj.localTotal`，对接口 26 格式化 `tasStaObj`；两者统一返回可直接展示的字符串。
- 五个数量字段直接取冻结统计列。
- `uninspectReasonDistribution` 按协议 A.22 的 `exRsnLst/exRsnNumLst` 同下标组合；无有效分布时返回 `null`。
- `reporter` 取当前用户的 `username`，其次 `nick_name`，最后回退 `user_id`。它保存到已有 `snapshot_payload.pageMetadata`，不进入部侧协议报文。

## 时间语义

上报请求的 `startTime/endTime` 是协议统计周期，按北京时间无时区格式化为 `YYYYMMDDHHmmss-YYYYMMDDHHmmss`。列表的 `report_start/report_end` 只筛选实际上报时间。开始时间必须早于结束时间。

## 错误与状态

- 成功：HTTP 200，页面状态 `completed`。
- 发送结果不确定：HTTP 202，页面状态 `uncertain`。
- 部侧拒绝或数据校验失败：HTTP 422。
- 并发冲突/租约占用：HTTP 409/423。
- 外部服务不可用：HTTP 503。
- 页面响应把内部 `rejected` 归并为 `failed`，但保留 `lastError`；运维资源接口仍保留原始状态。

## 测试范围

- 纯函数测试：时间转换、两类统计对象、A.22 分布和页面状态映射。
- 服务测试：筛选、总数分页、页面上报编排、上报人持久化、冻结 JSON 下载。
- 路由测试：目标请求/响应、HTTP 状态、25/26 限制、旧 `offset/limit` 兼容。
- 回归测试：既有统计资源、协议 25/26 和数据库安装检查。

## 非目标

- 不修改前端代码。
- 不删除既有运维接口或接口 27。
- 不新增统计业务表或重复实现协议发送、租约和对账。
- 不把请求/响应证据或内部阶段证据暴露到产品列表。
