# VUL Full Repository Review Loop

## 当前状态

- 阶段：Round 3，三名固定 reviewer 对 Round 2 修复做全树复审。
- Stop condition：未满足。
- Reviewer：A/B/C 均复用 Round 1 的固定 agent 与共享记忆。

## Round 0 - 范围与基线

### Inputs

- Branch：`codex/20260719/vul-full-review`。
- Scope：VUL Backend + Frontend + SQL + runtime；Mock/Acceptance 为配套证据工程。
- Review mode：审查整个当前树，不限历史接口和 diff。

### Baseline Facts

- Backend application files：243。
- Backend tests：77。
- Frontend source files：158；仓库当前没有前端自动化测试脚本。
- Backend 最大风险集中区包括 `data_transfer_service.py`、`test_data_interaction_service.py`、`statistics_report_resource_service.py`、`work_order_crud.py`、`miit_report_device_management_api.py` 和 `vulnerability_api.py`。

### Next Step

- 执行 PG 预检、Backend 全量、Frontend build 和静态基线。
- 启动三名固定 reviewer 进入 Round 1。

### PG Preflight

- 首次运行：目标 `codex_vul_full_review` 未创建，4 个夹具在建立连接时发生 `WinError 64`；判定为环境前置条件。
- 创建本机独立测试库后复跑：`4 passed`，确认真实 PostgreSQL 并发夹具可用。

## Round 1 - Security batch 1

### Inputs

- Scope: JWT startup safety, tracked environment file, SSO logging/signature/timestamp, public route matching.
- Excluded: scanner scheduler, VPT, frontend business pages, ministry business payload logging.

### Main-Agent Adjudication

| Finding | Severity | Decision | Result |
| --- | --- | --- | --- |
| Tracked real `.env.dev` credentials and keys | P0 | ACCEPT_CURRENT_FEATURE | Removed from current tree; safe template and ignore rules added |
| Empty/weak JWT key accepted in dev/test | P1 | ACCEPT_CURRENT_FEATURE | All environments require at least 32 bytes |
| SSO JWT/user payload logged | P1 | ACCEPT_CURRENT_FEATURE | Logs reduced to status and user_id |
| `/api/sso/users` public through prefix matching | P2 | ACCEPT_CURRENT_FEATURE | Public route matching is exact |
| SSO signature/timestamp ignored | P2 | ACCEPT_CURRENT_FEATURE | HMAC and freshness validation enforced before portal call |
| Historical credential rotation | P0 | EXTERNAL_ACTION | Owner must rotate credentials/keys and decide history cleanup |

### TDD Evidence

- RED: focused security suite produced 5 expected failures for weak JWT, public users route, invalid signature and stale timestamp.
- RED: dedicated user-info log test captured a cached JWT and full user payload in the old log.
- GREEN: `tests/test_security_startup_sso.py -q` -> `11 passed`.
- Regression: `test_ministry_config.py test_ministry_auth_contract.py test_ministry_dispatcher_routing.py -q` -> `71 passed`.
- Static: touched-file Ruff passed; `git diff --check` passed.

### Next Step

- Continue Round 1 with the remaining independently bounded reviewer findings; this batch does not satisfy the full-repository stop condition by itself.

## Round 1 - 全树首轮审查与基线裁定

### 基线结果

- Backend 共收集 `1893` 项；首次全套出现 5 个可见失败。
- 隔离复跑确认：监控上报时间与 OSS 生成器生命周期均单独通过，属于共享数据库/会话干扰。
- 两项加密测试错误依赖环境中的集团私钥；改为固定非生产测试密钥后通过。
- 一项 PostgreSQL 锁测试依赖英文错误文本；改为标准 SQLSTATE `55P03` 后通过。
- Frontend `npm run build` 通过，仅有既存大 chunk 告警。
- Ruff 全树存在大量历史格式债务，本轮只对变更文件执行增量约束，不把历史 lint 数量计为新增缺陷。

### 已确认并修复

| ID | 等级 | 问题 | 修复与证据 |
| --- | --- | --- | --- |
| R1-01 | P1 | APScheduler 立即任务传 `next_run_time=None`，实际进入暂停态 | 显式传当前墙上时间；本地/部侧两条注册路径纳入 `test_scheduler_scan_contract.py` |
| R1-02 | P1 | WebRay/DAS 完成、暂停状态违背统一状态合同 | 统一映射 `0停止/1运行/2暂停/3错误/4完成/5异常`；适配器参数化测试通过 |
| R1-03 | P1 | 任务页面把非 105 任务错误发送到接口 11 | 全部改走后端通用 `POST /tasks/{id}/report`；合同测试 56 项通过 |
| R1-04 | P2 | 检测任务附件下载把 Axios response 当作 Blob 内容 | 改用 `res.data` 原始 Blob；静态合同测试通过 |

### 已确认，修复进行中

- VPT 跨模型规则归属破坏、ID 筛选和过滤总数、空 body、`/detection-tools/options` 路由遮蔽。
- 检测任务取消状态覆盖、创建原子性、同步扫描器阻塞事件循环及网络超时。
- 跟踪环境凭据、空 JWT 默认密钥、SSO Token 日志、匿名用户枚举和签名/时间戳校验。
- 工单和部分系统漏洞页面仍使用演示数据或本地成功提示，需按已有后端资源合同形成真实闭环。

### 误报与降级

- `Log.vue` 的未定义 API 不会在页面挂载时立即触发，因为对应 `onMounted` 调用已被注释；但用户点击查询仍会触发 `ReferenceError`，保留为待修 P2。

## Round 1 - Security batch 2

### 已修复

| ID | 等级 | 问题 | 修复与证据 |
| --- | --- | --- | --- |
| R1-C-06 | P1 | 检测工具所有读取及写后响应泄露扫描器 password/token | 集中只写字段序列化器；API 文档同步删除响应凭据；专用测试覆盖序列化与列表，并用源码不变量阻止旁路 |
| R1-C-07 | P1 | 扫描器 HTTPS 默认 `verify=False`，WebRay 绕过共享客户端且缺少可靠超时 | 默认校验证书、支持私有 CA、连接/读取有界超时；RASA 移除显式关闭校验，WebRay/XRay 接入统一配置；RASA 异常不再输出可能含 query 凭据的 URL |
| R1-C-08 | P2 | 禁用 Swagger 后自定义 `/api/openapi.json` 仍公开；健康检查需要 JWT 且泄露平台元数据 | 删除重复 OpenAPI 路由；`/health` 精确匿名并仅返回 `status=ok` |
| R1-C-09 | P1 | 通用文件上传可无限数量、单文件和总容量读取，文件服务一次性 `read()` | 两条上传路径统一配置数量/容量限制；本地文件改为分块写入并在失败时清理，OSS 保持 spool 流式预检 |

### 已审查但不猜测实现

| 事项 | 裁定 | 可实施前置条件 |
| --- | --- | --- |
| 扫描器凭据静态加密 | MIGRATION_REQUIRED | 由部署/KMS 管理的版本化凭据主密钥；ciphertext/nonce/key_version 数据合同；存量回填、轮换、回滚和执行边界解密方案 |
| 管理接口全局 RBAC | CONTRACT_REQUIRED | SSO/权限中心批准检测工具、扫描任务、文件管理的 read/write/execute 权限码及角色矩阵；再逐路由加依赖和 401/403 回归 |
| 文件逐对象授权 | OWNERSHIP_MIGRATION_REQUIRED | 为通用文件表建立 uploader_id、business_type/business_id 或 ACL；定义管理员、上传人、业务对象成员的读写规则及存量归属回填 |
| RASA 凭据移出 URL | VENDOR_CONTRACT_REQUIRED | 提供目标 RASA 版本支持认证头或请求体的厂商文档/联调证据；确认后迁移并增加对端合同测试。当前仅以 HTTPS 校验和禁止 URL 日志作为补偿控制 |

### TDD 与回归证据

- RED：新测试首次因缺少 `UploadLimitError` 在收集阶段失败；随后逐项落实实现。
- GREEN：`tests/test_security_batch2.py`、检测工具路由、扫描器/调度合同、前后端部侧业务合同最终复跑 `97 passed`。
- OSS 既有上传、下载和详情回归：`22 passed`。
- 触及模块 `compileall`：通过。
- 触及 Python 文件 Ruff `I/F` 增量检查与 `git diff --check`：通过。
- 本批未修改 VPT、scheduler 或 frontend 业务页面；共享树中这些路径的并发改动不属于本批。

## Round 1 - 其余确认问题与修复

| ID | 等级 | 问题 | 修复与证据 |
| --- | --- | --- | --- |
| R1-A-05 | P1 | 工单、VPT、任务和系统漏洞页面存在演示数据或前端假成功，页面展示与后端事实可分离 | 工单/VPT/任务接入真实资源接口；无后端合同的导入、删除、下发和报表入口明确禁用；前端合同 `67 passed`，生产构建通过 |
| R1-B-06 | P1 | VPT 规则可跨模型关联，且并发下可同时存在多个启用模型 | 校验规则归属；增加 PG 部分唯一索引、事务 advisory lock 和真实 PG 并发测试；VPT 相关 `55 passed`，并发聚焦 `2 passed` |
| R1-B-07 | P1 | 扫描任务取消、创建和同步 SDK 调用存在状态覆盖、部分提交及事件循环阻塞 | 取消协程后再落状态；创建只 flush 不提前 commit；阻塞调用转线程并增加 HTTP 超时；调度/扫描合同回归通过 |
| R1-B-08 | P1 | 接口 14 扫描完成回调无持久化重试，进程退出可丢上报 | 复用 outbound attempt 建立冻结 payload、租约、重试、回执和启动恢复；回调/调度 `28 passed` |
| R1-D-09 | P1 | 产品漏洞 Excel 模板与校验要求中文枚举标签，正式导入却按数字解析，合法模板无法完整导入 | 校验和导入共用标签解析器；测试按真实模板构造并断言实际成功数；模板/校验/导入 `26 passed` |
| R1-T-10 | P2 | 产品漏洞导入集成测试没有 Redis 票据替身，仅检查 HTTP 成功会掩盖导入 0 条 | 每用例内存缓存替身；补 `success_count/fail_count` 断言 |
| R1-T-11 | P2 | 设备监控测试清理业务快照但保留持久化幂等 attempt，完整套件顺序运行时错误复用旧回执 | 测试夹具同时清理 attempt item/attempt；监控文件 `12 passed` |

