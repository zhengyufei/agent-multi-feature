# VUL Full Review Context

## 固定范围

- 分支：`codex/20260719/vul-full-review`。
- 主审：`vul/backend`、`vul/frontend`、SQL、配置与运行链路。
- 配套：`cheng-mock-suite`、`cheng-acceptance-tests` 仅在发现需要独立 oracle 或系统闭环时修改。
- 审查整个当前树，不以历史 feature diff、提交作者或部侧接口号为边界。

## 起点提交

| 工程 | 起点 |
| --- | --- |
| `vul` | `f3c38871c8a740b231f0e09190d47a7ac6dc313c` |
| `cheng-mock-suite` | `53ad48cdebd3a5af6b942b0af7e3cc6a61ba8827` |
| `cheng-acceptance-tests` | `dfbf13e75a4dc2bbd6a28fc078324b9c4291d04c` |
| 资料仓 | `693e941057ca4f618ee441620640c526faaf65b5` |

## 环境事实

- Python：`features/zheng-protocol-interfaces-5-8-15-24-29-32/.venv/Scripts/python.exe`；禁止使用裸 `python` 或裸 `pytest`。
- PostgreSQL：只使用 `127.0.0.1:5432` 和 `codex_*` 专用数据库；不得读取 ambient `DB_*` 或共享 `.env.dev`。
- 本轮 Backend PG 数据库：`codex_vul_full_review`。
- `run-feature-backend-pytest.ps1` 不负责创建数据库；首次运行前必须确认 `codex_vul_full_review` 已存在。PostgreSQL 18 在本机连接不存在的数据库时可能表现为 `WinError 64`，应先核对 `pg_database`，不要误判为产品代码或并发缺陷。
- 完整业务系统克隆库如需复用，必须是本机专用 `codex_zheng_full_system`，不得连接测试或生产库。
- Redis 本地容器端口为 `127.0.0.1:16379`，需要本地专用密码；错误的 `6379` 会制造认证/token 假失败。
- Frontend 使用仓库 `package-lock.json` 和 `npm ci`，验证命令为 `npm run build`。
- `.env.dev`、`.env.development`、`.env.production` 只读审查；本地覆盖不得提交。
- Windows 本地安全软件曾误删 Acceptance 测试文件。出现无 pytest 断言摘要的删除、隔离或 `Bad file descriptor` 时，先核对文件哈希和安全软件事件，不修改生产逻辑规避。
- Windows 长路径复制使用短盘符或 longpaths；不得为路径限制改变产品文件协议。

## 项目约束

- 新增/修改的 PostgreSQL `timestamp without time zone` 业务值保存 Asia/Shanghai 墙上时间。
- 使用 f-string；不新增 `%`/`.format()` 格式化或 `\uXXXX` 可读字符串；注释优先中文。
- 协议数字集中定义；普通数组索引和计数不做过度常量化。
- 完整业务报文可用于受控重放，但 Authorization、Cookie、accessToken、认证头和 SM2/SM4 密钥不得记录。
- 生产环境不得依赖代码默认秘密；缺失关键密钥或凭据必须失败关闭。

## 已知旧证据的使用边界

- 上一轮部侧接口 1-33 review 已收敛，只能作为相关模块的历史证据和环境记忆。
- 本轮若 reviewer 指向同一代码路径，仍需按当前全库上下文重新检查跨模块调用者。
- 不重复修复已证实不存在的问题；如新证据推翻旧裁定，必须在本轮记录中明确说明。

## Reviewer 固定职责

- Reviewer A：业务正确性、API 合同、前后端调用与页面状态。
- Reviewer B：事务、并发、持久化、状态机、异步、重试和外部依赖。
- Reviewer C：认证授权、密码安全、文件边界、运维、日志和测试真实性。
- 三名 reviewer 轮次间必须复用；主代理拥有环境、复现、裁定、修复和最终测试责任。

## Stop 条件

最新完整一轮无新增或未解决 P0/P1/P2。P3 必须记录和裁定，但不单独驱动下一轮。

## Round 3-5 持久事实

