# zheng-device-management 新 Feature 启动交接

面向新 session：请基于当前已完成的 `gate-ministry-entry-contract` feature 分支，启动一个独立的“设备管理”feature。这个 feature 不是继续做测试数据交互 `dataSubType=307`，也不是一次性实现全部工信部接口号，而是先把项目内“设备管理”相关的本地模型、现有 API、状态数据、证据链和后续协议对接边界梳理清楚并补齐。

## 建议 Feature

- 建议 feature id：`zheng-device-management`
- 建议 base 分支：`zheng/20260702/feature/gate-ministry-entry-contract`
- 不建议直接从 `master` 启动，因为当前 base 已完成工信部统一入口、验证码、审计、mock、验收测试和本地 PostgreSQL/Redis 配置闭环；新 feature 应复用这些基础能力。
- 当前 feature 状态：`gate-ministry-entry-contract` 已完成 verify，后端、mock、acceptance test 均通过；尚未 push 是因为本机 VPN 未开启。

## 当前 Base 已提供的基础

`gate-ministry-entry-contract` 已完成以下与新 feature 有关的基础工作：

- 工信部统一入口 `/platform/api` 的 XML 解析、验证码校验、错误响应、审计回放和文件上报基础语义已收敛。
- 本地真实 PostgreSQL 和 Redis 已接入，项目可以在本机环境启动并读取配置。
- `cheng-mock-suite` 和 `cheng-acceptance-tests` 已形成独立外部测试仓，后续 feature 可以继续扩展跨分支一致性验证。
- 已建立“先 mock/test 固化语义，再重构或新增接口”的工作方式，避免新 feature 在协议语义上偏离旧系统或文档。

## Excel 背景

`D:\work\multi-feature_cheng\docs\工作计划.xlsx` 的 `功能列表` 中，`设备管理` 是一个模块级任务，包含多条不同负责人和不同完成状态的工作：

- 下级平台注册：负责人高潮，备注为已提供接口。
- 下级平台策略协商：负责人高潮，备注为已提供接口并已联调。
- 平台安全设备注册：负责人国华，备注为已完成联调。
- 下级平台事件上报：负责人高潮，备注为已提供接口并已联调。
- 下级平台状态消息上报：负责人高潮，备注为已提供接口并已联调。
- 下级平台日志上报：负责人国华，备注为不需要工具指令相关已提供接口。
- 下级平台文件上传：负责人高潮，备注为已提供接口，点击上报已完成，实际向工信部上传未做。
- 测试数据交互：负责人郑宇飞，计划完成时间为 2026-07-06。

这里容易混淆：`测试数据交互` 和 `设备管理` 在 Excel 中相邻，但不应该默认合并成同一个 feature。`测试数据交互` 更像围绕测试数据类型和 `307` 数据流的协议功能；`设备管理` 更像围绕平台、设备、工具、状态、事件、日志、文件、能力参数的模块治理和数据闭环。建议分开推进。

## 本 Feature 要解决的问题

本 feature 的核心问题是：当前项目已经存在一些设备管理相关代码和协议入口，但“设备管理”作为本地业务模块的边界、数据来源、状态流转和后续对接点还没有被清晰固化。

建议本 feature 先完成以下目标：

- 梳理现有设备管理相关代码，包括本地设备信息、平台扩展信息、检测工具信息、事件/状态/日志/文件上报相关服务。
- 明确本地模型与规范概念的对应关系，例如平台 hash、设备 hash、设备类型、设备注册参数、能力参数、策略协商参数、状态消息和证据文件。
- 稳定项目内已有的设备管理 API 或服务行为，补足必要的 mock 和测试，确保它们能在当前本地 PostgreSQL/Redis 环境下稳定运行。
- 把已经能做的本地闭环和仍需要协议侧 feature 承接的缺口分开记录，避免后续把“模块治理”和“接口号实现”混在一起。

## 建议关注的代码区域

启动新 session 后，优先扫描这些路径：

- `features/gate-ministry-entry-contract/vul/backend/app/api/miit_report_device_management_api.py`
- `features/gate-ministry-entry-contract/vul/backend/app/tests/api/miit_report_device_management/`
- `features/gate-ministry-entry-contract/vul/backend/app/models/detection_tool.py`
- `features/gate-ministry-entry-contract/vul/backend/app/models/key_value_store.py`
- `features/gate-ministry-entry-contract/vul/backend/app/models/platform_extra.py`
- `features/gate-ministry-entry-contract/vul/backend/app/services/data_transfer_service.py`
- `features/gate-ministry-entry-contract/vul/backend/app/services/scheduler_service.py`