### Round 1 完整后端结果

- 修复产品导入后全套：`1956 passed, 14 skipped, 1 failed`；唯一失败为 R1-T-11 的测试隔离问题。
- R1-T-11 修复后聚焦：`12 passed`。
- 需在 Round 2 裁定后再次运行完整 1971 项，作为最终结果。

## Round 2 - 固定 Reviewer 复审

### 当前输入

- Reviewer A：复查工单关联编辑、禁用伪功能边界、任务子组件和产品导入合同。
- Reviewer B：复查接口 14 outbox、VPT 并发约束、文件事务、缓存/数据库隔离。
- Reviewer C：复查残留凭据、JWT/SSO/CORS、上传、TLS、日志和迁移可部署性。

### 发现与裁定

| ID | 等级 | 问题 | 裁定与修复 |
| --- | --- | --- | --- |
| R2-A-01 | P1 | 工单关联产品漏洞在页面变成只读，无法提交 `product_vul_ids` | ACCEPT；复用现有选择器支持关联/移除，保存和上报前 PUT 当前 ID 列表 |
| R2-A-02 | P1 | `SysVulnList` 把已有 `vul_info_lst` GET/PUT 合同误标为不支持 | ACCEPT；恢复读取、JSON 校验和 `PUT /tasks/{id}` 保存 |
| R2-A-03 | P1 | 实际产品漏洞 Excel 模板表头乱码且缺少漏洞编号 | ACCEPT；重建仓库模板，下载测试断言全部必填表头，校验拒绝缺失必填列 |
| R2-A-04 | P2 | 任务状态使用 `sys_vuln_status` 翻译 | ACCEPT；改用 `task_status` |
| R2-A-05 | P2 | 两个未排查率分别按当前页误算或固定为 0 | ACCEPT；无后端统计合同，删除指标 |
| R2-A-06 | P2 | 页面允许 `.xls`，后端 openpyxl 不支持 | ACCEPT；前端仅允许并声明 `.xlsx` |
| R2-A-07 | P3 | 产品漏洞响应缺 `vul_type`，页面固定空列 | ACCEPT；`ProductVulSchema` 返回模型已有字段 |
| R2-B-01 | P0 | 直接运行产品漏洞/VPT 测试可绕过 runner，对任意配置库执行 DROP | ACCEPT；所有写库 app 测试夹具在连接/DDL 前强制 loopback + `codex_*`，独立守卫测试 6 项通过 |
| R2-B-02 | P1 | OSS 元数据失败仍可签发产品漏洞导入凭证并留下孤儿文件 | ACCEPT；bytes 上传复用原子 stream 发布，`oss_id=None` 时不写 Redis、不返回 import_id |
| R2-B-03 | P2 | 接口14第 5 次 claim 后崩溃，租约过期却永远卡在 reporting | ACCEPT；过期且耗尽次数的记录转 terminal failed，不再发送 |
| R2-B-04 | P2 | 通用文件写盘后最终 DB commit 失败会留下孤儿文件 | ACCEPT；提交移到仍持有 created_paths 的服务作用域，失败统一补偿 |
| R2-C-01 | P1 | 通用 multipart 在 endpoint 解析后才限流，超大无长度请求可耗尽临时盘 | ACCEPT；两条上传路径在解析前按总量加有界 multipart 开销限制，流式累计超限返回 413 |
| R2-C-02 | P2 | 扫描诊断脚本打印含 RASA query 凭据的异常和 traceback | ACCEPT；统一异常文本脱敏，历史与终端均不保留凭据，不再输出原始 traceback |

### Round 2 修复验证

- 前端/模板首批聚焦暴露两个测试债务：Windows 管道生成模板时中文被代码页替换，以及旧静态测试仍把 SysVulnList 归类为无合同；均按根因修正。
- Round 2 后端聚焦：`236 passed, 1 skipped`。
- 当前进入 Round 3；只有 Round 3 三名 reviewer 均无 P0/P1/P2 才可能满足 stop condition。

## Round 3 - 修复后全树复审

- Reviewer A：复查工单关联、接口14编辑、状态/指标、xlsx 模板闭环。
- Reviewer B：复查测试库守卫、OSS/文件事务补偿、接口14末次租约终态。
- Reviewer C：复查 multipart 前置限制、路径覆盖和诊断异常脱敏。
- 状态：进行中。

## Round 3-5 - 累计复审与收敛

### Reviewer Findings

- Reviewer A：发现接口 8/14 非法页面数据状态码错误、未知字段未拒绝，以及接口 33 分片元数据和完成集合校验不足。
- Reviewer B：发现接口 14 失败结果回执会覆盖失败状态（P1），以及 COMMIT 回执丢失时破坏性文件补偿（P2）。
- Reviewer C：发现结构化异常中带混合引号、反斜杠和换行的敏感值可能部分泄露（P2）；其余动态 multipart、编码文本和 RASA HTTP 200 协议错误已确认修复。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口 8/14 校验错误返回 404 | A | P2 | ACCEPT_CURRENT_FEATURE | 前端无法区分资源不存在和报文非法 |
| 接口 8/14 接受未知字段 | A | P3 | ACCEPT_CURRENT_FEATURE | 协议数据需严格翻译和持久化 |
| 接口 33 分片元数据不一致及错误完成 | A | P2 | ACCEPT_CURRENT_FEATURE | 可能合并不同文件或提前触发后处理 |
| 结构化异常凭据部分泄露 | C | P2 | ACCEPT_CURRENT_FEATURE | 日志可能暴露扫描器凭据 |
| 失败结果回执把任务改成完成 | B | P1 | ACCEPT_CURRENT_FEATURE | 上报成功不等于扫描成功 |
| COMMIT 回执丢失后删除文件 | B | P2 | ACCEPT_CURRENT_FEATURE | 数据库可能已提交，删除会制造失效引用 |

### Code Changes

- 接口 8/14 使用严格协议模型归一化后保存，非法数据统一返回 422。
- 接口 33 增加 `orderID + fileID` 锁与隔离、跨分片元数据一致性及严格 `1..N` 完成判定。
- 扫描器异常递归按敏感键清理结构后再做文本脱敏。
- 回调成功仅更新上报时间，保留任务已有成功或失败业务终态。
- 提交结果不确定时保留文件/OSS；确定性失败继续补偿。

### Verification

- 聚焦用例：`169 passed, 2 warnings`。
- 变更文件 Ruff `E9/F/I`：通过。
- `compileall`：通过。

### Next Step

- 继续 Round 6：同一组三名 reviewer 对更新后的完整树重新审查。

## Round 6 - 全树复审与修复

### Reviewer Findings

- Reviewer A：发现密码字典上报误用产品漏洞接口、任务抽屉确认仅提示成功，以及统计、平台日志、测试数据页面仍使用演示数据或未接真实后端。
- Reviewer B：发现周期部侧任务只执行一次、接口 33 在数据库提交前发布文件、OSS 删除在提交结果不确定时错误恢复正式文件。
- Reviewer C：发现接口 33 缺少跨分片总容量限制、重复分片可覆盖、密码字典同步失败仍返回成功、漏洞接口回传原始异常，以及 `reqMsgCnt` 非法值被静默降级。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Result |
| --- | --- | --- | --- | --- |
| 周期部侧任务只执行一次，回调幂等键跨轮次冻结 | B | P1 | ACCEPT_CURRENT_FEATURE | 增加执行次数，按最终轮次结束任务，回调键包含轮次 |
| 接口 33 缺少跨分片总容量限制 | C | P1 | ACCEPT_CURRENT_FEATURE | 持久化前累计同一文件分片大小并执行总容量限制 |
| 接口 33 重复分片可覆盖 | C | P1 | ACCEPT_CURRENT_FEATURE | 同内容重放幂等成功，不同内容返回 409；记录 SHA-256 |
| 密码字典同步失败仍返回完成 | C | P1 | ACCEPT_CURRENT_FEATURE | 同步失败返回协议失败状态，不再假成功 |
| 前端密码字典上报调用错误资源 | A | P1 | ACCEPT_CURRENT_FEATURE | 接入密码字典专用上报创建接口 |
| 前端任务抽屉确认未调用上报 | A | P1 | ACCEPT_CURRENT_FEATURE | 确认后调用真实任务上报，失败时恢复抽屉 |
| 统计、平台日志、测试数据页面为演示或空实现 | A | P1 | ACCEPT_CURRENT_FEATURE | 接入已有 25/26/27、31、307 资源接口并移除假动作 |
| 接口 33 文件在 DB 提交前可见 | B/C | P2 | ACCEPT_CURRENT_FEATURE | 文件使用唯一发布路径，显式提交成功后再进入后处理；确定失败清理，不确定结果保留核对 |
| OSS 删除提交结果不确定时恢复文件 | B | P2 | ACCEPT_CURRENT_FEATURE | 不确定时保留隔离文件，避免数据库已提交后恢复失效对象 |
| 漏洞接口返回原始异常 | C | P2 | ACCEPT_CURRENT_FEATURE | 客户端仅返回错误编号，完整异常只写服务端日志 |
| 非法 `reqMsgCnt` 静默默认 | B/C | P2/P3 | ACCEPT_CURRENT_FEATURE | 非法值返回 422 |

### Code Changes

- 周期任务增加持久化执行次数，调度状态在最终轮次前保持待执行，outbox 幂等身份按轮次隔离；升级 SQL 同步取消 `order_id` 唯一约束并建立普通索引。
- 接口 33 增加跨分片容量、内容摘要、重复分片冲突、严格消息计数、提交确定性与同步失败语义。
- OSS 删除与通用文件发布统一按数据库提交结果确定性执行补偿。
- 前端统计、平台日志、测试数据和任务上报页面改用真实后端资源。
- 漏洞接口异常响应改为可追踪但不泄露内部信息的错误编号。

### Verification

- 高风险聚焦回归：`343 collected`，`332 passed, 11 skipped`；跳过项均为既有外部条件用例。
- Frontend：`npm run build` 通过；仅有既有大 chunk 告警。
- 当前所有修改和新增 Python 文件：Ruff `E9/F/I` 通过。
- 环境事件：曾误对全仓运行 Ruff `--fix`，经误操作前白名单比对恢复 67 个越界文件；保留的 53 个已跟踪 Python 改动均属于误操作前已有或本轮真实变更。

### Next Step