- 接口 8/14 页面保存数据必须经过协议 Pydantic 模型校验，未知字段禁止；协议校验错误由路由返回 HTTP 422，不得误报 404。
- 接口 33 分片目录和数据库查询均按 `orderID + fileID` 隔离；同一文件所有分片的 `fileTotalChunk`、`fileName`、`svcType` 必须一致；仅收到的持久化分片编号严格覆盖 `1..N` 才算完成。
- 扫描器异常先递归按敏感字段名清理结构化数据，再处理 URL、header 和编码文本；不得输出原始 traceback 中的凭据。
- 接口 14 扫描失败状态为 `4`。部侧成功接收失败结果只代表上报完成，回执处理只写 `report_time`，不得把失败业务状态改成完成。
- 数据库 COMMIT 抛出连接失效、连接重置或超时时，服务端可能已经提交。此类结果不确定异常不得立即删除本地文件或 OSS；保留对象供后续核对。普通确定性提交失败仍执行补偿。
- Round 5 修复后的聚焦验证：`169 passed, 2 warnings`；警告为既有 SQLModel/Pydantic 迁移提示。

## Round 1 安全修复持久事实

- 所有环境（包括 dev、test 和 TEST_MODE）必须显式提供至少 32 字节的 `JWT_SECRET_KEY`，否则配置构造和应用启动失败。
- pytest 通过 `backend/conftest.py` 显式注入测试专用 JWT 密钥，不再依赖共享 `.env.dev`。
- 默认配置按顺序加载 `.env.<APP_ENV>` 与被 Git 忽略的 `.env.<APP_ENV>.local`；显式 `ENV_FILE` 仍保持最高优先级。
- SSO 仅 `/api/sso/verify` 公开；`/api/sso/users` 和相似前缀不再因字符串前缀匹配绕过 JWT。
- SSO 使用现有 HMAC-SHA256 合同校验签名，并接受秒或毫秒时间戳；允许时差由 `SSO_SIGNATURE_MAX_AGE_SECONDS` 控制，默认 300 秒。
- SSO 日志只能记录状态和 user_id，不得记录门户 token、应用 JWT、完整用户对象、Authorization、Cookie、accessToken 或密码学密钥。
- 外部 P0：仓库历史中已经出现的数据库/Redis 凭据与 SM2 私钥必须由项目负责人轮换并按仓库管理策略清理历史；代码无法自动完成该动作。

## Round 1 安全第二批持久事实

- 检测工具的 `password`、`token` 是只写敏感字段；创建、列表、搜索、注册搜索、详情、更新、启停和选项响应均不得返回。
- 扫描器 HTTP 客户端默认校验 HTTPS 证书；私有 CA 使用 `SCANNER_CA_BUNDLE`，连接/读取超时分别使用 `SCANNER_CONNECT_TIMEOUT_SECONDS` 和 `SCANNER_READ_TIMEOUT_SECONDS`。
- `SWAGGER_ENABLED=false` 时不存在 OpenAPI JSON 路由；`/health` 匿名且只返回 `{"status":"ok"}`。
- 通用上传数量、单文件大小、总大小和流式块大小由 `UPLOAD_MAX_FILES`、`UPLOAD_MAX_FILE_BYTES`、`UPLOAD_MAX_TOTAL_BYTES`、`UPLOAD_STREAM_CHUNK_BYTES` 控制；`report_workorder` 继续叠加既有部侧更严格限制。
- RASA 的本地代码、资料和唯一历史提交只证明 `username/password` query 参数合同，没有厂商支持 body/header 的证据；不得猜测改协议。上线前需厂商接口版本文档或联调证据确认替代认证方式。
- 当前不存在扫描器凭据静态加密的版本化主密钥合同，也没有检测工具管理权限码；通用文件表没有统一 owner/business 关系。凭据静态加密、全局管理 RBAC、逐对象文件授权必须先完成迁移设计，不能用临时加密或猜测权限补丁代替。

## Round 6 持久事实

