# 部侧接口1-33全量覆盖矩阵

- 协议来源：[工信部接口示例2025 V2.2解析稿](../../verify/local-mock-interface-report/additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md)
- 状态说明：`not_reviewed`表示本批次尚未形成fresh结论，不代表接口未实现；`coverage_gap`只能在代码和测试定位后使用。
- 前端边界：仅浏览器调用的后端业务API属于前后端接口；部侧统一入口、文件通道和`UPSTREAM_*`不计入前端URL。

| 接口 | 协议名称 | 方向 | 协议路由 | 生产实现 | 前端业务API | Mock | Acceptance/系统 | 本轮状态 |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 获取省平台认证凭证 | 部到省 | 非加密认证 | not_reviewed | 不需要页面资源 | not_reviewed | not_reviewed | not_reviewed |
| 2 | 获取部平台认证凭证 | 省到部 | 非加密认证 | not_reviewed | 不需要页面资源 | not_reviewed | not_reviewed | not_reviewed |
| 3 | 系统漏洞工单请求 | 部到省 | `orderType=1, orderSubType=31..34` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 4 | 系统漏洞工单回传 | 省到部 | `orderType=1, orderSubType=41..44` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 5 | 产品漏洞工单请求 | 部到省 | `orderType=1, orderSubType=11/12` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 6 | 产品漏洞工单回传 | 省到部 | `orderType=1, orderSubType=21/22` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 7 | 产品漏洞预警任务 | 部到省 | `orderType=2, orderSubType=101` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 8 | 预警任务回调 | 省到部 | `orderType=2, orderSubType=101` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 9 | 产品漏洞同步任务 | 部到省 | `orderType=2, orderSubType=102` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 10 | 口令字典同步任务 | 部到省 | `orderType=2, orderSubType=103` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 11 | 产品漏洞上传任务 | 省到部 | `orderType=2, orderSubType=104` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 12 | 口令字典上传任务 | 省到部 | `orderType=2, orderSubType=105` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 13 | 跨级联动任务请求 | 部到省 | `orderType=2, orderSubType=106/1061..1063` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 14 | 跨级联动任务回传 | 省到部 | 与接口13关联 | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 15 | 部侧发起策略协商 | 部到省 | `dataType=2, dataSubType=302` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 16 | 下级平台策略协商 | 省到部 | `dataType=2, dataSubType=302` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 17 | 预警资产测试数据 | 部到省 | `dataSubType=307, tstType=1` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 18 | VPT系统漏洞定级数据 | 部到省 | `dataSubType=307, tstType=2` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 19 | 漏管台账日志查询 | 双向闭环 | `dataSubType=307, tstType=3` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 20 | VPT文件下发 | 部到省 | `dataSubType=307, tstType=4` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 21 | 系统漏洞查询 | 双向闭环 | `dataSubType=307, tstType=5` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 22 | 系统漏洞组合查询 | 双向闭环 | `dataSubType=307, tstType=6` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 23 | 平台安全设备注册 | 省到部 | `dataType=2, dataSubType=308` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 24 | 平台安全设备指令 | 部到省 | `dataType=2, dataSubType=309` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 25 | 指令统计表上报 | 省到部 | `dataType=1, dataSubType=201` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 26 | 台账统计表上报 | 省到部 | `dataType=1, dataSubType=202` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 27 | 系统漏洞表上报 | 省到部 | `dataType=1, dataSubType=203` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 28 | 下级平台注册 | 省到部 | `dataType=2, dataSubType=301` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 29 | 下级平台事件上报 | 省到部 | `dataType=2, dataSubType=303` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 30 | 下级平台状态上报 | 省到部 | `dataType=2, dataSubType=304` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 31 | 下级平台日志上报 | 省到部 | `dataType=2, dataSubType=305` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 32 | 下级平台文件上传 | 省到部 | `dataType=2, dataSubType=306` | not_reviewed | not_reviewed | not_reviewed | not_reviewed | not_reviewed |
| 33 | 文件传输通道 | 双向 | `dataType=0, dataSubType=0` | not_reviewed | 不需要页面资源 | not_reviewed | not_reviewed | not_reviewed |

## 共享链路矩阵

| 链路 | 涉及接口 | 本轮状态 | 证据 |
| --- | --- | --- | --- |
| 非加密认证与token生命周期 | 1/2及所有出站 | not_reviewed | 尚未运行本轮验证 |
| 统一加密入口、精确路由、ACK、审计与幂等 | 3/5/7/9/10/13/15/17-22/24 | not_reviewed | 尚未运行本轮验证 |
| 工单与任务页面闭环、回传、租约和对账 | 3-14 | not_reviewed | 尚未运行本轮验证 |
| 文件元数据、分片、归档、OSS与清理 | 3-14/17-22/27/31-33 | not_reviewed | 尚未运行本轮验证 |
| 测试数据DSL、导入导出与worker | 17-22 | not_reviewed | 尚未运行本轮验证 |
| 注册、策略、设备、事件、状态和日志 | 15/16/23/24/28-32 | not_reviewed | 尚未运行本轮验证 |
| 统计快照与上报 | 25-27 | not_reviewed | 尚未运行本轮验证 |
| Mock/Acceptance Oracle独立性 | 1-33 | not_reviewed | 尚未运行本轮验证 |