- 复用 Reviewer A/B/C 开展 Round 7 完整复审；Round 6 有新增 P1/P2，尚不满足 stop condition。

## Round 7 - 状态机、后处理与前端语义复审

### Reviewer Findings

- Reviewer A：1 个 P1、2 个 P2，涉及 HTTP 202 假成功、统计状态按钮/对账缺失、平台日志类型与协议枚举不匹配。
- Reviewer B：3 个 P1，涉及 DetectionTask 回调跨轮复用、周期任务重启丢失、接口 33 后处理失败重放假成功。
- Reviewer C：1 个 P1、1 个 P2；接口 33 与 B 重复，另发现系统漏洞和产品漏洞导入仍返回内部异常原文。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Result |
| --- | --- | --- | --- | --- |
| DetectionTask 周期回调跨轮复用 outbox | B | P1 | ACCEPT_CURRENT_FEATURE | 回调幂等身份加入执行记录 ID |
| 周期任务后续调度仅存在进程内存 | B | P1 | ACCEPT_CURRENT_FEATURE | 两类任务持久化 `next_run_at`，非最终/失败周期任务可在启动恢复 |
| 接口 33 后处理失败后重放假成功 | B/C | P1 | ACCEPT_CURRENT_FEATURE / DUPLICATE | 持久化后处理状态；失败重放重新同步，缺少任务返回失败；字典与文件状态原子提交 |
| HTTP 202 被前端提示为上报成功 | A | P1 | ACCEPT_CURRENT_FEATURE | 工单和统计页面识别 `uncertain`，仅提示等待人工对账 |
| 统计状态按钮与对账入口不匹配 | A | P2 | ACCEPT_CURRENT_FEATURE | 仅允许 draft/failed/rejected 编辑和普通上报；uncertain 提供真实对账对话框 |
| 平台日志类型仍使用 1..5 | A | P2 | ACCEPT_CURRENT_FEATURE | 前端协议常量集中定义接口31的 1000..1090，并改为下拉选择 |
| 漏洞接口仍返回内部异常原文 | C | P2 | ACCEPT_CURRENT_FEATURE | 宽泛异常统一返回错误编号，日志只保留清理后的错误上下文 |

### Code Changes

- `DetectionTask` 与 `Task` 新增 `next_run_at`；安装 SQL 和 `vul_full_review_upgrade.sql` 同步增量列。
- 调度成功非最终轮保持待执行，失败周期任务保留下一运行时间；启动恢复按持久化剩余轮次筛选。
- DetectionTask 接口14回调以执行记录 ID 区分每轮；Task 表链继续使用执行轮次。
- 接口33复用既有 `unpack_status/unpack_message/received_chunks` 管理后处理；相同摘要仅在后处理完成后直接 ACK。
- 口令字典同步不再自行提交，由接口33统一提交文件、字典和任务关联。
- 前端工单、统计、平台日志完成 202、对账、状态按钮和协议枚举修复。
- 系统漏洞与产品漏洞导入/批量更新的内部异常改为错误编号和安全上下文。

### TDD / Verification

- RED：新增 9 个用例首次命中 5 个调度/接口33失败；测试插入位置错误单独归类为测试夹具问题并修正。
- GREEN：新增复现 `9 passed`。
- 相关模块扩大回归：`247 passed`；随后高风险再回归 `138 passed`。
- Frontend：`npm run build` 通过，仅有既有大 chunk 告警。
- 定向 Ruff `E9/F/I` 与 `git diff --check` 通过。
- Round 7 修改前的全后端基线：`2037 passed, 14 skipped`；修改后的最终全套留待 review loop 收敛后执行。

### Next Step

- 复用同一 Reviewer A/B/C 开展 Round 8；Round 7 有 P1/P2，尚不满足 stop condition。

## Round 8 - 全仓恢复闭环、资源边界与调度复审

### Reviewer Findings 与裁定

| ID | 等级 | 问题 | 裁定/当前状态 |
| --- | --- | --- | --- |
| R8-A-01 | P2 | 接口27文件阶段对账页不能提交 `chunkResponses` | ACCEPT；已增加动态分片回执编辑及完整性检查 |
| R8-A-02 | P2 | 工单和接口11/12任务进入 uncertain 后没有页面对账闭环 | ACCEPT；已增加共享权威证据对账对话框、API 调用，并锁定普通编辑/上报 |
| R8-A-03 | P2 | 接口32页面未识别 202，也不能区分文件/元数据 uncertain 对账 | ACCEPT；已展示状态、区分阶段并接入既有 reconcile API |
| R8-A-04 | P3 | 切换统计接口沿用旧页码 | ACCEPT；切换时重置为第一页 |
| R8-B-01 | P1 | DetectionTask 调度值使用小写，数据库/前端使用大写 | ACCEPT；TDD 修复中 |
| R8-B-02 | P1 | 手工重新执行预建记录，scheduler 又建一条执行记录 | ACCEPT；TDD 修复中 |
| R8-B-03 | P1 | 合法大口令字典同步读取多份完整内容并阻塞事件循环 | ACCEPT；TDD 修复中 |
| R8-C-01 | P1 | `backend/.gitignore` 反向取消根目录对 `.env.dev` 的忽略 | ACCEPT；TDD 修复中 |
| R8-C-02 | P1 | 产品漏洞 multipart 路由只限制总请求，单文件仍可整体读取接近 1GB | ACCEPT；TDD 修复中 |
| R8-C-03 | P2 | 全局异常处理在非进程级 prod 配置下返回原始异常 | ACCEPT；TDD 修复中 |
| R8-C-04 | P3 | 接口33后处理捕获 `BaseException` | ACCEPT；改为只处理普通异常，修复中 |

### 已完成验证

- 四项前端复现测试先得到 `4 failed, 1 passed`，实现后 `5 passed`。
- 前端生产构建通过，`1918 modules transformed`；仅保留既有大 chunk 告警。
- Round 8 仍有 P1/P2 在修复，当前不满足 stop condition。

### Code Changes

- 工单、任务和接口32复用共享人工对账组件，按持久化发送身份提交权威证据；接口27文件阶段增加完整分片回执。
- DetectionTask 调度枚举统一大写并兼容历史小写；trigger、次数、自定义启动和恢复使用同一归一化规则。
- 手工 re-run 只使用一条执行记录；任务行锁串行分配序号，先提交新记录、再停止旧协程并注册新 ID。
- 执行记录 `(task_id, execution_no)` 在模型、全新安装 SQL 和升级 SQL 中保持唯一；升级前确定性重编号历史重复项并保留记录 ID。
- 产品漏洞 multipart 统一分块预检、文件数量/单文件/累计容量限制和流式 OSS 上传；Excel 在 openpyxl/OSS 前执行容量限制。
- 口令字典采用 10MB、100万行和单行4096字节专用边界，分片合并与逐行解析转受控工作线程。
- `.env.dev` 与 `.env.dev.local` 持续忽略，`.env.example` 可跟踪；全局异常统一返回错误编号并记录安全上下文。
- 接口33后处理仅捕获普通 `Exception`，不吞掉进程控制异常。

### Final Focused Verification

- 整合后 PG runner 聚焦套件：`306 passed, 2 warnings`；包括资源边界、安全、前端合同、接口33、调度、回调和真实 PG 并发重跑。
- 测试整合时发现并修正两项测试问题：OpenAPI 路由断言错误假定每个挂载对象都有 `path`；SM4 主/组密钥替身在测试环境值相同时无法区分尝试路径。
- 三个接口33 PG 用例首次普通 pytest 缺少 `CHENG_TEST_LOCAL_PG_DSN`，改用标准本地 PG runner 后 `3 passed`，归类为运行方式而非产品失败。
- Round 8 的 P0/P1/P2 已完成修复，但必须经 Round 9 同组全树复审后才能判断 stop condition。

## Round 9 - 全树复审与最终全量基线

### Reviewer Findings

| ID | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- |
| R9-A-01 | P1 | 统计接口 25/26/27 人工对账只绑定 `orderID`，旧回执可裁决同 `orderID` 的后续发送尝试 | ACCEPT_CURRENT_FEATURE |
| R9-A-02 | P1 | 安全评估任务正式页面展示固定演示数据，删除未调用后端却提示成功 | ACCEPT_CURRENT_FEATURE |
| R9-A-03 | P1 | 风险组件列表和详情为完整演示链路，正式菜单可访问 | ACCEPT_CURRENT_FEATURE |
| R9-A-04 | P2 | 检测工具详情任务历史忽略已有 `tool_id` 查询接口并展示固定数据 | ACCEPT_CURRENT_FEATURE |
| R9-A-05 | P3 | 任务及接口 32 的不可删除状态仍显示删除按钮，失败反馈不完整 | ACCEPT_CURRENT_FEATURE |
| R9-B-01 | P1 | 口令字典重复同步先删除仍被引用的旧文件，触发 PostgreSQL 外键冲突 | ACCEPT_CURRENT_FEATURE |
| R9-B-02 | P1 | 合法上限口令字典在调度执行链中同步 `split` 并按工具重复展开，阻塞事件循环且放大内存 | ACCEPT_CURRENT_FEATURE |
| R9-B-03 | P2 | 修改运行中任务调度配置后，已注册 job 未被替换 | ACCEPT_CURRENT_FEATURE |
| R9-B-04 | P2 | rerun 提交取消状态后、取消旧协程前存在旧执行恢复完成并回调的竞争窗口 | ACCEPT_CURRENT_FEATURE |
| R9-B-05 | P3 | 重复工具/字典关联 ID 由唯一约束转化为 500 | ACCEPT_CURRENT_FEATURE |
| R9-C-01 | P1 | 检测任务 IP 文件上传整体读取，单请求可占用接近 1GB 内存 | ACCEPT_CURRENT_FEATURE |
| R9-C-02 | P2 | 通用安全异常上下文未覆盖 `password`、`secret` 等常见凭据 | ACCEPT_CURRENT_FEATURE |
| R9-C-03 | P2 | OSS 上传局部异常把内部 `str(e)` 返回给客户端 | ACCEPT_CURRENT_FEATURE |
| R9-C-04 | P3 | 产品漏洞创建/更新补偿捕获 `BaseException` 后仅重抛 `CancelledError` | ACCEPT_CURRENT_FEATURE |

### Verification Before Fixes