- 周期部侧任务不能沿用单次任务的完成语义。`executed_count` 在每次实际执行前递增；未到 `max_execution_count` 时保持可调度状态，最终轮次才结束并移除 job。
- 周期任务每一轮都必须拥有独立 outbound attempt 身份；任务回调幂等键包含执行轮次，因此 `ministry_outbound_attempt.order_id` 不能保持全局唯一，只建立查询索引。
- 接口 33 按 `orderID + fileID + chunkID` 判断分片身份。相同摘要重放为幂等成功，不同摘要为冲突；单分片和同文件全部持久化分片累计值都受容量限制。
- 接口 33 的文件与数据库记录采用唯一发布路径。确定性提交失败清理文件；连接失效、超时等提交结果不确定场景保留文件供后续核对，不能猜测回滚。
- 密码字典同步函数返回 `False` 时，接口 33 必须返回协议失败，不得报告解压/同步完成。
- OSS 删除先移入隔离区，再提交删除记录。提交结果不确定时保留隔离对象；只有确定性失败才恢复正式文件。
- 对外异常响应不得包含原始 Python/数据库异常文本；使用错误编号关联服务端日志。
- 前端验收页面不能用演示数据或本地成功提示替代真实闭环。统计 25/26/27、平台日志 31、测试数据 307 和任务/密码字典上报均已接入真实资源接口。
- 2026-07-19 曾误对全仓执行 Ruff 自动修复。已按误操作前已知改动白名单恢复 67 个越界文件；后续 Ruff 只允许对 `git status` 中改动/新增 Python 路径执行，默认先不带 `--fix`。

## Round 7 持久事实

- DetectionTask 接口14回调使用 `execution_record.id` 作为每轮不可复用身份；仅在没有执行记录上下文的兼容调用中回退到 `executed_count`。
- 周期任务的“本轮状态”和“整个周期终态”必须分离。非最终成功轮保存待执行状态，失败轮保留失败证据；两者都持久化 `next_run_at` 并可在启动时恢复。最终轮或停止任务清空下一运行时间。
- `task.next_run_at` 与 `detection_task.next_run_at` 是新增数据库列；部署时必须执行 `backend/sql/ops/vul_full_review_upgrade.sql`。
- 接口33口令字典最终分片、字典内容和任务关联由同一事务提交。相同摘要重放只有在所有分片 `unpack_status=completed` 时才能直接成功；failed/未处理状态必须重新进入后处理。
- `svcType=8` 缺少关联 Task 是可重试失败，不得落入普通成功。同步函数只 flush，接口33拥有最终 commit、取消和提交不确定性补偿边界。
- Axios 将 HTTP 202 视为成功响应；前端必须显式识别 DataResponse `code=202` 或资源 `status=uncertain`，不得显示“上报成功”。
- 统计资源只有 `draft/failed/rejected` 可编辑和普通上报；`uncertain` 只能走需要专门权限的 reconcile 合同。
- 接口31平台日志类型为协议值 1000..1090，前端集中定义于 `frontend/src/constants/ministryProtocol.js`。
- 宽泛内部异常使用错误编号关联安全日志。业务校验 4xx 仍可返回明确说明；数据库、文件、Redis/OSS 等内部异常不得把 `str(e)` 放入客户端响应或逐行导入结果。

## Round 8 持久事实（进行中）

- 工单、接口11/12任务、统计25/26/27和接口32只要存在 uncertain 终态，就必须在正式页面提供只裁决、不重发的人工对账入口；普通编辑和普通上报在该状态下禁用。
- 人工对账必须绑定已持久化的 stage、orderID、fileID、attemptToken、leaseToken 和 requestDigest，并记录 observedAt、source、statusCode、statusText 与 responseReference。
- 接口27的 `upload_file:12` 成功对账必须提供完整 `chunkResponses`，普通业务阶段不得被迫填写分片证据。
- Round 8 仍在处理调度枚举/重跑记录、产品漏洞和口令字典资源边界、环境文件忽略规则及全局异常边界，当前结论不是 PASS。

### Round 8 收敛后事实

