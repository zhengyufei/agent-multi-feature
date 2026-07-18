# 提案 - zheng-protocol-interfaces-5-8-15-24-29-32

## 问题 / 动机

Excel 工作计划中，郑宇飞负责的接口散在多个产品/模块口径里。feature 原范围为接口5/6、7/8、15、24、29/30/31/32；2026-07-13 在同一部侧协议主线上追加接口3/4、11/12、17/18/19/21/22、26/27。全部接口都依赖 `gate-ministry-entry-contract` 的统一入口、文件入口、响应加密、审计幂等和 mock/contract 底座。

如果这些接口只做到 ACK，联调会出现两类假完成：协议能通但业务无状态，或本地业务有记录但部委统一入口/文件通道不可信。本 feature 的动机是把完整接口清单做到最小可验收闭环，而不是扩展完整设备管理或完整漏洞管理平台。

## 目标

- 基于 `zheng/20260702/feature/gate-ministry-entry-contract` 创建独立 feature，复用统一入口、加密、审计和文件通道。
- 完成接口5/6：产品漏洞排查/修复验证工单请求与回传的 unified entry 合同、落库、状态回传证据。
- 完成接口7/8：产品漏洞预警任务请求与回调的 unified entry 合同、任务落库、最小结果回调证据。
- 完成接口15：`dataType=2,dataSubType=302` 策略协商的字段兼容、阈值协商规则、响应结构和审计证据。
- 完成接口24：`dataType=2,dataSubType=309` 平台安全设备指令注册的最小设备/指令状态、响应结构和检测工具关联。
- 完成接口29/30/31/32：事件、状态、日志、文件上报的合同、最小落库、日志链规则说明、文件32与接口33文件通道关联。
- 完成接口3/4：系统漏洞工单下发、页面处置、文件证据和结果回传闭环。
- 完成接口11/12：产品漏洞与口令字典上传任务、文件先行、业务上报和对账闭环。
- 完成接口17/18/19/21/22：`dataSubType=307` 的导入、查询导出、重试幂等和证据闭环。
- 完成接口26/27：态势与系统漏洞统计草稿、快照、文件先行、租约和结果对账闭环。
- 扩展 `cheng-mock-suite` 和 `cheng-acceptance-tests`，让上述接口有可重复的 request/response/evidence。

## 非目标 / 边界

- 不扩展 `dataSubType=307` 之外的完整测试数据产品模块；本期只实现接口17/18/19/21/22要求的五类闭环。
- 不做完整“设备管理”产品模块，不新增设备管理页面、设备全量 CRUD、设备注册接口23的完整业务闭环。
- 不做完整系统漏洞核心、完整产品漏洞知识库、完整 VPT、完整台账展示页面。
- 不要求本期接入真实扫描器；检测工具不可用时必须提供可重复 fixture 或 mock-backed evidence。
- 不把接口29-32扩展成完整周期性调度系统；本期先完成协议合同、手动触发/样例上报、文件关联和验收证据。

## 用户或运维影响

- 用户可见变更：工信部接口3-8、11-12、15、17-19、21-22、24、26-27、29-32可通过统一入口、页面资源和 mock suite 联调验证。
- 数据 / 运维变更：空库安装同步 `backend/sql/vul.sql`；旧库升级统一执行 `backend/sql/ops/zheng_protocol_interfaces_feature_upgrade.sql`，随后单独执行 `backend/sql/ops/outbound_statistics_26_27_indexes.sql`，具体顺序见 `ops.md`。
- 兼容策略：保留 gate 已有 `/api/ministry/receive` 和 `/api/ministry/file` 入口；字段名存在历史差异时优先 dual-read，并在合同测试中固定规范字段。

## 范围

| 项目 | 详情 |
|---|---|
| 类型 | C 合约/平台型 feature，跨 `vul`、`cheng-mock-suite`、`cheng-acceptance-tests` |
| 变更 services | `vul`、`cheng-mock-suite`、`cheng-acceptance-tests` |
| Data / API / runtime 资源 | `/api/ministry/receive`、`/api/ministry/file`、工单/任务、测试数据、统计、`PolicyNegotiation`、`DetectionTool`、运行证据、mock fixtures、acceptance suites |
| 主要风险 | 接口号与 subtype 混淆；接口29-32方向混淆；接口24误做成完整设备管理；日志31链式 hash 与文件32/33关联不足 |

## 完成标准

- [x] 接口3-8、11-12、15、17-19、21-22、24、26-27、29-32都有 backend contract cases 与对应业务闭环。
- [x] `cheng-mock-suite` 包含成功样例、缺参/非法枚举样例、request/response 记录和合同校验结果。
- [x] `vul` 后端测试覆盖路由、响应 envelope、业务落库/状态变化、审计幂等、文件32/33关联。
- [x] `cheng-acceptance-tests` 默认可 collect；外部 DB/backend 依赖用例显式标记，并由 managed system runner 覆盖。
- [x] 真实验证证据已写入 `verify/`；review loop 第49轮满足停止条件，最终 gate 为 `PASS`，feature phase 已进入 `ready`。