- Round 8 后静态检查：76 个变更/新增 Python 文件 Ruff `E9/F/I` 通过，`git diff --check` 通过。
- 前端生产构建：`1918 modules transformed`，通过；仅保留既有大 chunk 告警。
- 首次最终全量后端：`2084 passed, 14 skipped, 1 failed`。唯一失败是流式重构后旧测试仍 mock `upload_file`，没有命中实际调用的 `upload_file_from_stream`。
- 修正测试替身后聚焦用例：`1 passed`；未修改生产代码。
- 再次最终全量后端：`2085 passed, 14 skipped, 3 warnings`；警告均为既有 SQLModel/Pydantic 弃用提示。

### Next Step

- Round 9 存在新增 P1/P2，不满足 stop condition。按 A（业务/前端）、B（事务/调度）、C（安全/资源）分线执行 TDD 修复，完成聚焦与全量验证后进入 Round 10。

### Code Changes

- 统计 25/26/27 对账请求和持久化状态增加发送尝试、租约、请求摘要、观察时间、来源和响应引用；服务端严格拒绝旧 attempt/digest 证据，前端提交完整 evidence。
- 安全评估任务接入真实列表和删除；检测工具详情复用按 `tool_id` 查询任务；无后端合同的风险组件页面移除演示数据并显示明确空态；任务和接口 32 页面按后端状态禁用删除并展示失败原因。
- 口令字典重放先切换 `file_id/file_url` 并 flush，再删除旧文件；字典解析、去重和扫描器阻塞调用移入线程，工具执行增加可配置有界并发。
- 检测任务调度字段改变时替换已有 job；关联工具/字典 ID 按请求顺序去重；IP 文件上传按数量、单文件、累计容量分块预检和失败清理。
- rerun 完成路径增加任务行锁和执行状态 fencing；执行 ID 使用普通值快照，避免提交或回滚后访问过期 ORM 对象。
- 通用异常日志新增 password/secret 家族结构化与文本脱敏；OSS 局部异常只返回通用错误编号；产品漏洞补偿后继续传播 `CancelledError`、`SystemExit`、`KeyboardInterrupt`。

### TDD / Verification After Fixes

- A 线：RED `5 failed` 加 1 个工具状态合同失败；GREEN 统计 `187 passed, 5 skipped`、前端合同 `14 passed`、相关 API/路由 `72 passed`、隔离 PG `38 passed`；前端构建通过。
- B 线：RED 非 PG `51 passed, 8 failed`、真实 PG `1 passed, 2 failed`；修复测试夹具后非 PG `59 passed`，真实 PG 的并发 rerun、重复字典和取消 fencing `3 passed`。
- C 线：RED 10 项（脱敏 5、OSS 1、进程控制 4）；GREEN 最小 `17 passed`，扩大回归 `268 passed, 3 deselected`。
- A/B/C 组合回归：`384 passed, 5 skipped, 3 warnings`；跳过项为既有外部条件，警告为既有 SQLModel/Pydantic 弃用提示。
- 前端生产构建：`1918 modules transformed`，通过；仅既有大 chunk 告警。
- 当前 80 个变更/新增 Python 文件 Ruff `E9/F/I` 与 `git diff --check` 通过。

### Next Step After Fixes

- Round 9 的接受项已完成聚焦和组合验证。复用同一 Reviewer A/B/C 开展 Round 10 全树只读复审；只有该完整轮次无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 10 - 崩溃恢复、全仓页面真实性与传输安全复审

### Reviewer Findings

| ID | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- |
| R10-A-01 | P1 | 安全评估任务新增页只提示后续提供，未调用已有创建接口 | ACCEPT_CURRENT_FEATURE |
| R10-A-02 | P1 | 四个系统漏洞分类页使用相同查询合同，展示相同数据集 | ACCEPT_CURRENT_FEATURE |
| R10-A-03 | P1 | 用户、角色、组织管理仍为固定数据和本地假成功 | ACCEPT_CURRENT_FEATURE |
| R10-A-04 | P2 | 消息中心调用后端不存在的 `/messages/*` 合同 | ACCEPT_CURRENT_FEATURE |
| R10-A-05 | P2 | 任务删除按钮没有按后端租约过期语义恢复可用 | ACCEPT_CURRENT_FEATURE |
| R10-B-01 | P1 | 接口102漏洞同步 ACK 后使用裸后台协程，进程崩溃后不可恢复 | ACCEPT_CURRENT_FEATURE |
| R10-B-02 | P1 | rerun 提交执行记录后、注册 job 前崩溃，启动恢复会创建第二执行记录 | ACCEPT_CURRENT_FEATURE |
| R10-B-03 | P1 | 合法百万行口令字典仍同时保留多套 Python 容器，内存峰值过高 | ACCEPT_CURRENT_FEATURE |
| R10-B-04 | P2 | 相同 orderID、不同 fileID 并发口令字典上传可插入重复字典 | ACCEPT_CURRENT_FEATURE |
| R10-B-05 | P2 | 调度配置已提交后替换 job 失败，当前进程丢失调度且恢复时间不一致 | ACCEPT_CURRENT_FEATURE |
| R10-C-01 | P1 | 非开发环境允许门户 SSO 使用 HTTP 传输令牌和共享密钥 | ACCEPT_CURRENT_FEATURE |
| R10-C-02 | P2 | OSS 下载用 `StreamingResponse` 包装完整 bytes，实际整文件入内存 | ACCEPT_CURRENT_FEATURE |
| R10-C-03 | P2 | RASA 报告通过 `print` 输出完整漏洞、目标和 POC 内容 | ACCEPT_CURRENT_FEATURE |

### Full-Suite Event

- Round 9 修复后的首次全量后端为 `2112 passed, 14 skipped, 2 failed`。两项失败的 SSO 参数在 pytest 收集时生成时间戳，执行到该文件时已超过 300 秒允许窗口。
- 测试改为参数化秒/毫秒模式并在用例执行时生成当前时间；SSO 聚焦套件 `15 passed`。该项为测试时钟夹具缺陷，未修改生产 SSO 验签逻辑。

### Next Step

- Round 10 有新增 P1/P2，不满足 stop condition。三条固定修复线已分别接管 A/B/C 问题；完成 TDD、真实 PG、前端构建和组合回归后进入 Round 11。

### Code Changes

- 安全评估新增页调用真实 `POST /detection-tasks` 创建 `SECURITY_TEST`；无法持久化区分的系统漏洞分类、用户/角色/组织和消息中心移除假数据、假成功及不存在 URL，改为明确不可操作空态。
- 任务删除按钮按北京时间无时区的租约截止时间区分活动和过期租约，最终仍由后端状态合同裁定。
- 接口102保存请求快照并接入数据库驱动 worker；使用租约、`FOR UPDATE SKIP LOCKED`、重试和启动恢复，重放只唤醒 worker；达到最大尝试数且无活动租约的记录转为终态失败。
- 启动恢复复用唯一 running execution ID，并确定性取消多余 running 记录；调度替换依赖 APScheduler `replace_existing`，注册失败保留旧 job。
- 口令字典扫描输入只保留共享的紧凑用户名/密码元组；接口33字典后处理按 `orderID` 串行化，`ministry_order_id` 增加唯一约束和历史重复清理迁移。
- 非 dev/test 环境强制门户 SSO 使用 HTTPS，并支持 `PORTAL_CA_BUNDLE`；OSS 下载使用受控路径 `FileResponse`；RASA 只记录不含漏洞内容的计数摘要。

### TDD / Verification After Fixes

- A 线 RED `5 failed`，聚焦 GREEN `5 passed`；主代理前端生产构建通过，`1918 modules transformed`。
- B 线 RED `44 passed, 5 failed`；非 PG GREEN `50 passed`，真实 PG 从 `5 passed` 扩展至 `7 passed`，覆盖102过期租约恢复、最大次数终态化、rerun execution 恢复和跨 fileID 字典串行化。
- C 线 RED 4 项；安全/扫描器 `99 passed`，隔离 PG OSS API `22 passed`。
- Round 10 A/B/C 组合套件：`163 passed, 3 warnings`。
- 升级 SQL：全新临时库先执行 `vul.sql`，造重复字典和关联，连续执行 `vul_full_review_upgrade.sql` 两次；最终一条字典、一条关联、唯一索引存在，幂等通过。
- 当前 86 个变更/新增 Python 文件 Ruff `E9/F/I` 和 `git diff --check` 通过。

### Next Step After Fixes

- Round 10 接受项已修复并有聚焦、组合、真实 PG 和迁移证据。复用同一 A/B/C 开展 Round 11 全树只读复审。

## Round 11 - 远端执行身份、剩余正式页面与局部日志复审

### Reviewer Findings

| ID | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- |
| R11-A-01 | P1 | 执行记录“查看扫描结果”展示固定 CVE，没有按执行 ID 查询真实结果 | ACCEPT_CURRENT_FEATURE |
| R11-A-02 | P2 | 安全评估创建后仍暴露全部“功能开发中”的测试流程和重保时间动作 | ACCEPT_CURRENT_FEATURE |
| R11-A-03 | P2 | 密码修改及辅助认证路由无后端合同却本地提示成功 | ACCEPT_CURRENT_FEATURE |
| R11-A-04 | P3 | 安全评估列表厂商和 ID/名称筛选与创建合同不一致 | ACCEPT_CURRENT_FEATURE |
| R11-B-01 | P1 | 接口102同步服务内部 commit，业务落库与 worker completed 状态不在同一事务 | ACCEPT_CURRENT_FEATURE |
| R11-B-02 | P1 | 字典去重迁移未迁移 `detection_task_pwd_dict`，删除重复字典会级联丢关联 | ACCEPT_CURRENT_FEATURE |
| R11-B-03 | P1 | Task 单次部侧扫描在领取轮次后崩溃，重启会按次数误标完成 | ACCEPT_CURRENT_FEATURE |
| R11-B-04 | P2 | DetectionTask 只恢复本地 execution ID，未持久化远端任务 ID，会重复创建扫描 | ACCEPT_CURRENT_FEATURE |
| R11-C-01 | P2 | 文件、产品漏洞和 OSS 局部持久化失败日志仍直接记录原始异常 | ACCEPT_CURRENT_FEATURE |

### Full Verification Before Fixes

- Round 10 修复后的完整后端套件：`2132 passed, 14 skipped, 3 warnings`，警告均为既有弃用提示。
- Round 11 三路仍发现 P1/P2，因此完整自动化绿色不构成 stop condition。

### Next Step