- DetectionTask 调度合同以大写值为准并兼容历史小写；所有比较必须先归一化。手工 re-run 返回的执行记录 ID 必须是 scheduler 实际执行与取消的唯一记录。
- `detection_task_execution(task_id, execution_no)` 在模型、`vul.sql` 和升级脚本中唯一；升级脚本先保留 ID 地重编号历史重复项，再创建唯一索引。
- 产品漏洞附件和 Excel 不得整体读取到内存后再检查容量；所有文件先执行数量、单文件和累计容量预检，再流式进入 OSS/解析器。
- 接口33口令字典专用上限为 10MB、100万物理行、单行4096字节；分片合并和解析不得阻塞事件循环。
- `.env.dev` 与 `.env.dev.local` 必须被 Git 忽略，只有 `.env.example` 可提交。所有环境的未处理异常响应仅返回通用信息和错误编号。

## Round 9 新事实

- Round 8 的聚焦闭环和完整后端自动化均已通过，但全树人工复审仍发现新的 P1/P2，因此不能以 `2085 passed` 单独判定完成。
- 产品漏洞 Excel 流式重构后，失败测试必须 mock 实际调用的 `upload_file_from_stream`；旧 `upload_file` 替身不会触发失败分支。
- 统计 25/26/27 的人工对账必须绑定具体发送尝试和请求摘要，不能只依赖可复用的 `orderID`。
- 检测任务文件输入、口令字典解析及多工具执行必须同时满足容量、事件循环和并发边界。
- 正式菜单可访问的页面不得展示固定业务演示数据或无后端调用的假成功操作。

### Round 9 收敛后事实

- 统计人工对账 evidence 与具体发送尝试绑定；相同 `orderID` 的历史回执不能裁决后续尝试。
- 口令字典重复同步必须先切换引用再删除旧文件；解析和扫描器阻塞调用不在事件循环中展开，工具并发受 `SCANNER_MAX_CONCURRENT_TOOLS` 限制。
- 检测任务上传同时执行文件数量、单文件和累计容量限制；失败时清理所有本次暂存对象。
- rerun 终态写入以执行记录仍为 running 作为 fence；取消后旧协程不得恢复完成或准备回调。
- 异常日志对通用 password/secret 家族脱敏；局部 API 不能绕过全局安全边界返回内部异常原文。

## Round 10 新事实

- 任何 ACK 后后台工作必须有数据库驱动的恢复语义；裸 `asyncio.create_task()` 不能作为持久业务执行器。
- rerun 返回的 execution ID 在进程崩溃恢复后仍必须是实际执行 ID，不能由启动恢复另建记录。
- 合法协议上限不仅要避免阻塞事件循环，还必须控制 Python 容器的内存放大倍数。
- 正式可达页面没有后端合同就显示明确空态，不能用固定数据、本地修改或不存在的 URL 模拟完成。
- 非开发 SSO 密钥与令牌不能走明文 HTTP；文件下载必须是真流式；扫描报告不得进入标准输出。

### Round 10 收敛后事实

- 接口102请求快照、租约、重试和终态均持久化；新请求、重放与应用启动只负责唤醒数据库 worker，不直接承载业务执行。
- 启动恢复必须复用已持久化 running execution ID；同一任务多条 running 历史只保留最新一条，其余确定性取消。
- 部侧口令字典 `ministry_order_id` 在模型、新装 SQL 和升级 SQL 中唯一；后处理按 orderID 串行化，升级先迁移关联再删除重复项。
- 无后端合同的正式页面以不可操作空态呈现；只有已存在真实合同的安全评估创建和查询链路继续开放。
- 非 dev/test 门户 SSO 仅允许 HTTPS；本地文件下载不整文件读入内存；RASA 日志不包含完整报告。

## Round 11 新事实

- 本地 execution ID 的恢复不等于外部扫描恢复；每个本地执行与工具对应的远端任务 ID 必须在外部创建成功后立即独立持久化，重启后继续轮询。
- 周期执行的“领取轮次”和“结果已知轮次”不能共用一个计数提交点；崩溃恢复只能在结果已知后增加完成次数。
- worker 调用的业务服务不得自行 commit，业务数据和 worker 终态由最外层事务统一提交。
- 字典去重迁移必须同时迁移 Task 与 DetectionTask 两类关联，并处理淘汰字典文件的引用与孤儿边界。
- 所有局部异常日志同样受统一脱敏合同约束，不能因为全局异常处理器安全就直接记录原始 `str(exc)` 或 traceback。

### Round 11 收敛后事实

