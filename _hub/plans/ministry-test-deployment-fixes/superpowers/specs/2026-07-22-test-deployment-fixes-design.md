# 测试环境联调问题修复设计

## 目标

在不修改前端代码、不引入临时管理 API 的前提下完成四项测试环境联调修复：平台日志按发生时间范围上报、业务统计测试数据、测试数据交互测试数据，以及以测试数据库实际枚举为准修订三个 Tab 的接口文档。

## 方案选择

采用最小改动、交付分离方案：正式后端只修改平台日志上报契约；模拟数据通过独立、幂等且可清理的 SQL 提供；枚举数据库和枚举接口不变，仅按测试环境真实查询结果修订文档。拒绝增加测试数据管理 API，也不通过恢复整库制造联调数据。

## 一、平台日志按时间范围上报

接口保持 `POST /api/miit-report/device-management/platform-logs/report`，请求体由 `logIds/logReqNote` 改为且仅允许：

```json
{
  "startTime": "2026-07-22T00:00:00",
  "endTime": "2026-07-22T23:59:59"
}
```

规则如下：

- `startTime` 和 `endTime` 必填，时区形式必须一致，且开始时间严格早于结束时间。
- 按 `ledger_log.time_stamp` 闭区间筛选未删除、未成功上报的日志。
- 不设置数量上限，不接受 `logIds` 和 `logReqNote`。
- 已有未决发送由现有出站 attempt 机制继续防重、恢复或返回 202/409；不能绕开既有幂等和人工对账保护。
- 时间范围没有可发送日志时返回明确业务错误，不创建空部侧请求。
- 部侧 `procTime` 使用用户选择的开始和结束时间，而不是命中记录的最小/最大发生时间。
- 响应继续返回逐条 `items[]`，便于定位不合法日志和传输结果；顺序按发生时间、主键稳定排序。

实现边界为 HTTP 契约和按时间选取入口。现有按资源 ID 冻结快照、制品生成、出站 attempt、成功投影和对账服务继续复用，不进行无关重构。

## 二、业务统计联调数据

新增测试环境 SQL，直接向页面查询的 `command_statistics`（接口 25）和 `tas_statistics`（接口 26）写入带 `MOCK-DEPLOYMENT-20260722` 标识的记录。每类准备草稿、成功、失败三条，使列表、上报编号、上报时间、统计对象、统计数量、未排查原因和上报人均有可见样例。

SQL 要求：

- 使用 `INSERT ... SELECT ... WHERE NOT EXISTS`，重复执行不增加重复数据。
- 时间字段使用 `CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai'`。
- 不触发部侧请求，不修改正式代码，不新增 DDL。
- 单独提供清理 SQL，只删除该固定标识的数据。

## 三、测试数据交互联调数据

同一测试数据 SQL 向 `test_data_interaction` 写入 `tstType=1..6` 各一条记录，使用合法的 `2-307-<19位序列>` 业务编号和独立固定序列。状态覆盖待处理、已完成、失败和处理中；`data_content/result_data` 提供可展示的请求、响应与详情内容。

本次明确不创建真实文件和 `file_transfer_record`：类型 1/2/4 可以展示在列表，但不会虚构可下载文件；类型 3/5/6 覆盖详情和请求/响应，文件上报动作仍由真实制品决定。清理 SQL只删除六条固定测试编号。

## 四、枚举文档同步

唯一事实来源是测试环境 `192.168.1.201:5432/vul` 中 `enum_category/enum_option`，等价读取入口为 `GET /api/enum-options`。更新前必须在 VPN 可用时执行只读查询，覆盖以下十类：

- `platform_log_type`
- `audit_action`
- `platform_log_level`
- `platform_log_result`
- `tst_type`
- `test_data_status`
- `sys_vuln_status`
- `product_vuln_level`
- `unscreened_reason`
- `business_statistics_interface`

目标文档中的 code、中文名称和排序完全采用查询结果。不得用初始化 SQL、协议常量或本地旧库推测测试库值。若代码校验集合与测试库值不一致，在本 feature 的 `verify/ENUM_CODE_AUDIT.md` 列出，不在本任务中暗改代码或数据库。

需要同步的活动文档包括 `PRIORITY_TABS_TARGET_API_GUIDE.md`、`CURRENT_CODE_API_GUIDE.md`、`FRONTEND_PRODUCT_API_GUIDE.md` 和 `URL_REQUEST_RESPONSE.md`；历史差距文档只增加“已被本次需求变更替代”的说明，不重写历史结论。

## 五、验证与安全

- 平台日志采用 TDD：先验证旧 `logIds/logReqNote` 被拒绝、闭区间筛选、排除已成功记录、空范围错误、选定范围写入 `procTime`，再修改生产代码。
- SQL 先在专用 `codex_*` PostgreSQL 数据库执行两次验证幂等，再执行清理并验证只删除固定测试记录。
- 文档通过脚本对照测试库查询结果，确保十类枚举逐项一致。
- 测试环境 SQL 由用户或运维显式执行；自动化测试和开发过程不得写入共享测试库。
- review loop 固定三轮。每轮审查需求正确性、回归/并发/持久化及安全/运维；P0 问题不受三轮上限约束，其他问题在第三轮完成裁决后停止。

## 非目标

- 不修改前端代码。
- 不增加模拟数据 API。
- 不修改枚举接口结构、数据库枚举或协议常量。
- 不为测试数据交互伪造文件内容。
- 不为平台日志时间范围设置条数上限。