- A 修复真实执行结果与未实现页面动作；B 增加远端扫描身份持久恢复并修复102事务和字典迁移；C 收口局部异常日志。完成后进入 Round 12。

### Code Changes

- 执行记录详情改为按执行 ID 查询真实扫描结果；安全评估列表补齐真实厂商及任务 ID/名称筛选。没有后端合同的测试流程、重保动作、密码修改、二次认证、首次登录和密码过期页面统一改为不可操作空态。
- 接口102同步服务移除内部 `commit`，业务数据与 worker 完成状态由外层事务原子提交；过期且重试耗尽的任务可确定性进入失败终态。
- `Task` 仅在扫描结果已知后增加执行次数；`DetectionTask` 新增 `(任务来源, 任务ID, 执行序号, 工具ID)` 唯一远端执行检查点，外部任务创建后立即独立持久化，重启复用远端任务 ID 继续轮询和取报告。
- 字典去重升级同时迁移 `task_password_dict` 与 `detection_task_pwd_dict`，仅删除不再被任何字典引用的淘汰文件。
- 文件、产品漏洞及 OSS 局部失败日志统一使用安全错误上下文和错误 ID，不记录原始异常载荷。

### TDD / Verification After Fixes

- A/C 前端真实性与安全集中回归：`139 passed, 2 warnings`；前端生产构建通过，`1918 modules transformed`，仅保留既有大 chunk 提示。
- B 持久化、调度和真实 PG 集中回归：`62 passed, 2 warnings`，覆盖接口102原子提交、远端任务崩溃恢复、rerun 竞争、Task 轮次和字典双关联迁移。
- 全新临时数据库执行 `vul.sql`，再连续执行 `vul_full_review_upgrade.sql` 两次：通过；新增远端执行表、索引、唯一约束及任务恢复列均存在。
- 测试夹具发现两处旧 `execute_task` 替身未接受新增 `execution_no` 参数，导致后台协程退出而事件无限等待；已同步签名并为等待增加短超时。修复后完整 B 组由超时收敛为 `62 passed`。
- 当前全部变更/新增 Python 文件 Ruff `E9/F/I` 通过；`git diff --check` 通过。

### Next Step After Fixes

- Round 11 接受项已完成修复与聚焦验证。复用固定 A/B/C 开展 Round 12 全树只读复审；只有完整 Round 12 无新增或未解决 P0/P1/P2，才满足 stop condition。

## Round 12 - 多实例扫描、真实结果展示与剩余错误旁路

### Reviewer Findings

| ID | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- |
| R12-A-01 | P1 | 执行详情未兼容 XRAY 主机及漏洞结果的真实字段结构，部分结果为空或缺资产/时间 | ACCEPT_CURRENT_FEATURE |
| R12-A-02 | P2 | 执行记录前端发送 `page_no`，后端只接收 `page`，翻页始终返回第一页 | ACCEPT_CURRENT_FEATURE |
| R12-A-03 | P2 | 接口32存在已过期租约时页面仍永久禁用删除并隐藏恢复/对账动作 | ACCEPT_CURRENT_FEATURE |
| R12-A-04 | P2 | 安全评估列表读取 `target_asset_count`，后端搜索结果未返回真实资产数量 | ACCEPT_CURRENT_FEATURE |
| R12-B-01 | P1 | 远端创建、状态、明确失败或报告获取失败被普通字典聚合为父任务成功 | ACCEPT_CURRENT_FEATURE |
| R12-B-02 | P1 | APScheduler 仅进程内单飞，多应用实例可重复执行同一任务并创建远端扫描 | ACCEPT_CURRENT_FEATURE |
| R12-C-01 | P2 | OSS 元数据失败后的二次补偿查询/回滚仍记录原始异常和 traceback | ACCEPT_CURRENT_FEATURE |
| R12-C-02 | P2 | 307 worker 将原始异常写日志及 `last_error/result_data`，并可由 API 返回 | ACCEPT_CURRENT_FEATURE |
| R12-C-03 | P2 | 接口102 worker、调度器和统计归档补偿路径仍存在原始异常日志旁路 | ACCEPT_CURRENT_FEATURE |

### B-line Fixes Completed

- 远端创建失败、状态查询异常、远端状态3和报告获取失败全部抛至父任务；已失败检查点不再作为成功结果复用。
- 工具聚合只要存在一个失败，DetectionTask/Task 父任务进入失败路径，不生成成功终态及成功回调。
- 两条调度入口使用 PostgreSQL 事务级 advisory claim，锁键为任务来源与任务 ID；扫描前不再中途提交，锁覆盖整个远端执行窗口并随事务自动释放。
- RED/GREEN 新增 4 类远端失败、聚合失败及两种任务来源的真实 PG 跨实例认领测试；调度/恢复/回调组合回归 `81 passed, 2 warnings`。

### Current Status

- Round 12 有新增 P1/P2，不满足 stop condition。A/B/C 按互斥文件范围并行修复，完成后进行组合、全量及 Round 13 复审。

### A/B/C Fixes And Verification

- A：执行详情兼容 XRAY 主机/漏洞及 DAS/RASA 实际字段；分页改用 `page`；接口32按北京时间无时区判断租约，过期时复用现有删除端点触发恢复并开放真实对账；检测任务列表批量聚合资产数。RED `3 failed, 1 passed`，GREEN `4 passed`，扩大前端合同 `31 passed`，构建通过。
- B：修复 `_create_execution_record` 内部 commit 提前释放 claim 的遗漏；跨实例真实 PG 测试证明第二 scheduler 不进入执行链；扫描失败传播及 scheduler 日志安全回归扩大为 `96 passed`。
- C：OSS 补偿、307 worker、接口102 worker、统计归档日志与持久错误统一为安全摘要和 errorID；RED 5 项，GREEN `5 passed`，扩大回归 `413 passed, 10 skipped`。
- 主代理额外收口统计传输 `status_text/stage_evidence` 和 307 导出不确定证据中的原始异常文本；对应安全合同增至 `6 passed`。
- Round 12 核心组合套件 `95 passed`；统计/307 扩展 `324 passed, 5 skipped`；全部变更 Python Ruff `E9/F/I`、`git diff --check` 通过；前端生产构建通过，`1918 modules transformed`。

### Next Step After Fixes

- Round 12 接受项已修复并有真实 PG、持久字段、安全日志、前端合同和构建证据。复用同一 A/B/C 开展 Round 13 全树只读复审。

## Round 13 - 事务可见性、周期失败身份与剩余操作边界

### Reviewer Findings

| ID | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- |
| R13-A-01 | P2 | 接口32 `metadata_prepared` 活动租约仍显示上报按钮 | ACCEPT_CURRENT_FEATURE |
| R13-A-02 | P2 | 安全评估列表读取 `vendor_name`，搜索响应未批量补齐厂商名 | ACCEPT_CURRENT_FEATURE |
| R13-A-03 | P2 | 执行记录后端返回失败原因，正式页面没有展示入口 | ACCEPT_CURRENT_FEATURE |
| R13-B-01 | P1 | 事务级 advisory claim 要求远端扫描期间保持长事务和任务行锁，取消/重跑不可见且阻塞 | ACCEPT_CURRENT_FEATURE |
| R13-B-02 | P1 | 周期部委任务明确远端失败后未消费执行序号，下轮永久复用 failed 检查点 | ACCEPT_CURRENT_FEATURE |
| R13-C-01 | P2 | 调度器专用脱敏器遗漏通用 `DB_PASSWORD/secret`，原始异常可进入持久字段 | ACCEPT_CURRENT_FEATURE |
| R13-C-02 | P2 | 接口14回调 sender/worker 外层记录并持久化原始异常 | ACCEPT_CURRENT_FEATURE |
| R13-C-03 | P2 | CONNECT_PROBE 对工具和资产笛卡尔积一次性 gather，无数量和并发上限 | ACCEPT_CURRENT_FEATURE |

### Main-Agent Adjudication

- 8 项均有当前正式链路、持久字段或可达页面的直接证据，全部接受；无延后、拒绝或升级项。
- 全仓 Ruff 仍有大量基线问题，不作为本轮新增发现；本轮只校验变更文件，避免扩大到无关格式化。

### Code Changes

- 调度 claim 改为专用 PostgreSQL 连接上的会话级 advisory lock。锁覆盖远端执行，但业务会话在扫描前提交执行记录、处理中状态和起始日志，不再长时间占用业务事务或任务行锁；取消、重跑和执行记录查询在扫描期间可见。
- 远端扫描器明确返回失败终态时抛出专用异常；周期部委任务消费当前 `execution_no`，下轮使用新身份重新创建远端任务，网络/查询等未知失败仍保留原轮次恢复语义。
- 调度与接口14回调持久错误统一为带 `errorID` 的安全摘要，脱敏上下文仅用于日志和证据，不再保存原始异常。
- CONNECT_PROBE 对工具/资产组合去重，增加 `CONNECT_PROBE_MAX_PAIRS` 和 `CONNECT_PROBE_MAX_CONCURRENCY`，通过 semaphore 有界执行。
- 接口32活动租约隐藏上报；安全评估搜索批量补齐厂商名；执行记录列表展示后端失败原因。

### Verification

- 页面、探针、调度、回调安全聚焦回归：`53 passed, 10 skipped`。
- 真实 PostgreSQL：两种任务来源的 claim 竞争、锁释放重获、扫描运行中取消和双 scheduler 单飞共 `4 passed`。
- 调度合同新增明确远端失败轮次测试，验证后续执行号从 1 递增到 2。
- 变更文件 Ruff `E9/F/I` 与 `git diff --check` 在进入 Round 14 前重新执行；全量 `tests`、`app/tests` 必须分开运行，避免已确认的跨测试目录夹具互扰。

### Next Step

- Round 13 有 P1/P2，尚不满足 stop condition。复用同一 A/B/C 开展 Round 14 完整复审。

## Round 14 - 混合失败、连接预算与探针真实性复审

### Reviewer Findings