- 外部扫描创建检查点以任务来源、任务 ID、执行序号和工具 ID 唯一标识；创建远端任务后立即独立提交，应用重启后复用远端 ID，不能再次创建。
- 接口102业务同步只 `flush`，由 worker 在同一事务中提交业务数据和完成状态。
- Task 执行次数代表“结果已知轮次”，不代表“已领取轮次”；崩溃前不得提前增加。
- 字典去重迁移必须同时保全 Task 与 DetectionTask 关联；淘汰文件仅在无剩余引用时删除。
- 调度测试中的异步事件等待必须有短超时；测试替身必须显式接受生产入口新增的关键字参数，避免后台异常被无限等待掩盖。

## Round 12 新事实

- 外部扫描工具的普通返回值不代表成功；只有远端成功终态及所需报告都完成，父任务才能完成。创建、查询、远端失败、报告失败和历史 failed 检查点都必须进入失败路径。
- `APScheduler max_instances=1` 只在单进程有效。多实例部署必须使用数据库级 claim，并且 claim 事务不能在远端执行前提前提交。
- 扫描详情必须以实际工具返回结构为合同；XRAY 主机结果与漏洞结果字段不同，不能只按漏洞名称过滤。
- 持久化错误字段与 API 响应同样属于泄露面，不能只处理日志；应保存安全摘要和可关联错误 ID。

### Round 12 收敛后事实

- DetectionTask 的执行记录创建只能 flush，不能在数据库 claim 覆盖的远端执行窗口前 commit；否则多实例锁会提前释放。
- 接口32无时区租约按北京时间解释；活动租约禁用操作，过期租约必须有真实后端恢复入口，uncertain 状态必须开放对账。
- 扫描详情归一化需兼容主机结果和漏洞结果的多种 IP、服务与时间字段；分页参数必须与后端 `page` 合同一致。
- 安全摘要必须覆盖日志、数据库 `last_error/status_text`、阶段证据及 API 输出，并使用 errorID 保留排障关联能力。

## Round 13 收敛后事实

- 多实例排他不能依赖覆盖整个远端调用的数据库事务。调度器使用专用连接持有 PostgreSQL 会话级 advisory lock；业务会话可提交执行记录和处理中状态，使查询、取消及重跑在远端扫描期间保持可见和不阻塞。
- 会话级 advisory lock 必须在 `finally` 中由同一连接显式释放；取消期间释放动作使用 shield 并等待已启动的解锁任务完成。
- Task `executed_count` 表示结果已知轮次：远端明确失败终态同样属于结果已知，必须消费该轮执行号；传输不确定或进程崩溃仍不得提前消费。
- CONNECT_PROBE 的工具和资产组合必须去重，同时受总组合数和并发数限制，不能对任意笛卡尔积直接 `gather`。
- 执行失败摘要只向业务字段暴露操作名和 errorID；已脱敏的异常类型/信息进入结构化日志证据，原始异常不得写入持久字段或回调 outbox。
- 后端 `tests` 与 `app/tests` 必须作为两个 pytest 进程分别运行；单进程合并收集会触发已确认的数据库夹具互扰，不得把该夹具问题记为生产缺陷。

## Round 14 收敛后事实

- 周期轮次只有在该轮所有失败结果都明确为远端终态时才能消费；任一工具结果未知时必须保留原执行号及检查点继续恢复。
- 已落库的 failed 检查点与实时状态 3 是同一种明确失败语义；重启不能把它降级成普通未知异常。
- 最后一轮明确失败是最终失败，不是完成；必须清空下一时间并移除 job，后续入口不得覆盖失败状态。
- 长期 advisory-lock 连接前必须有进程级全局任务并发槽；槽数按数据库池容量保守限制，在申请锁之前排队，为业务事务保留连接。
- 当前项目没有工具端代理连通性探测合同。CONNECT_PROBE 的真实边界是平台后端到资产，每个资产只探测一次；UI、任务类型和结果字段都必须表达该边界，不能按工具伪造来源。
- 资源上限必须在迭代期间即时执行，到第 `limit+1` 个唯一对象就停止，不能先构造完整输入后再拒绝。

## Round 15 收敛后事实

