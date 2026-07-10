# zheng-device-management 人工 Review 记录

## 使用约定

本文件记录人工 Review 的问题、讨论和处置结论。每一项必须明确当前 feature 范围、证据来源、结论和验证状态；`verify/REVIEW_LOOP.md` 仅记录自动 review 与验证轮次。

## 简说

| 编号 | 范围 | Review 点 | 当前结论 | 详情 |
| --- | --- | --- | --- | --- |
| R1 | `miit_report_device_management_api.py` | 设备管理 API 的大范围改动是否与 feature 目标一致 | 审查中：确认不是新增路由，而是本地记录语义、唯一性防护和契约说明的集中修正 | [R1](#r1-设备管理-api-改动范围与必要性) |
| R2 | `config.py` | 协议配置是否仅为本地调试、是否会削弱运行环境安全 | 已复查：仅 `TEST_MODE` 服务测试 mock，默认关闭；其余为协议运行参数和安全限额 | [R2](#r2-协议配置的运行边界) |
| R3 | `client2.py` | 部委出站客户端的本 feature 改动范围及其与设备管理 API 的连接关系 | 审查中：相对当前 feature 基线仅 `+62/-55`，需确认其启用责任与交付边界 | [R3](#r3-部委出站客户端的范围与启用责任) |
| R4 | `schemas/miit/base.py` | 大规模协议模型变更是否改变既有契约 | 已复查：视觉 diff 很大，但 AST 仅识别出三类真实模型行为变化；相关契约测试通过 | [R4](#r4-部委基础模型的变更范围) |
| R5 | `data_transfer_service.py` | 307 测试数据交互是否从占位落库变为可验证的文件交付闭环 | 审查中：实现真实且较大；文件类完成关联闭环，查询导出类仍明确不可用 | [R5](#r5-307-测试数据交互服务的实现边界) |
| R6 | `verify/local-mock-interface-report/` | 验收报告包是否已按当前交付模板完整收口 | 已修复：中文主报告补齐逐 case 详解并纳入 Round 18 最新证据 | [R6](#r6-验收报告包的完整性) |
| R7 | `sql/zheng_device_management_handoff.sql` | 模型/服务涉及的 DB 变更是否已进入运维 SQL | 已复查：当前 feature 的实际形状与约束变更均已固化，且有重复执行验证 | [R7](#r7-数据库变更与运维-sql-对应关系) |

## R1 设备管理 API 改动范围与必要性

- **涉及文件**：`features/zheng-device-management/vul/backend/app/api/miit_report_device_management_api.py`
- **对比基线**：`zheng/20260702/feature/gate-ministry-entry-contract`
- **当前状态**：审查中
- **初步事实**：相对基线为 `+232/-191`；相对当前 HEAD 的未提交修改为 `+115/-143`。路由路径、HTTP 方法和请求模型没有新增；改动集中在本地记录语义、`key_value_store` 重复记录处理、PostgreSQL 并发锁、确定性排序、以及 OpenAPI 描述和格式整理。
- **OpenAPI tag 判断**：`tags` 仅用于 `/api/docs` 和 `/api/openapi.json` 的接口分组；项目内未发现前端、mock 或验收测试按该字符串调用接口，路由、鉴权、请求响应和实际业务行为均不受影响。改名目的是把“未发生部委外联”的接口从“工信部上报”语义中剥离，避免 Swagger 使用者误判已完成上报。
- **兼容性边界**：若存在工作区外的 OpenAPI 客户端生成流程，tag 可能影响其代码分组或展示名称，但不影响 URL 或 HTTP 调用。产品或前端若将 Swagger 分组直接展示给终端用户，则“设备管理”会比“设备管理本地记录”更适合作为一级名称；本地记录边界可保留在接口 summary 和 description 中。
- **本轮人工 Review 处置**：在 API 文件中保留中文维护注释，明确“工信部上报设备管理”至“设备管理本地记录”的文案调整，以及事件、登记、策略、监控、文件接口不执行部委外联的边界；避免后续维护者将原有文案误认为既定业务设计。
- **待核查**：逐项判断本地记录语义是否符合前端联调边界，重复数据返回 `409` 与 advisory lock 是否符合数据库和历史数据治理策略，及本文件中格式调整是否有不必要扩散。

## R2 协议配置的运行边界

- **涉及文件**：`features/zheng-device-management/vul/backend/app/config.py`
- **对比基线**：`zheng/20260702/feature/gate-ministry-entry-contract`
- **当前状态**：已复查
- **来源归属**：当前工作树没有该文件的未提交修改；差异来自已在当前 HEAD 历史中的部委协议提交 `3883689` 和后续加固提交 `8a1ae4f`，不属于设备管理接口的临时本地调试改动。
- **运行配置**：`SELF_PLATFORM_API_ADDRESS` 用于平台注册 token 请求中的回调 `domain`；`UPSTREAM_*_URL` 用于把不同协议子指令路由至工单、文件、设备和统计端点；文件上限与审计 lease 用于入站文件和 ACK/replay 的运行保护。
- **测试配置**：`TEST_MODE` 只控制 `/api/ministry/upload` 的测试 mock 与相应测试路径，默认 `False`。测试已断言开发环境不指向该 mock；后续加固移除了匿名 mock 上传白名单，并将默认 `UPSTREAM_BASE_URL` 从本机地址改为空，使未配置上游时快速失败。
- **环境注意事项**：`.env.dev` 已覆盖上游 URL，但未显式覆盖 `SELF_PLATFORM_API_ADDRESS`；部署环境应按实际可回调地址通过环境变量覆盖它，不能依赖代码中的示例默认值。

## R3 部委出站客户端的范围与启用责任

- **涉及文件**：`features/zheng-device-management/vul/backend/app/integrations/ministry_conn/client2.py`
- **对比基线**：`388368997bd94e43358d6e830d23c95fb2022802`
- **当前状态**：审查中
- **初步事实**：基线已经包含该通用出站客户端。当前相对基线为 `+62/-55`：已提交部分 `+8/-9` 移除了原始响应体和解密响应体的 debug 日志，避免敏感协议数据进入日志；当前工作区部分为 `+54/-46`。
- **当前工作区调整**：相对 HEAD 的 `+54/-46` 主要是格式整理；实质调整为统一在普通数据、文件上传和单分片上传前校验 `UPSTREAM_BASE_URL`，并修正数据传输 orderID 生成字段为 `dataType`。
- **待核查**：当前生产代码未发现对该模块的 import/call-site。设备管理本地记录接口也不直接调用它；需确认真实部委出站由哪个调度/服务触发，或明确本 feature 仅交付本地记录与 307 入站链路而不承诺 301-306 主动上报。

## R4 部委基础模型的变更范围

- **涉及文件**：`features/zheng-device-management/vul/backend/app/schemas/miit/base.py`
- **对比基线**：`388368997bd94e43358d6e830d23c95fb2022802`
- **当前状态**：已复查
- **差异规模**：`+1110/-743`，且相对当前 HEAD 相同，说明为当前工作区的集中模型重排。
- **视觉差异原因**：所有 Pydantic `Field(...)` 定义被统一拆行、导入改为分组形式、补齐大量文档排版。AST 比较确认没有新增或删除模型类；除下列项目外，其余字段名、类型、默认值和校验表达式未改变。
- **真实行为变化**：
  - `DataTransferBodyBase.datatype` 更正为协议字段 `dataType`，与部委数据报文及出站 orderID 生成一致。
  - `FileInfo.svcType` 从 `BizScenarioType` 改为 `FileType`，使文件元数据按“文件业务类型”而非泛业务场景校验。
  - `FileInfo` 新增 `fileID/fileId`、`fileMD5/fileMd5/md5` 兼容字段；同义字段同时出现但值不一致时拒绝，防止 307 文件元数据歧义。
- **验证**：`python -m pytest backend/tests/test_ministry_contract_templates.py -q`，`38 passed`（另有 2 条既有 SQLModel/Pydantic 弃用告警）。

## R5 307 测试数据交互服务的实现边界

- **涉及文件**：`features/zheng-device-management/vul/backend/app/services/data_transfer_service.py`
- **对比基线**：`388368997bd94e43358d6e830d23c95fb2022802`
- **当前状态**：审查中
- **差异规模**：`+767/-31`。AST 比较确认既有处理器中仅 `handle_test_data_interaction` 被改写，新增 30 个 307 专用辅助方法；并非对其他数据传输处理器的大范围重构。
- **基线行为**：只将原始请求落一条 `TestDataInteraction` 记录，并直接返回成功；不校验 `tstType`、不记录失败结果、不校验文件元数据，也不关联 `/file` 接收结果。
- **当前实现**：
  - 校验 `tstReqParams.tstType`、顶层/嵌套 type 一致性、可选审计字段、长度和整数范围；失败同样落库审计并返回 `tstProcRslt=-1` 与错误原因。
  - 对文件类 `tstType` 1/2/4 校验文件数量、业务类型、文件 ID/摘要别名冲突、分片元数据和重复条目。
  - 通过 19 位 `orderID` 尾号关联 `/file` 入站记录，使用行锁确认所有分片、接收方向、解压状态和落盘目录均完整，再在嵌套事务中补齐可安全合并的元数据并记录 307 来源。
  - 成功时持久化规范化文件元数据、处理结果与最小审计内容；不把未校验的任意原始 payload 直接写入审计字段。
- **功能边界**：六类 type 均有明确响应和审计。其中 1/2/4 具备文件交付闭环；3/5/6 会校验必需查询条件后返回 `test data query export is unavailable`，当前不承诺查询/导出实际实现。
- **验证**：`python -m pytest backend/tests/test_ministry_test_data_307_service.py -q`，`100 passed`（另有 2 条既有 SQLModel/Pydantic 弃用告警）。

## R6 验收报告包的完整性

- **涉及路径**：`_hub/plans/zheng-device-management/verify/local-mock-interface-report/`
- **当前状态**：已修复
- **已具备**：`REPORT.md`、`OPS_INTERFACE_GUIDE.md`、`run-results.md`、`docs/`、`requests/`、`responses/` 均存在；请求与响应各 12 份；所有 Markdown 本地链接有效；未发现 `__pycache__` 或 `.pyc`。
- **缺口**：
  - `REPORT.md` 有接口矩阵，但未按当前模板提供 `## 简说` 和逐 case 锚点的 `## 详细解释`；12 个交付/回归 case 没有在主报告中逐项写明输入、输出、命令、预期/实测与结论。
  - 最新 `docs/acceptance-round18-file-to-307/summary.md` 已记录真实 `/api/ministry/file -> 307` 通过（`1 passed`），但 `REPORT.md` 和 `run-results.md` 的主口径仍止于 Round 17，未链接或汇总该最新证据。
  - 报告中存在不同轮次的聚合通过数（如 `51 passed`、`52 passed`）；应按证据类别分别陈述，避免被误读为同一套件的可直接相加结果。
- **打包说明**：当前无外发 zip；按本 feature 的交付约定，zip 不是常规交付件，不作为本项阻塞条件。
- **修复结果**：主报告已中文化并补齐 `简说`、12 个逐 case 详细解释、Round 18 文件到 307 链路、分类通过数说明；运维说明、运行结果、环境说明、调用方契约评审和检查清单均已中文化。原始 JSON、SQL、命令与验收输出保持技术原样以确保可复现。

## R7 数据库变更与运维 SQL 对应关系

- **涉及文件**：`features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql`
- **对比基线**：`388368997bd94e43358d6e830d23c95fb2022802`
- **当前状态**：已复查
- **运维入口**：仅执行 feature 专用 handoff SQL；`vul.sql` 是全量建库参考，不是本 feature 的运维交付入口。
- **已固化的实际 DDL**：
  - `ministry_message_audit`：补齐审计/回放列、默认值、索引和 `uk_mma_order(order_id)`。
  - `file_transfer_record`：补齐文件通道追踪列，确保 `received_chunks` 为 JSONB，将 `object_id` 扩至 `VARCHAR(1024)`，并确保 `uk_file_chunk(order_id,file_id,file_chunk_id)`。
  - `key_value_store`：确保 `key/value` 非空和 `uk_key_value_store_key(key)`，支撑设备信息/策略/监控单例语义。
- **无额外迁移的项目**：`TestDataInteraction` 的 `tst_proc_rslt` 本轮从“仅成功”扩展为可记录 `-1` 失败，但列在基线全量 schema 已存在，属于存储值语义变化；`FileInfo` 的协议兼容字段仅为入站 Pydantic 模型，不对应数据库列。
- **安全与验证**：唯一约束创建前均检查重复数据并在有冲突时失败，不自动删除数据；本地 PostgreSQL 已连续执行该 handoff SQL 两次成功，运维前置检查、验证查询和回滚边界已记录在 `ops.md`。