如需查规范背景，可参考：

- `D:\work\multi-feature_cheng\docs\D-2025年网络安全技术手段修订规范-漏洞平台.parsed.md`
- `D:\work\multi-feature_cheng\docs\基础电信企业安全漏洞管理平台接口示例2025-V2.2-拆解说明.md`
- `D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\master-contract-drift-report.md`
- `D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\EVIDENCE.md`

## 建议阶段计划

### T0：创建隔离 Feature

使用 multi-feature 工作流创建 `zheng-device-management`，base 指向当前 feature 分支：

```text
base_branch: zheng/20260702/feature/gate-ministry-entry-contract
```

创建后刷新 feature board，并检查是否与现有 feature 的 API、数据库对象或测试资源冲突。

### T1：现状盘点

盘点设备管理相关 API、model、service、scheduler 和测试，形成一份现状说明。重点区分三类内容：

- 已存在且可以稳定运行的本地能力。
- 已有代码但语义不完整、测试不足或字段映射不清的能力。
- 只属于协议接口实现的能力，应交给后续更小的协议 feature。

### T2：模型和术语收敛

把项目内字段与规范术语整理成一张映射表，至少覆盖：

- 平台标识、平台 hash、本级平台、下级平台。
- 安全设备、检测工具、设备 hash、设备类型。
- 注册参数、能力参数、策略协商参数。
- 状态、事件、日志、文件证据。

这一步的产物应写入 `_hub/plans/zheng-device-management/`，作为后续协议开发和测试用例的依据。

### T3：补齐本地行为测试

基于现有 mock/test 方式，为设备管理本地行为补最小覆盖。优先覆盖：

- 本地设备或工具记录的创建、读取、更新路径。
- 平台扩展信息或 key-value 配置读取路径。
- 状态、事件、日志、文件元数据进入服务层时的成功和错误路径。
- Redis 或 PostgreSQL 为空、缺字段、重复数据时的稳定行为。

测试应尽量保持在模块边界内，不在这个阶段强行扩展全部外部协议用例。

### T4：实现小范围修正

只修正 T1-T3 暴露出的设备管理本地语义问题，例如字段名不一致、默认值错误、状态流转不清、异常响应不稳定、测试夹具缺失。避免在本 feature 中同时展开大规模接口号开发。

### T5：Review 和交付报告

完成后执行 review loop，终止条件仍为无 P0/P1/P2 问题。最后生成：

- `_hub/plans/zheng-device-management/verify/EVIDENCE.md`
- `_hub/plans/zheng-device-management/device-management-summary.md`
- 如发现旧系统或规范歧义，单独生成 drift/gap 报告，供项目负责人判断。

## 明确不放入本 Feature 的内容

为避免 feature 失控，建议本次不做：

- `dataSubType=307` 的测试数据交互完整实现。
- 全部工信部协议接口号的一次性实现。
- 下级平台策略协商、事件、状态、日志、文件上传的全链路生产联调。
- 扫描器或外部安全设备 agent 的真实接入。
- 生产环境 DDL 或部署脚本变更，除非 T1-T3 明确证明本地模型缺失且当前 feature 必须补齐。

## 和后续 Feature 的关系

本 feature 完成后，建议再拆出更明确的协议 feature：

- `zheng-test-data-307`：专注测试数据交互，不承接整个设备管理模块。
- `zheng-policy-device-command`：专注策略协商、设备指令注册或查询等协议点。
- `zheng-runtime-evidence-reporting`：专注事件、状态、日志、文件证据的上报链路。

这样拆分后，每个 feature 都可以独立 mock、独立验证、独立 review，也更容易判断是否与旧系统语义一致。

## 新 Session 启动提示词

可以在新 session 中这样开始：

```text
请基于 D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\next-feature-zheng-device-management-handoff.md 启动 zheng-device-management feature。

要求：
1. base 使用 zheng/20260702/feature/gate-ministry-entry-contract。
2. 先读取 handoff、feature board、当前 gate-ministry-entry-contract 的 verify evidence。
3. 不要把 dataSubType=307 测试数据交互和设备管理混在一个 feature 中。
4. 先盘点设备管理本地模型、API、service、测试现状，写出阶段计划，再开始开发。
5. 开发完成后执行 review loop 和 feature-verify，保留 md 报告。
```