- CONNECT_PROBE 的正式合同是平台后端到预警资产的单目标探测；创建、更新、关联加载、执行都必须拒绝空目标、普通资产、无效地址端口和超过上限的集合。
- 明确远端终态失败属于结果已知轮次，Task 与 DetectionTask 都消费执行号；只有未知失败保留原轮次和检查点。
- 取消一次性执行必须同时停用父任务并移除 job；取消周期执行只终止当前轮，父任务保持待执行并保留下一运行时间。
- 调度器允许并发后，操作状态必须返回完整运行任务集合；旧单任务字段仅用于兼容。
- 长期 advisory-lock 连接与业务事务至少需要两个数据库连接；池总容量小于 2 的配置不可启动。
- 补偿清理返回 `False` 不是成功，必须留下可关联 errorID 和可发现的无主文件证据；补偿异常同样受统一脱敏合同约束。

## Round 16 收敛后事实

- 资产数值 ID 只在资产类型命名空间内唯一；检测任务关联身份必须包含 `asset_type`。
- 人工重跑或取消会使 `execution_no` 出现空洞；周期完成次数只能基于 `executed_count + 1`，不能复制执行序号。
- 跨实例取消以持久化执行状态为准；进程内协程取消只是低延迟优化，远端轮询必须周期检查数据库 fence。
- 运维状态的 `running_tasks` 表示集群状态时必须从持久状态读取；进程内集合单独标记为 `instance_running_tasks`。
- 接口31的不确定传输不是普通失败。必须持久化并返回出站 attempt、阻止重复发送，并允许基于部侧权威证据人工对账。
- 真库测试统一使用专用 `codex_vul_full_review`，本机端口为 `54321`；异步测试环境变量使用 `postgresql+asyncpg://`。`app/tests` 必须显式覆盖 `DB_NAME`，不得落到 `dev_test_vul`。

## Round 17 收敛后事实

- 持久取消 fence 不仅要在轮询时检查，还必须在每个工具获得并发槽后、创建任何远端任务前检查；否则排队工具会在用户取消后新建外部扫描。
- 接口31的正式页面必须恢复已持久化 attempt：`draft`、可重试且确认未发送的 `failed` 可重试；过期 `reporting` 先转 `uncertain` 再人工对账。
- 接口31人工对账除成功/拒绝外，必须支持权威确认未发送：`outcome=failed` 且 `sent=false`，随后允许安全重试同一冻结快照。
- `.gitignore` 不会移除已经跟踪的秘密文件。当前树必须删除该文件并扫描确认；历史泄露密钥仍需外部轮换和批准的历史清理。
- `app/tests` 不再依赖 `.env.local`。秘密和数据库由运行环境注入，非敏感测试身份由夹具设置明确占位值。
- 前端不得把表单、口令字典或含请求配置/认证头的 Axios 错误对象写入浏览器控制台。

## Round 18 收敛后事实

- 接口31批量上报必须把出站 attempt 并发冲突映射为 HTTP 409，把需人工对账状态映射为 HTTP 202；正常业务竞争不得落入 HTTP 500。
- asyncio.CancelledError 属于 BaseException。使用 gather(return_exceptions=True) 后必须在普通 Exception 分类前显式传播取消结果。
- 厂商扫描器返回的任意错误文本不能直接进入异常、标准输出或日志；无法证明字段级脱敏完整时使用固定安全摘要。
- 前端 Axios 错误向页面传播前统一移除请求配置、认证头、请求体、查询参数和底层 request；页面仍可使用安全的 HTTP 状态与响应业务数据。
- SSO hash/query 对象不得写入浏览器控制台。
- Round 18 受影响测试 219 passed，前端构建 1918 modules transformed，Ruff 与 diff check 通过。

## Round 19 收敛后事实