| ID | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- |
| R14-A-01 | P1 | 已持久化 failed 远端检查点重启后抛普通异常，周期号永久不前进 | ACCEPT_CURRENT_FEATURE |
| R14-A-02 | P1 | CONNECT_PROBE 实际由后端连接，却按所选工具生成“工具到资产”结果 | ACCEPT_CURRENT_FEATURE |
| R14-A-03 | P2 | CONNECT_PROBE 上限检查发生在组合收集之后 | DUPLICATE R14-B-04，已在收集第 limit+1 项时立即拒绝 |
| R14-B-01 | P1 | 多工具“明确失败+未知失败”会错误消费整个周期号，未知远端任务失去恢复身份 | ACCEPT_CURRENT_FEATURE |
| R14-B-02 | P1 | 最后一轮明确失败未移除 job，下次调度把失败状态改为完成 | ACCEPT_CURRENT_FEATURE |
| R14-B-03 | P1 | 长期会话锁连接与业务连接共池，批量恢复可耗尽连接池 | ACCEPT_CURRENT_FEATURE |
| R14-B-04 | P2 | 探针完整构造组合后才检查上限 | ACCEPT_CURRENT_FEATURE |
| R14-C-01 | P1 | 长期会话锁连接缺少全局任务并发预算 | DUPLICATE R14-B-03 |
| R14-C-02 | P2 | 探针上限检查过晚 | DUPLICATE R14-B-04 |
| R14-C-03 | P3 | 接口14普通 transport 失败回执没有 errorID | ACCEPT_CURRENT_FEATURE |

### Code Changes

- 只有全部失败工具都处于明确远端失败终态时才消费周期轮次；只要存在状态未知失败，保留原执行号和远端检查点供恢复。
- 达到最大次数的明确失败保持失败状态、清空下一运行时间并移除 job；再次触发入口也不会改写为完成。
- 新增 `SCHEDULER_MAX_CONCURRENT_TASKS`，全局执行槽在申请 advisory lock 之前限流；并发值按数据库池容量保守收缩，给业务事务保留连接。
- 已持久化 `phase=failed` 检查点恢复时继续抛 `RemoteScanTerminalError`，与实时明确失败语义一致。
- 由于项目不存在工具端代理探测合同，CONNECT_PROBE 明确改为平台后端到资产的探测；每个资产只测一次并返回 `probe_source=platform`。前端名称改为“平台连通性测试”，隐藏工具配置/选择并提交 `CONNECT_PROBE` 大写任务类型。
- 探针在收集第 `limit+1` 个唯一资产时立即拒绝，不再展开剩余输入；网络执行仍受 semaphore 限制。
- 接口14所有失败回执在持久化前补齐安全 errorID，`last_error` 可与结构化证据关联。

### Verification

- Round 14 前宽回归：后端 `tests` 为 `1777 passed, 14 skipped`；单独 `app/tests` 为 `398 passed`；前端生产构建通过，`1918 modules transformed`。
- Round 14 修复后调度、探针、前端合同、回调和真实 PG 检查点恢复：`69 passed`。
- 测试前置条件事件：普通 pytest 未注入 `CHENG_TEST_LOCAL_PG_DSN`，在 `318 passed, 5 skipped` 后由 5 个 PG 前置条件停止；改用受保护脚本后完整通过，属于调用配置而非生产缺陷。

### Next Step

- Round 14 有 P1/P2，不满足 stop condition。复用固定 A/B/C 开展 Round 15 全树复审。

## Round 15 - 任务取消、探针边界与补偿证据复审

### Reviewer Findings

| ID | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- |
| R15-A-01 | P1 | CONNECT_PROBE 接受普通资产或空目标，最终可能以空结果成功 | ACCEPT_CURRENT_FEATURE |
| R15-A-02 | P1 | 执行记录页面无法识别和展示 `probe_results` | ACCEPT_CURRENT_FEATURE |
| R15-A-03 | P2 | 两个资产选择器使用了后端不识别的查询参数名 | ACCEPT_CURRENT_FEATURE |
| R15-B-01 | P1 | 取消执行只取消子记录，父任务仍可被启动恢复 | ACCEPT_CURRENT_FEATURE |
| R15-B-02 | P2 | 数据库池总容量为 1 时会被长期锁连接耗尽 | ACCEPT_CURRENT_FEATURE |
| R15-B-03 | P2 | 调度状态只保存一个运行任务，与并发配置不一致 | ACCEPT_CURRENT_FEATURE |
| R15-C-01 | P1 | DetectionTask 明确远端终态失败没有消费轮次 | ACCEPT_CURRENT_FEATURE |
| R15-C-02 | P2 | CONNECT_PROBE 关联持久化和重新加载可绕过目标上限 | ACCEPT_CURRENT_FEATURE |
| R15-C-03 | P2 | 数据库池最小容量问题 | DUPLICATE R15-B-02 |
| R15-C-04 | P2 | 接口32补偿忽略删除返回 `False`，异常日志直接记录原始异常 | ACCEPT_CURRENT_FEATURE |

### Main-Agent Adjudication

- 9 个独立问题均有正式入口或恢复路径证据，全部接受；1 项重复合并处理。
- 测试过程中额外复现统一异常脱敏器遗漏独立 `token=...` 文本，作为 R15-C-04 的根因修复并补回归。

### Code Changes

- CONNECT_PROBE 创建、更新、关联加载和执行四层统一限制：只允许有效预警资产，去重并限制数量；空目标、无效地址端口、普通资产和空探测结果均失败。
- DetectionTask 明确远端终态失败消费当前执行号；最终轮保持失败、清空下次运行时间并移除 job，未知失败仍保留恢复身份。
- 一次性执行取消后父任务停用并移除 job；周期任务只取消当前轮，恢复待执行并保留下一运行时间。
- 调度状态增加完整 `running_tasks` 集合，同时保留旧标量兼容字段；数据库连接池总容量小于 2 时配置启动即拒绝。
- 执行记录页面识别并展示平台探测结果；CONNECT_PROBE 隐藏普通资产入口并强制至少选择一个靶标资产；两个资产选择器参数与后端合同对齐。
- 接口32补偿对删除 `False` 保留无主文件证据和 errorID；清理异常使用结构化安全上下文，统一脱敏器补齐独立 `token` 文本。

### Verification

- 调度、轮次、取消、目标验证和前端合同：`54 passed`，追加父任务取消状态后调度文件单测 `50 passed`。
- 接口32真实 PostgreSQL 夹具和脱敏回归：`4 passed`。
- 配置、日志和前端合同组合：`37 passed`。
- `git diff --check` 通过。
- Round 16 前全量验证：后端 `tests` 为 `1793 passed, 14 skipped`；独立 `app/tests` 为 `400 passed`；前端生产构建通过，`1918 modules transformed`。

### Next Step

- Round 15 有 P1/P2，不满足 stop condition。完成全量验证后复用固定 A/B/C 开展 Round 16 全树复审。

## Round 16 - 跨实例取消、资产身份与接口31不确定结果

### Reviewer Findings

| ID | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- |
| R16-A-01 | P1 | `detection_task_asset(task_id, asset_id)` 把普通资产和预警资产的同值 ID 错判为重复 | ACCEPT_CURRENT_FEATURE |
| R16-A-02 | P1 | 接口31网络结果不确定时，页面没有状态和人工对账入口 | ACCEPT_CURRENT_FEATURE |
| R16-B-01 | P1 | 取消只作用于当前进程协程，其他实例仍可继续轮询远端扫描 | ACCEPT_CURRENT_FEATURE |
| R16-B-02 | P1 | 明确失败按 `execution_no` 写完成次数，人工取消形成序号空洞后会提前结束周期任务 | ACCEPT_CURRENT_FEATURE |
| R16-B-03 | P2 | 调度状态的运行集合仍来自进程内存，不能代表集群状态 | ACCEPT_CURRENT_FEATURE |
| R16-C-01 | P2 | 历史小写 `connect_probe` 可绕过创建、更新和执行分支判断 | ACCEPT_CURRENT_FEATURE |
| R16-C-02 | P2 | 探针关联加载先截断再去重，并静默忽略缺失/删除资产 | ACCEPT_CURRENT_FEATURE |

### Code Changes

- DetectionTask 类型在模型、服务和调度入口统一归一化为大写；`CONNECT_PROBE` 的创建、更新、注册和执行使用同一合同。
- 预警资产关联查询先去重再限制数量；任何缺失、已删除或缺少有效地址端口的关联都会使执行失败，不再静默缩小目标集。
- `detection_task_asset` 唯一身份改为 `(task_id, asset_type, asset_id)`，模型、新装 SQL 和升级 SQL 保持一致。
- 远端轮询每轮读取持久化执行状态；另一实例把执行记录置为取消后，本实例在下一次远端状态查询前终止。
- DetectionTask 明确失败仅将 `executed_count` 加一，不再使用可能存在空洞的 `execution_no` 作为完成次数。
- 调度状态从 `detection_task_execution` 与部侧 `task` 的持久状态生成集群运行集合，同时保留当前实例集合用于诊断。
- 接口31列表投影最近一次出站 attempt；不确定发送返回 HTTP 202 和 attempt 证据，前端禁止重复选中并提供通用人工对账入口。

### Test And Environment Corrections

- Round 11 远端检查点隔离 schema 补建 `detection_task` 与 `detection_task_execution`，以覆盖新增的跨实例取消查询。
- 本地 PostgreSQL 固定使用 `127.0.0.1:54321/codex_vul_full_review`；异步真库集合必须注入 `postgresql+asyncpg://` DSN。
- `tests` 与 `app/tests` 继续分进程运行；后者必须临时注入 `DB_NAME=codex_vul_full_review`，禁止清理 `dev_test_vul`。
- 第一次使用默认 5432、通用 DSN 和两分钟窗口的运行均属于环境调用错误，未计为生产缺陷或通过证据。

### Verification

- 调度与前端业务重点合同：`115 passed`。
- DetectionTask 与 SQL 真实 PostgreSQL：`22 passed`，包括同值不同资产类型可并存、同类型重复被拒绝。
- 后端主测试集：`1802 passed, 14 skipped`。
- 后端原项目 API 测试集：`400 passed`。
- 前端生产构建：PASS，`1918 modules transformed`。
- 变更 Python Ruff `E9/F/I`：PASS。

### Next Step

- Round 16 有 P1/P2，不满足 stop condition。复用固定 A/B/C 开展 Round 17 全树复审。

## Round 17 - 取消前置 fence、接口31恢复与当前树凭据清理

### Reviewer Findings

