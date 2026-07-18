# 部侧与前后端接口全量审计设计

## 目标

在当前 feature 已合入生产代码基线之上，对协议原文定义的接口 1-33 做一次不预设结论的全量审计。审计同时覆盖部侧协议实现、后端业务落库、前端读取/编辑/保存/上报资源、Mock、Acceptance 和本地真实 HTTP + PostgreSQL 系统验证。

本批次不是新增业务需求。只有 review 或测试用例证明当前行为违反协议、破坏业务闭环、产生回归或造成验收假绿时，才修改生产代码、Mock 或 Acceptance。

## 隔离边界

- 控制资料、`vul`、`cheng-mock-suite`、`cheng-acceptance-tests` 使用同名分支：`codex/20260718/zheng-ministry-full-interface-review`。
- 所有新增资料位于本目录，不修改旧批次的 `verify/REVIEW_LOOP.md`、`verify/EVIDENCE.md` 或旧验收报告正文。
- 旧资料可以作为历史证据读取，但新结论必须写入本目录并由新的 run ID 支撑。
- 不修改前端工程；前端审计对象是后端提供的读取、编辑、保存、上报及辅助业务 API 契约。

## 审计方法

### 纵向矩阵

按接口 1-33 建立唯一矩阵。每个接口至少记录：

1. 协议名称、方向、路由字段和原文位置。
2. 部侧 HTTP 入口或出站配置。
3. 后端 handler、service、schema、model 和数据库对象。
4. 前端业务资源 URL；没有页面业务的接口明确标为“不需要前端资源”。
5. Mock 正例、负例和协议 Oracle。
6. Acceptance 合同测试和本地系统场景。
7. 当前结论、证据和未解决问题。

### 横向共享链路

接口逐项检查之外，交叉审计以下共享链路：

- 认证与 token：接口 1/2。
- 统一加密入口、路由别名、`orderID`、ACK 签名、审计和幂等。
- 工单及任务的请求、页面处置、回传、租约、对账和重试。
- 文件元数据、分片、临时文件、归档、OSS、哈希、并发和清理。
- 测试数据导入导出、DSL、数据库快照和后台 worker。
- 注册、策略、设备、事件、状态、日志和统计上报。
- 协议常量、枚举、北京时间无时区落库规则和日志重放边界。
- Mock/Acceptance Oracle 与生产 schema 的严格度一致性。

## Review Loop

固定使用三名只读 reviewer，不在轮次之间替换：

- Reviewer A：协议原文、接口方向、字段约束、前后端业务闭环和验收标准。
- Reviewer B：持久化、事务、并发、幂等、租约、重试、文件与跨接口回归。
- Reviewer C：安全、运维、日志、资源限制、Mock/Acceptance 假绿和证据完整性。

主 agent 负责环境、复现、裁定和修改。每项发现必须归类为当前批次修复、范围外、严重升级、误报或重复。P0/P1/P2 修复采用测试先行；环境和夹具失败与生产缺陷分开记录。

停止条件：完整记录一轮且不存在新增或未解决 P0/P1/P2。P3 记录裁定，但不单独驱动无限循环。

## 测试策略

1. 长测试前先验证固定 Python、loopback PostgreSQL、`codex_*` 专用库、端口和环境变量。
2. 先跑一个 PG 聚焦用例，再跑分组合同测试，最后跑三仓全量和本地真实系统矩阵。
3. 生产、Mock、Acceptance 使用同一协议矩阵校对，但保持工程独立，不复制生产实现作为 Oracle。
4. 每次修复记录红灯、最小绿灯和扩大回归结果。
5. 不因 Windows 长路径、Docker 停止、密钥 profile 或 `.env.dev` 污染修改生产兼容逻辑。

## 交付件

- `plan.md`：可执行审计计划和进度。
- `INTERFACE_MATRIX.md`：接口1-33唯一覆盖矩阵。
- `REVIEW_CONTEXT.md`：固定 reviewer 共享事实和环境记忆。
- `REVIEW_LOOP.md`：每轮发现、裁定、修改和验证。
- `EVIDENCE.md`：最终命令、结果、run ID 和证据索引。
- `report/REPORT.md`：简说与详细解释。
- `report/OPS_INTERFACE_GUIDE.md`：部侧和运维接口清单。
- `report/FRONTEND_BUSINESS_API.md`：仅前后端读取、编辑、保存、上报及辅助 API。
- `report/run-results.md`、`report/requests/`、`report/responses/`、`report/docs/`：可复跑材料。

## 完成标准

- 接口1-33每项都有协议、代码、前端适用性、Mock、Acceptance 和系统验证状态。
- 共享链路均有横向审计结论。
- 所有接受的 P0/P1/P2 已修复并有测试证据。
- 三仓全量测试和适用的真实系统矩阵通过；外部前置条件造成的跳过单独解释。
- 新报告不引用旧批次结果冒充本次 fresh 结果，不承诺生产部侧联合调试通过。