- 接口31出站冲突和需对账异常必须携带实际持久化 attempt ID；唯一键竞争时查询活动资源占用者，不能返回空 ID 或新请求的临时身份。
- 平台日志页面必须同时消费 HTTP 202 正常响应体和 HTTP 409/202 异常 detail 中的结构化状态，并在提示后刷新持久化资源状态。
- 检测任务关联口令字典只向页面返回必要元数据；字典正文、文件位置及其他凭据材料不得通过任务详情扩散。
- 全局 422 校验响应只暴露 loc、msg、type；Pydantic errors() 的 input 与 ctx 不得原样返回客户端。
- Round 19 受影响测试 166 passed，前端构建 1918 modules transformed，Ruff 与 diff check 通过。
- 真实 PostgreSQL 测试必须使用合法协议值，并在 rollback 前保存标量 ID；这两类测试夹具问题不属于生产缺陷。

## Round 20 收敛后事实

- 全局 HTTPException 处理器对字典 detail 使用平铺响应；前端业务状态消费需兼容 `payload.detail ?? payload`，不能假设固定包装层。
- WorkOrder.status 是本地处置状态，WorkOrder.report_status 是部侧上报状态；列表响应、查询参数和页面展示必须始终保持两者独立。
- 工单上报状态当前包含 pending、file_uploaded、reporting、uncertain、success、rejected、failed；不能继续复用仅含 0/1 的旧枚举展示传输状态。
- OSS 临时下载的数据库查询与文件复制异常同样使用 `_log_safe_error()`，不得通过 logger.exception 泄露原始异常或 traceback。
- 不存在的专用测试数据库会产生收集后的 setup error；使用 runner 不会自动创建任意新数据库，必须选择已创建的 codex_vul_full_review。
- Round 20 受影响完整测试 340 passed，前端构建 1918 modules transformed，Ruff 与 diff check 通过。

## Round 21 收敛后事实

- 兼容部侧直连接口使用 Authorization 传平台 token，不能先经过门户 JWT 校验；仅精确协议路径跳过门户 JWT，路由依赖仍负责平台 token、签名与加密校验。
- 当前兼容直连路径共 15 条：系统/产品工单 3 条，以及 data_transfer 的策略、测试数据、设备注册/指令、三类统计、平台注册、事件、状态、日志和文件 12 条。
- 接口1 AuthException 使用固定 HTTP 200 协议响应，statusCode=401、statusText=认证失败；具体校验原因不得回显或写入日志。
- 接口31恢复/对账失败提示尚只读取包装 detail，属于不影响后端正确拒绝和数据安全的 P3，已记录延期。
- Round 21 认证相关完整测试 95 passed，Ruff 与 diff check 通过。

## Round 22 收敛后事实

- 15 条兼容直连路径由 MINISTRY_PLATFORM_TOKEN_PATHS 单一常量同时驱动门户 JWT 豁免和协议请求校验响应映射，避免两份路径清单漂移。
- AuthException 是 PlatformException 子类并保留更具体处理器；ValidationException、EncryptionException 及其他 PlatformException 使用固定 HTTP 200 协议错误体。
- 精确部侧路径的 Pydantic RequestValidationError 返回 statusCode=400 固定协议体；普通门户 REST 继续返回安全 422，不改变前端合同。
- 协议异常响应和日志不包含原始解密错误、认证原因或请求输入。
- Round 22 认证相关完整测试 98 passed，Ruff 与 diff check 通过。

## Round 23 收敛后事实

- MINISTRY_PROVISION_PATHS 包含接口1的 `/provisionOrder` 与 `/api/provisionOrder`；MINISTRY_PROTOCOL_ERROR_PATHS 组合接口1与 15 条平台 token 兼容路径。
- 协议 RequestValidationError 映射必须覆盖接口1模型校验阶段，保证同一接口在模型校验和业务认证阶段都返回 HTTP 200 协议错误体。
- JWT 豁免列表可以包含健康检查和文档路径，但协议错误映射只能使用明确协议路径集合，不能直接复用全部 EXEMPT_URLS。
- Round 23 认证相关完整测试 100 passed，Ruff 与 diff check 通过。

## Round 24 最终事实

- 固定 Reviewer A/B/C 对最终完整 diff 复审，均无新增或未解决 P0/P1/P2；review loop 在 Round 24 停止。
- 最终树 backend/tests 为 1824 passed、14 skipped；backend/app/tests 为 400 passed。
- 已裁决的两个 P3 和历史密钥外部行动继续保留在 EVIDENCE.md，不因 stop condition 被删除或视为已修复。