| ID | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- |
| R17-A-01 | P2 | 接口31的 `draft`、过期 `reporting` 和确认未发送状态没有页面恢复入口 | ACCEPT_CURRENT_FEATURE |
| R17-B-01 | P1 | 多工具排队时，取消后取得并发槽的工具仍会创建新远端扫描 | ACCEPT_CURRENT_FEATURE |
| R17-C-01 | P1 | `backend/app/tests/.env.local` 仍被 Git 跟踪并包含协议私钥 | ACCEPT_CURRENT_FEATURE；历史轮换为外部 P0 |
| R17-C-02 | P2 | 系统漏洞表单与 SSO Axios 错误对象写入浏览器控制台 | ACCEPT_CURRENT_FEATURE |
| R17-C-03 | P3 | `EVIDENCE.md` 首页轮次停留在 Round 2/6 | ACCEPT_CURRENT_FEATURE |

### Code And Material Changes

- 每个扫描工具获得并发槽后立即检查持久取消状态，并在远端创建前再次检查；取消后不再初始化新的远端扫描。
- 接口31页面复用已有 attempt report API：恢复 `draft`、可重试 `failed` 和过期 `reporting`；普通批量上报不再选择已有未决 attempt 的日志。
- 通用对账弹窗按调用方开关增加“确认未发送”，接口31提交 `outcome=failed` 与 `sent=false`，释放为可安全重试状态。
- 删除已跟踪 `backend/app/tests/.env.local`；部侧 API 测试改为环境变量优先、文件可选，并仅在夹具内设置非敏感平台身份占位值。
- 删除系统漏洞完整表单/口令字典控制台输出和 SSO 完整错误对象输出，增加静态安全哨兵。
- 更新证据首页、当前轮次和真实本地 PostgreSQL 端口。

### Verification

- 调度、接口31与安全重点合同：`135 passed`。
- 后端主测试集：`1804 passed, 14 skipped`。
- 无 tracked `.env.local` 的原项目 API 测试：`400 passed`。
- 当前树私钥扫描：PASS。
- 前端生产构建：PASS，`1918 modules transformed`。

### External Action

- 已进入 Git 历史的协议私钥必须由项目组轮换，并按批准流程处理历史；当前代码删除文件不能替代密钥失效。

### Next Step

- Round 17 有 P1/P2，不满足 stop condition。复用固定 A/B/C 开展 Round 18 全树复审。

## Round 18 - 并发状态映射、取消传播与日志边界

### Inputs

- Feature: zheng-protocol-interfaces-5-8-15-24-29-32 全仓补充审查。
- Services reviewed: vul/backend、vul/frontend。
- Diff range: f3c38871c8a740b231f0e09190d47a7ac6dc313c..working-tree。
- 固定 Reviewer A/B/C 均读取本补充目录全部资料后只读复审。

### Reviewer Findings

| ID | Reviewer | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- | --- |
| R18-A-01 | A | P2 | 接口31并发占用与需对账异常未被批量上报入口捕获，正常竞争返回 HTTP 500 | ACCEPT_CURRENT_FEATURE |
| R18-A-02 | A | P2 | 前端仍会输出含请求配置和认证头的 Axios 错误对象 | ACCEPT_CURRENT_FEATURE |
| R18-B-01 | B | P3 | asyncio.CancelledError 不属于 Exception，多工具聚合会把取消对象误走成功分支 | ACCEPT_CURRENT_FEATURE |
| R18-C-01 | C | P2 | SSO 查询对象和 Axios 错误可把认证信息写入浏览器控制台 | DUPLICATE R18-A-02 |
| R18-C-02 | C | P2 | X-Ray 协议错误与状态轮询直接输出厂商原始异常 | ACCEPT_CURRENT_FEATURE |

### Main-Agent Adjudication

- 接受 3 个独立 P2 与 1 个 P3；A/C 的前端日志发现合并为同一根因。
- 历史协议私钥轮换与历史清理仍是已记录外部行动，不重复计为当前树问题。

### Code Changes

- 接口31批量上报将出站 attempt 冲突与需对账异常映射为结构化 HTTP 409/202。
- 多工具结果聚合在业务解析前显式传播 asyncio.CancelledError。
- X-Ray 协议错误仅保留固定安全摘要，状态轮询不再输出原始异常。
- Axios 统一剥离请求头、请求体、查询参数、底层 request 和响应头后再把错误交给页面。
- 删除路由中的 SSO 查询对象和原始用户信息错误对象日志。
- 新增接口状态、取消传播、X-Ray 日志和前端认证边界回归测试。

### Verification

- RED：新增回归首次运行 5 failed，准确命中四个根因。
- GREEN：新增回归 6 passed。
- 受影响完整测试文件：219 passed。
- 前端生产构建：PASS，1918 modules transformed。
- 改动 Python Ruff E9/F/I：PASS（74 files）。
- git diff --check：PASS。

### Deferred / Rejected

- Deferred: 无。
- Rejected: 无。
- Escalated: 历史密钥轮换/历史清理沿用既有外部行动。

### Next Step

- Round 18 有新 P2，不满足 stop condition。复用固定 A/B/C 开展 Round 19 全树复审。

## Round 19 - 业务冲突身份与敏感响应边界

### Inputs

- Feature: zheng-protocol-interfaces-5-8-15-24-29-32 全仓补充审查。
- Services reviewed: vul/backend、vul/frontend。
- Diff range: f3c38871c8a740b231f0e09190d47a7ac6dc313c..working-tree。
- 固定 Reviewer A/B/C 均读取本补充目录全部资料后只读复审。

### Reviewer Findings

| ID | Reviewer | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- | --- |
| R19-A-01 | A | P2 | 接口31的 202/409 响应未被正式页面完整消费，且冲突响应可能缺少 attemptId | ACCEPT_CURRENT_FEATURE |
| R19-B-01 | B | - | 无需修改的问题 | - |
| R19-C-01 | C | P1 | 检测任务口令字典详情返回完整 dict_content，页面还输出完整任务对象 | ACCEPT_CURRENT_FEATURE |
| R19-C-02 | C | P2 | 全局 422 响应直接返回 Pydantic input/ctx，可回显口令或令牌 | ACCEPT_CURRENT_FEATURE |
| R19-C-03 | C | P3 | EVIDENCE 首页轮次状态过期 | ACCEPT_CURRENT_FEATURE |

### Main-Agent Adjudication

- 接受 1 个 P1、2 个 P2 和 1 个 P3；Reviewer B 无发现。
- 接口31冲突必须返回实际占用资源的 attempt ID，页面对 202 成功响应与 409 异常响应使用同一结构化业务状态处理。
- 口令字典列表只返回页面所需元数据；422 只返回 loc、msg、type，不回显原始输入或校验上下文。

### Code Changes

- 出站 attempt 异常携带持久化 attempt ID；唯一键竞争后查询当前活动资源占用者并返回其 ID。
- 平台日志页面识别 202 uncertain 与 409 conflict/uncertain，提示后刷新资源状态。
- 检测任务口令字典关联只返回 id、名称、类型和创建时间；删除页面完整任务 JSON 输出。
- 请求校验异常响应剥离 input 和 ctx，仅保留安全的字段定位、说明与类型。
- 增加真实 PostgreSQL 并发占用者、敏感字典正文、422 输入回显和前端消费合同回归测试。

### Verification

- RED：新增重点回归首次运行 5 failed，1 passed，命中预期缺口。
- GREEN：修复后重点回归 6 passed；真实 PostgreSQL 活动资源占用者用例 1 passed。
- 受影响完整测试文件：166 passed，3 warnings。
- 前端生产构建：PASS，1918 modules transformed。
- 改动 Python Ruff E9/F/I：PASS；git diff --check：PASS。
- PostgreSQL 用例首次两次失败分别来自非法测试协议值及 rollback 后访问过期 ORM 对象，均只修正测试数据/夹具；生产修复未为测试放宽协议。

### Deferred / Rejected

- Deferred: 无。
- Rejected: 无。
- Escalated: 历史密钥轮换/历史清理沿用既有外部行动。

### Next Step

- Round 19 有新 P1/P2，不满足 stop condition。复用固定 A/B/C 开展 Round 20 全树复审。

## Round 20 - 响应形状、工单状态与 OSS 日志边界

### Inputs

- Feature: zheng-protocol-interfaces-5-8-15-24-29-32 全仓补充审查。
- Services reviewed: vul/backend、vul/frontend。
- Diff range: f3c38871c8a740b231f0e09190d47a7ac6dc313c..working-tree。
- 固定 Reviewer A/B/C 均读取 Round 19 后共享记忆并只读全树复审。

### Reviewer Findings

| ID | Reviewer | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- | --- |
| R20-A-01 | A | P2 | 工单列表混淆本地处置 status 与部侧 report_status | ACCEPT_CURRENT_FEATURE |
| R20-B-01 | B | P2 | 接口31页面按 detail 包装读取，但全局异常处理器实际返回平铺业务对象 | ACCEPT_CURRENT_FEATURE |
| R20-C-01 | C | P2 | OSS 临时下载两处 logger.exception 绕过已有脱敏助手 | ACCEPT_CURRENT_FEATURE |
| R20-C-02 | C | P3 | 启动中途失败时已启动组件未显式逆序回收 | DEFER_OUT_OF_SCOPE |

### Main-Agent Adjudication

- 接受 3 个当前树 P2，并按真实后端响应、独立状态字段和统一安全日志边界修复。
- P3 仅影响同进程重试、测试宿主或嵌入运行；正常独立进程启动失败会退出。其修复会扩大到 scheduler/worker 生命周期协议，本轮记录但不为 P3 延长收敛循环。

### Code Changes

- 平台日志页面统一读取 `payload.detail ?? payload`，同时兼容平铺 202/409 与历史包装响应，避免待对账被误报成功。
- 工单列表响应和查询新增独立 `report_status`；保留原 `status` 处置状态。页面分别展示、筛选，不再以 `item.status` 覆盖上报状态。
- OSS 文件 ID 查询和临时复制异常使用 `_log_safe_error()`，保留 errorID、安全上下文、回滚和临时文件清理语义。
- 增加真实 HTTPException 响应形状、工单双状态、OSS 敏感哨兵回归测试。

### Verification

- 平台日志 RED：平铺处理器 1 passed、页面合同 1 failed；GREEN：2 passed。
- 工单 RED：服务、响应模型和页面 3 failed；GREEN：3 passed。
- OSS RED：2 failed，日志含原始 DB_PASSWORD/secret；GREEN：2 passed。
- 受影响完整测试文件：340 passed，2 warnings。
- Round 19 修复后的全量后端主测试：1812 passed，14 skipped，3 warnings。
- Round 19 修复后的原项目 app/tests：400 passed，3 warnings。
- 前端生产构建：PASS，1918 modules transformed；Ruff E9/F/I 与 git diff --check：PASS。
- 一次 app/tests 使用不存在的 `codex_vul_full_review_app` 产生 5 个 setup error；改回已存在专用库后 400 passed，裁定为运行参数错误，不计生产缺陷。

### Deferred / Rejected

- Deferred: R20-C-02 启动失败回收 P3，记录为后续生命周期可靠性改进。
- Rejected: 无。
- Escalated: 历史密钥轮换/历史清理沿用既有外部行动。

### Next Step

- Round 20 有新 P2，不满足 stop condition。复用固定 A/B/C 开展 Round 21 全树复审。

## Round 21 - 兼容入口认证链与接口1错误映射

### Inputs

- Feature: zheng-protocol-interfaces-5-8-15-24-29-32 全仓补充审查。
- Services reviewed: vul/backend、vul/frontend。
- Diff range: f3c38871c8a740b231f0e09190d47a7ac6dc313c..working-tree。
- 固定 Reviewer A/B/C 读取 Round 20 后共享记忆并只读全树复审；Reviewer C 长时间运行后由同一 agent 恢复完成，未更换审查员。

### Reviewer Findings

| ID | Reviewer | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- | --- |
| R21-A-01 | A | P3 | 接口31恢复/对账错误提示未兼容平铺 409 | DEFER_OUT_OF_SCOPE |
| R21-B-01 | B | P3 | 恢复冲突提示通用且页面不刷新 | DUPLICATE R21-A-01 |
| R21-C-01 | C | P1 | 兼容直连接口同时要求门户 JWT 与部侧平台 token，单个 Authorization 无法满足 | ACCEPT_CURRENT_FEATURE |
| R21-C-02 | C | P2 | 接口1 AuthException 未注册，认证拒绝落为通用 500 | ACCEPT_CURRENT_FEATURE |

### Main-Agent Adjudication

- C 的双认证问题成立，且实际覆盖全部 15 条使用 verify_platform_token 的兼容直连路径，不限于抽样的 8 条。
- 仅对这些精确路径跳过门户 JWT；平台 token、来源平台、签名、加密认证头和解密校验仍由 verify_platform_token 执行。
- AuthException 注册固定协议错误响应，不向客户端或日志回显具体认证失败原因。
- A/B 的 P3 不造成重复发送或数据损坏，后端状态机会拒绝并发操作；记录为页面提示与刷新体验改进，不为 P3 延长循环。

### Code Changes

- EXEMPT_URLS 增加 15 条精确兼容直连路径，并增加精确路径/后缀路径回归，防止扩大公开面。
- 当前全局异常处理模块注册 AuthException；HTTP 200 协议体返回固定 statusCode=401、statusText=认证失败，日志仅含请求上下文与 errorID。
- 增加生产 app 处理器注册、固定响应、敏感认证原因不入日志的合同测试。

### Verification

- RED：门户 JWT 精确路径与 AuthException 注册 2 failed。
- GREEN：2 passed。
- 认证、安全启动、配置与路由受影响完整测试：95 passed，3 warnings。
- Round 20 最终树后端主测试：1817 passed，14 skipped，3 warnings。
- Round 20 最终树 app/tests：400 passed，3 warnings。
- Ruff E9/F/I 与 git diff --check：PASS。

### Deferred / Rejected

- Deferred: R21-A-01 接口31恢复/对账平铺错误提示 P3；R20-C-02 启动失败回收 P3。
- Rejected: 无。
- Escalated: 历史密钥轮换/历史清理沿用既有外部行动。

### Next Step

- Round 21 有新 P1/P2，不满足 stop condition。复用固定 A/B/C 开展 Round 22 全树复审。

## Round 22 - 部侧协议异常与请求校验响应

### Inputs

- Feature: zheng-protocol-interfaces-5-8-15-24-29-32 全仓补充审查。
- Services reviewed: vul/backend、vul/frontend。
- Diff range: f3c38871c8a740b231f0e09190d47a7ac6dc313c..working-tree。
- 固定 Reviewer A/B/C 读取 Round 21 后共享记忆并只读全树复审；Reviewer B 由同一 agent 恢复后完成，未更换审查员。

### Reviewer Findings

| ID | Reviewer | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- | --- |
| R22-A-01 | A | P2 | 兼容入口 ValidationException、EncryptionException 与请求模型校验仍返回通用 422/500 | ACCEPT_CURRENT_FEATURE |
| R22-B-01 | B | P2 | 同一协议异常映射缺口 | DUPLICATE R22-A-01 |
| R22-C-01 | C | - | 无需修改的问题 | - |

### Main-Agent Adjudication

- A/B 指向同一根因：只注册 AuthException 不足以覆盖 verify_platform_token 的参数和加密错误，也不能覆盖路由模型先于依赖发生的 RequestValidationError。
- PlatformException 使用固定协议响应；只有 15 条精确平台 token 路径的 RequestValidationError 使用协议响应，普通门户 REST 保持原 422 格式。

### Code Changes

- 将 15 条兼容直连路径提取为 MINISTRY_PLATFORM_TOKEN_PATHS，EXEMPT_URLS 与异常映射共享同一来源。
- 注册 PlatformException：ValidationException 固定为参数校验失败，EncryptionException 固定为加密处理失败，均返回 HTTP 200 协议体且不回显异常原文。
- 精确协议路径的 RequestValidationError 返回 HTTP 200、statusCode=400、固定参数校验失败；其他路径继续返回安全 422 结构。
- 增加自定义协议异常、协议路径请求校验和普通 REST 422 边界测试。

### Verification

- RED：2 个 PlatformException 场景和 1 个协议 RequestValidationError 场景共 3 failed。
- GREEN：协议 3 项与普通 REST 422 1 项共 4 passed。
- 认证、安全启动、配置与路由完整测试：98 passed，3 warnings。
- Round 21 后最终树主测试：1819 passed，14 skipped，3 warnings。
- Ruff E9/F/I 与 git diff --check：PASS。

### Deferred / Rejected

- Deferred: R21-A-01 接口31恢复/对账提示 P3；R20-C-02 启动失败回收 P3。
- Rejected: 无。
- Escalated: 历史密钥轮换/历史清理沿用既有外部行动。

### Next Step

- Round 22 有新 P2，不满足 stop condition。复用固定 A/B/C 开展 Round 23 全树复审。

## Round 23 - 接口1请求模型校验一致性

### Inputs

- Feature: zheng-protocol-interfaces-5-8-15-24-29-32 全仓补充审查。
- Services reviewed: vul/backend、vul/frontend。
- Diff range: f3c38871c8a740b231f0e09190d47a7ac6dc313c..working-tree。
- 固定 Reviewer A/B/C 读取 Round 22 后共享记忆并只读全树复审。

### Reviewer Findings

| ID | Reviewer | 等级 | 问题 | 裁定 |
| --- | --- | --- | --- | --- |
| R23-A-01 | A | P2 | 接口1两条路径未纳入协议 RequestValidationError 映射，缺字段仍返回 HTTP 422 | ACCEPT_CURRENT_FEATURE |
| R23-B-01 | B | - | 无需修改的问题 | - |
| R23-C-01 | C | - | 无需修改的问题 | - |

### Main-Agent Adjudication

- 接口1在进入处理函数后的 AuthException 已返回协议体，模型校验阶段仍返回门户 422，确属同一接口合同不一致。
- 建立独立接口1路径集合并组合为协议错误路径集合；不把 health、docs 或其他普通 JWT 豁免路径纳入。

### Code Changes

- 增加 MINISTRY_PROVISION_PATHS 和 MINISTRY_PROTOCOL_ERROR_PATHS。
- EXEMPT_URLS 与 RequestValidationError 协议映射共同引用协议路径集合；平台 token 路径仍单独保留，语义清晰。
- 接口1两条路径缺字段/字段类型错误返回 HTTP 200、statusCode=400 固定协议体。

### Verification

- RED：平台状态协议路径 1 passed，接口1两条路径 2 failed。
- GREEN：三条协议路径与普通 REST 422 边界共 4 passed。
- 认证、安全启动、配置与路由完整测试：100 passed，3 warnings。
- Round 22 后最终树主测试：1822 passed，14 skipped，3 warnings。
- Ruff E9/F/I 与 git diff --check：PASS。

### Deferred / Rejected

- Deferred: R21-A-01 接口31恢复/对账提示 P3；R20-C-02 启动失败回收 P3。
- Rejected: 无。
- Escalated: 历史密钥轮换/历史清理沿用既有外部行动。

### Next Step

- Round 23 有新 P2，不满足 stop condition。复用固定 A/B/C 开展 Round 24 全树复审。

## Round 24 - 最终收敛复审

### Inputs

- Feature: zheng-protocol-interfaces-5-8-15-24-29-32 全仓补充审查。
- Services reviewed: vul/backend、vul/frontend。
- Diff range: f3c38871c8a740b231f0e09190d47a7ac6dc313c..working-tree。
- 固定 Reviewer A/B/C 读取 Round 23 后共享记忆并只读全树复审。

### Reviewer Findings

| Reviewer | P0 | P1 | P2 | P3 | 结论 |
| --- | ---: | ---: | ---: | ---: | --- |
| A | 0 | 0 | 0 | 0 | No findings requiring code changes |
| B | 0 | 0 | 0 | 0 | No findings requiring code changes |
| C | 0 | 0 | 0 | 0 | No findings requiring code changes |

### Main-Agent Adjudication

- 三位审查员均确认接口1两条路径和 15 条平台 token 路径组成完整协议错误映射范围。
- 15 条兼容入口仍保留 verify_platform_token；普通 REST 仍使用安全 HTTP 422。
- 本轮没有新增或未解决 P0/P1/P2，满足 stop condition。

### Code Changes

- 本轮复审未修改代码。

### Verification

- 最终树 Backend tests：1824 passed，14 skipped，3 warnings。
- 最终树 Backend app/tests：400 passed，3 warnings。
- Frontend production build：PASS，1918 modules transformed。
- Ruff E9/F/I 与 git diff --check：PASS。

### Deferred / Rejected

- Deferred: R21-A-01 接口31恢复/对账提示 P3；R20-C-02 启动失败回收 P3。
- Rejected: 无。
- Escalated: 历史密钥轮换/历史清理沿用既有外部行动。

### Next Step

- Stop: Round 24 无新增或未解决 P0/P1/P2，满足 review-loop stop condition。
