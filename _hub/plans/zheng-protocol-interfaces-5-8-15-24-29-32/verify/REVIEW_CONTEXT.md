# Review Context - zheng-protocol-interfaces-5-8-15-24-29-32

本文件是固定三名 reviewer 与主 agent 的共享记忆。每轮 review 前必须重读；仅记录已验证事实、正式裁定和可复用环境约束。

## 当前追加范围

- 部侧接口：3/4、11/12、17/18/19/21/22、26/27。
- 三个工程：`vul`、`cheng-mock-suite`、`cheng-acceptance-tests`。
- Reviewer A 固定检查协议与需求；Reviewer B 固定检查事务、并发、幂等；Reviewer C 固定检查安全、运维、测试和证据。

## 测试环境事实

- Python：`features/zheng-protocol-interfaces-5-8-15-24-29-32/.venv/Scripts/python.exe`。
- Backend 工作目录：`features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend`。
- PostgreSQL：`127.0.0.1:54321`，用户/密码 `postgres/postgres`；测试只使用 `codex_*` 专用库。
- Backend 全量统一通过 `_hub/scripts/run-feature-backend-pytest.ps1` 启动，显式设置 `DB_*`、`CHENG_TEST_LOCAL_PG_DSN` 和 `SCHEDULER_ENABLED=false`。
- 旧 `tests/test_task_commands.py` 在收集阶段加载 `.env.dev`，即使测试被 skip 也可能污染 `DB_HOST`。不得依赖 ambient 环境变量。
- `.env.dev` 不作为本地修改交付；`backend/app/tests/.env.local` 最终恢复 `DB_NAME=dev_test_vul`。
- 系统 runner 使用动态 loopback 端口。停止前按命令行核对进程归属，不按端口粗暴杀进程。

## 已确认协议裁定

- `dataSubType=307`：接口19=`tstType=3`（`svcType=11+13`）；接口21=`tstType=5`（`svcType=12`）；接口22=`tstType=6`（`svcType=11+13+N*12`）。
- 接口3的 `procMethod` 由实际下发内容决定，不能按 subtype 写死。
- 接口19/21/22的 ACK 包含精确文件清单，因此 ACK 前的有界数据库查询和冻结制品属于协议闭环，不应误判为无关慢操作。
- 项目阶段要求记录完整外层报文、解密业务报文和响应，便于日志重放；仍禁止记录 Authorization、Cookie、accessToken、SM2/SM4 密钥和认证头。
- 不为兼容 `_hub/docs/order.txt` 修改生产协议代码；该文件只作为独立历史回放测试线。

## 已发生的测试基础设施问题

| 问题 | 根因 | 固化措施 |
| --- | --- | --- |
| PG 用例未进入断言 | 未设置 `CHENG_TEST_LOCAL_PG_DSN` | 统一 pytest 脚本显式设置 |
| 新 PG 测试拒绝专用库 | 测试把数据库名写死为旧名单 | 统一为 loopback + `codex_*` 规则 |
| SQL 安装测试误连 `192.168.1.201` | skip 用例在收集阶段加载 `.env.dev` 并污染 `DB_HOST` | 统一 pytest 脚本显式覆盖全部 `DB_*` |
| 当前接口系统矩阵统一返回状态码 7 | 测试把明文 `reqMsgCnt` 发给 `TEST_MODE=false` 的真实加密入口 | 系统矩阵统一通过 `AcceptanceProtocolCrypto` 加密请求并解密校验响应 |
| 当前接口真实加密 fixture 初始化失败 | runner 未提供验收侧密钥文件 | 复用新增接口 runner 的临时密钥环境构造，不再分别维护密钥配置 |
| 历史重放被临时密钥环境破坏 | 捕获密文只能由采集环境私钥解包 | 历史线显式使用 `.env.system.local` 的原环境密钥和固定 caller `000000`；不得与临时密钥线混用 |
| 清理阶段误报预留平台为数据库残留 | 快照差异检查早于本次预留平台删除 | 先恢复策略并删除预留平台，再执行数据库快照残留检查 |
| 接口3/4真实文件场景在 Windows 找不到合并文件 | 测试夹具文件名叠加深 worktree 路径后超过 Windows 路径限制 | 使用协议允许的短文件名 `work-order-request.json` / `work-order-result.json`；没有修改生产归档逻辑 |
| current/historical 默认环境被数据库 guard 拒绝 | runner 默认仍指向团队 `.env.dev.local`，其中数据库不是 `codex_*` | 两条 runner 默认统一为 `.env.system.local`，并保留 loopback + `codex_*` guard |
| managed runner 清理可能在子进程未停时继续删库/目录 | stop 异常后 finally 无条件继续清理 | 尝试停止所有子进程；任一停止失败即保留数据库和目录并返回错误，供人工取证 |

- Mock 仓未修改的 `tools/send_case.py`、`tools/verify_protocol_ministry_platform.py` 存在既有 E402；Round 26 已裁定为基线问题。当前 feature lint 使用实际改动文件，reviewer 不得把这三条重复计为本次问题。
- Backend `app/schemas/miit/base.py` 的历史协议字段描述存在既有 E501；本 feature 只增加验证器和整理 import，未改这些超长描述。Ruff 对当前变更使用 `--ignore E501`，不要为 lint 扩大协议描述改动。

这些属于环境或测试基础设施问题，不计为生产业务缺陷。Reviewer 必须区分三类问题，并只在存在代码证据时提升为业务 P0-P3。

## 最新验证基线（Round 49 final）

- Backend：`1811 passed, 14 skipped, 29 warnings in 479.14s`。
- Mock：`373 passed in 34.97s`。
- Acceptance：`345 passed, 49 skipped in 14.27s`。
- 追加/原接口系统矩阵：`90/22 passed`。
- 历史解析/系统重放：`7/14 passed`。
- 最终证据目录：additional `final-20260717-r14`、current `final-20260717-r16`、historical `parse-final-20260717-r7` / `final-20260717-r7`。
- `codex_zheng_backend_test` 和 `codex_zheng_system_test` 是长期复跑专用库，保留数据库本身；runner 已清理本轮拥有的业务行，不删除共享 `dev_test_vul`。
- Gate：`PASS`；feature phase：`ready`。精确命令、run ID 和证据链接见 [EVIDENCE.md](EVIDENCE.md)。

## Round 29 裁定记忆

- 已修复：`pwDictRange`真实过滤、`TimePerd`域、接口3 fixture、文件完成态单调、导出/统计快照、流式分片上传、专用数据库 guard、outbox 路径和 worker 运维说明。
- 已拒绝：改变接口19/21/22服务矩阵、把接口3 `procMethod`按 subtype 写死、取消 ACK 前精确文件规划、对业务重放正文做通用脱敏。
- Reviewer 不得仅凭旧行号重复以上结论；重新提出时必须指出当前代码或协议原文中的新证据。

## Round 30 待修复事实

- 接口3/4条件文件需形成“文件先行、同19位序列、业务报文带清单、落库可追踪”的事务闭环。
- `pwDictID`协议范围为 `0..65535`；接口21/22必须在成功 ACK 前完成 Base64/DSL 白名单校验。
- 文件接收最终合并需要 PostgreSQL 级跨进程单飞，不能只依赖进程内 `asyncio.Lock`。
- 接口27 update 必须在首条 SQL 前设置 `REPEATABLE READ`；异步清理不能在事件循环线程等待同步文件锁。
- current/historical runner 必须自行管理与 probe 同一 env/DB 的 backend，并复用 loopback `codex_*` guard、排他锁和 finally 清理。
- 最终报告必须使用安全 runner 生成 run ID、隔离信息、命令、退出码和数据库所有权证据。

## Round 31 已验证事实

- 接口19查询只在 `tstType=5/6` 需要并校验 `vulInfoRange`；接口19对应的 `tstType=3` 只要求 `procTime`。此前统一读取范围字段是生产缺陷，现已有无范围成功回归测试。
- 接口21/22测试 fixture 必须提供可解码且符合 DSL 白名单的 `vulInfoRange`；Base64 编码任意明文不构成合法协议样例。
- 当前接口系统矩阵和新增接口系统矩阵使用临时协议密钥；历史日志重放使用采集环境协议密钥。共享 runner 只共享进程、数据库隔离、超时和清理机制，不共享密钥 profile。
- 三名固定 reviewer 的 agent ID 保持不变；后续轮次必须通过 `send_input` 复用，不得重新 spawn。

## Round 31 修复裁定

- 接口3/4 acceptance 现覆盖真实条件文件闭环：业务先到被拒绝、同序列文件到达、业务重试成功、前端编辑、接口4文件先行、重复上报不新增发送。
- Mock DSL oracle 已改为完整 token + 递归下降解析，要求整段消费，支持括号、AND/OR、比较、BETWEEN/IN/LIKE/IS NULL，并与生产字段白名单一致。
- `FileService` 即使数据库 advisory-lock context 的 `__aexit__` 抛错，也通过嵌套 finally 释放本地锁。
- 接口4文件已发送后，`business_failed/rejected` 状态不得继续编辑会进入冻结快照的业务字段，避免“页面保存成功但重试仍发送旧值”。
- historical runner 的运行身份只记录 `captured` profile、原始日志 SHA-256、caller 和公钥指纹，不记录私钥或认证秘密。
- 统计归档默认总配额为 10 GiB；交付文档必须说明阈值、失败行为、pending 标记、数据库引用检查和安全清理/扩容步骤。
- 系统测试失败必须先区分生产、测试夹具和环境。Windows 长路径导致测试文件打不开时，先缩短合法测试文件名，不得据此增加生产兼容分支。

## Round 32 修复事实

- 接口4文件型工单在业务阶段人工对账后，顶层 `report_status` 与
  `file_data.ministry_upload.status` 同步进入终态：成功为 `completed`，拒绝为
  `business_rejected`；嵌套状态同时保存对账证据和更新时间，且不覆盖文件身份、
  请求摘要和冻结报文。
- 接口3 Mock oracle 已与生产范围校验对齐：`vulInfoRange` 必须恰有
  `vulKeys`、`assetInfoRange`、`vulInfoStat` 三个顶层组，组间只允许 `AND`；
  `pwDictRange` 支持协议 `None` 哨兵及三个 `pwDictID` 字段别名，实值必须为
  `0..65535` 十进制数；启用口令范围时 `vulKeys` 必须精确为 `IS NULL`。
- 接口3/4交付契约已修正：请求 subtype 为 `31..34`，回传映射为
  `31->41`、`32->42`、`33->43`、`34->44`；前端 PUT 示例使用有效
  `handle_result=1`，并完整列出接口4文件字段、允许的 `svcType` 与详情返回字段。
- PG 隔离 schema 若调用 `get_work_order`，必须同时创建
  `work_order_product_vul` 和 `work_order_sys_vul` 两张关联表；缺表属于测试夹具
  问题，不得误报为生产查询缺陷。
- Round 32 修复后验证：接口4对账单测 `2 passed`；接口4 PG 持久化与详情
  序列化 `2 passed`；后端工单整组 `194 passed`；接口3 Mock 新增边界
  `11 passed`；Mock 全量 `344 passed`；文档 PUT JSON 已由
  `WorkOrderUpdate.model_validate` 实际解析；相关 Ruff 和 `git diff --check` 通过。

## Round 33 修复事实

- 接口11/12上报租约与任务软删除现在共用任务行锁；有效租约期间并发删除返回冲突，
  不再产生“文件/业务仍在发送但任务已删除”的竞态。
- 统计归档锁改为操作系统文件锁；锁文件修改时间不再作为抢锁依据，活跃进程即使持锁
  超过五分钟也不会被另一进程窃取。Windows 使用 `msvcrt.locking`，POSIX 使用
  `fcntl.flock`，进程退出由操作系统释放。
- 历史日志 parse runner 的 `--total-timeout` 已传给 pytest 子进程；超时统一返回 124，
  不再仅约束 system 模式。
- 接口3 Mock oracle 进一步拒绝生产同样拒绝的值：比较运算不得使用裸 `NULL`，数值字段
  必须使用十进制 token，不能用字符串伪装；合法字符串字段仍允许字符串值。
- 工单对账文档区分 `file` 和 `business` 阶段：文件阶段必须提交 `fileID` 和
  `0-0-<同序列>`，业务阶段禁止 `fileID` 并使用 `1-41..44-<同序列>`。三份请求示例已由
  `WorkOrderReportReconcileRequest.model_validate` 实际解析。
- additional system runner 写入不含密钥和认证信息的 `run-identity.json`；记录 run ID、
  suite、动态 loopback URL、专用数据库、环境文件、ownership 文件和隔离说明。
- 系统矩阵从同一场景的多条 mock 记录取证时，必须按 `orderID + orderSubType` 精确选择，
  不能取第一条 `/receive`；否则会把前置失败或其他阶段误认成最终业务上报。

## 最新验证基线（Round 33 修复后）

- Backend：`1250 passed, 14 skipped, 5 warnings in 137.93s`；PG 用例通过统一脚本显式
  使用 `codex_zheng_backend_test` 与 `CHENG_TEST_LOCAL_PG_DSN`。
- Mock：`348 passed in 29.14s`。
- Acceptance 默认矩阵：`300 passed, 47 skipped in 6.04s`；skip 仍是显式
  integration/PG gate，已由 managed system runner 覆盖。
- 新增接口真实系统矩阵：`88 passed in 172.77s`，run
  `20260716_143922_30576_533976300`，数据库 `codex_zheng_system_test`；
  `run-identity.json` 已落盘且无密钥。
- 历史日志 parse：`7 passed in 2.28s`，总超时保护生效。
- 三仓 changed-file Ruff 通过；后端历史协议描述的 E501 不属于本 feature 新增行；
  `.env.dev` 无差异。

## Round 34 修复与验证事实

- 接口6 `vulIdLst.idLst` 按协议为字符串数组，不允许 `{vulID: ...}` 对象；`vulNum` 必须等于数组长度。
- 接口6 `dstVulStat`、`sucVulNum` 均为固定 11 槽。`dstVulStat[i]` 只能为 `i` 或 `-1`；计数槽必须为 `-1` 或非负数。前端 PUT 与出站模型执行同一规则。
- 接口4前端不再提交服务器 `localPath`。先用 `/api/upload?business_type=report_workorder&business_id=<work_order_id>` 上传，再在 `file_data` 中提交 `ossFileId`；后端校验业务类型、工单归属、文件名、大小、存储根和符号链接。
- 接口11/12已有 `fileID` 且文件已发送的任务不可软删除；接口27同步归档构建不再占用事件循环线程。
- 测试数据 FAILED 工件保留用于审计和重试；只有 COMPLETED 工件进入自动清理。历史已清理的 FAILED 记录重试时 fail-closed，不静默生成当前数据。
- 大文件分片使用关闭后的命名临时文件，兼容 Windows 文件独占，并在 finally 中删除。

## 最新验证基线（Round 34 修复后）

- Backend: `1276 passed, 14 skipped, 5 warnings in 134.15s`。
- Mock: `350 passed in 32.35s`。
- Acceptance default: `304 passed, 49 skipped in 5.41s`。
- Additional system: `90 passed in 166.29s`, run `20260716_175124_13648_001302800`。
- Current-feature system: `22 passed`, run `20260716_183801_28264_534526900`。
- Historical parse: `7 passed in 1.40s`。
- Historical system: `14 passed`, run `20260716_183922_31780_006782700`。
- 两条 managed system runner 均使用 loopback `127.0.0.1:54321/codex_zheng_system_test`，运行身份和所有权证据已落盘。

## Round 35 修复与裁定事实

- 接口6回传必须显式提供 `prcVulNum/dstVulStat/sucVulNum/tktResult`。接口5原始目标状态保存在 `target_status.productVulStatus`，旧记录从 `dispatch_params/original_payload` 回读；`tktResult` 必须按到达原目标状态的数量判定全部失败、部分成功或全部成功。
- 协议解释章节定义产品状态 0..10 固定槽，接口6原文示例也跨多个状态；不得在没有新原文证据时按 subtype 臆造更窄的状态集合。
- 接口4/6、11/12、26/27的网络阶段使用公共 heartbeat。心跳必须从当前 `AsyncSession.bind` 派生独立会话，不能使用全局 session factory，否则会绕过测试 schema 或调用会话事务；token、状态、stage、未过期 lease 共同 fencing。
- 接口4 OSS 物化属于确定的发送前阶段；失败必须落 `sent=false/retryable=true/file_failed` 并释放租约，不得等待过期后转 uncertain。
- 接口24 `registerReqParams.reqAct` 必填且只能为 0/1。不得为历史日志样本恢复缺省动作。
- `business_type=report_workorder` 的 `/api/upload` 在 OSS 写入前统一校验文件数、单文件大小和总大小，使用流式 spool；归档业务名拒绝空、`.`、`..`、路径分隔符、冒号和控制字符。
- 普通上报的独立 RBAC 权限码属于待产品/SSO 定义的跨模块权限契约。当前保持项目既有全局 JWT 边界；人工对账继续使用专门权限。Reviewer 不得建议复用对账权限或凭空发明权限码，除非出现已配置权限证据。

## Round 35 验证基线

- Backend 相关业务组：`714 passed, 6 skipped`；接口4 100ms 短租约真实 PG 并发 `1 passed`。
- Backend 最近全量：`1686 passed, 14 skipped, 2 failed`；两项失败已确认并修正为旧配置测试夹具使用不存在文件，相关聚焦 `3 passed`。Round 36 后必须重跑最终全量。
- Mock：`362 passed in 43.67s`。
- Acceptance：`316 passed, 49 skipped in 3.68s`。

## Round 36 修复与裁定事实

- 接口6统一入口和 `/api/prodVulOrder/response` 兼容入口均使用
  `ProductVulVerifyWorkOrderReplyRequest`；角色、处置人、部门、`prcVulNum`、固定11槽、
  `tktResult` 不再被旧宽松模型静默丢弃。服务修改工单前必须校验接口5原始目标状态，
  校验失败返回参数错误且不完成工单。
- 产品工单目标状态恢复与结果一致性已集中到
  `integrations/ministry_conn/protocol/work_orders.py`，页面上报和部侧回调共用同一协议语义。
- `OutboundLeaseLostError` 区分初始续租失败和操作开始后的心跳丢失：前者为
  `failed/sent=false/retryable=true`，后者为
  `uncertain/sent=true/retryable=false`，必须人工对账后才能再次上报。
- 归档创建、文件哈希、分片复制、SM4文件加密、OSS流复制和POC快照已移到工作线程；
  心跳在文件准备和网络阶段都能获得事件循环调度。
- 短租约真实PG测试使用500ms租约、50ms心跳并阻塞文件阶段700ms；断言至少3次续租、
  第二会话仍为busy。100ms小于Windows本地PG阶段提交抖动，不作为稳定验收阈值。
- 去年接口24历史样本缺少当前协议必填 `reqAct`，历史系统线应预期
  `statusCode=6 / missing registerReqParams.reqAct`；不得修改生产代码兼容该样本。
- Backend正式 feature 全量为 `tests/`。遗留 `app/tests` 使用另一套session级数据库夹具，
  不与 `tests/` 合并到同一pytest进程；本feature触及的OSS app用例单独使用专用DB验证。
- 本地测试Redis为 `127.0.0.1:6379`。统一脚本必须覆盖远端 `.env.dev` Redis地址，
  同时保留导入校验用例依赖的本地缓存，不得指向不可用端口。

## Round 36 修复后验证基线

- Backend正式全量：`1317 passed, 14 skipped, 5 warnings in 141.86s`。
- Mock全量：`362 passed in 32.37s`。
- Acceptance默认全量：`316 passed, 49 skipped in 9.38s`；显式PG/integration门由managed runner覆盖。
- 当前feature系统矩阵：`22 passed in 14.70s`，run
  `round37-final-current-20260716/20260716_215406_20252_332168800`。
- 追加接口系统矩阵：`90 passed in 251.47s`，run
  `round37-final-additional-20260716/20260716_215549_2616_034151000`。
- 历史解析：`7 passed in 2.57s`；历史系统重放：`14 passed in 17.00s`，run
  `round37-final-historical-system-20260716/20260716_220154_5496_091863000`。
- 本轮触及的OSS app测试、缓存导入测试和短租约PG测试均已独立通过；新增/修改Python文件
  Ruff通过，三仓 `git diff --check` 通过。

## Round 37 修复与裁定事实

- 接口5/6兼容直连入口与统一入口现在共享严格协议语义。`product_work_order_route_validation_error`
  要求外层 `orderID`、内层 `orderType/orderSubType` 完全一致，并限定请求11/12、回传21/22；
  错配在任何查询或写入前返回参数错误。
- 接口6唯一公共模型为 `ProductVulVerifyWorkOrderReplyRequest`。路由、角色、数量、结果码、
  固定槽和 `vulNum` 拒绝数字字符串与布尔值；兼容直连解析失败也返回加密参数错误ACK，
  不再抛通用500。旧宽松 `ProdVulWorkOrderResponse/VulTktRspParams` 已删除并停止导出。
- 公共出站心跳和测试数据worker在父任务取消时都取消并等待业务/心跳子任务；心跳失租为主异常，
  业务清理异常只追加到 `cleanupError`，不会把 `uncertain/sent=true/retryable=false` 覆盖成可重试失败。
- `client2._run_file_thread` 在传播取消前等待 tar/hash/copy/SM4 文件线程结束，避免Windows仍持有文件时清理；
  接口27网关层归档摘要也进入工作线程。
- 接口4及公共归档发送器按 Unicode NFC + casefold 比较归档成员名，拒绝跨平台等价的重复名称。
- 流式OSS上传先写同目录 `.part`，完成后原子替换；复制或元数据失败会清理临时/最终文件。
  `_save_file_info` 在commit前flush取得ID，不再在commit后refresh制造“已提交但返回失败”的歧义。
- `proposal.md`、`tasks.md`、`contract.md` 已与 feature.yaml 对齐完整接口范围；接口6 contract列出全部必填字段和严格类型。

## Round 37 修复后最终运行基线

- Backend正式全量：`1340 passed, 14 skipped, 5 warnings in 144.95s`。
- Mock全量：`362 passed in 33.98s`。
- Acceptance默认全量：`325 passed, 49 skipped in 10.13s`。
- 当前feature系统矩阵：`22 passed in 10.99s`，run
  `round38-final-current-20260716/20260716_230054_34528_925460400`。
- 追加接口系统矩阵：`90 passed in 221.09s`，run
  `round38-final-additional-20260716/20260716_230307_29280_498724700`。
- 历史解析：`7 passed in 2.18s`，run `parse_20260716_230054_9316`；历史系统重放：
  `14 passed in 9.54s`，run `20260716_230916_26256_829347300`。
- 相关模块扩大回归：`836 passed, 6 skipped`；OSS遗留会话用例在独立
  `codex_zheng_app_oss_test` 数据库中 `1 passed`。Python Ruff（既有E501除外）、三仓feature-base
  `git diff --check`、交付Markdown本地链接检查均通过。
## Round 38/39 durable facts

- 租约心跳异常优先级：只要心跳确认失租，`OutboundLeaseLostError` 为主异常，业务清理错误仅写 `cleanupError`。
- OSS 稳定 key 不得覆盖不同内容；同内容重试复用既有元数据。清理只删除当前 attempt 明确拥有的最终文件。
- 公共文件上报在 OSS 元数据返回 `None` 时属于发送前失败，禁止进入加密和网络分片。
- 接口32文件准备、文件发送和 metadata 发送均使用公共租约心跳；状态释放必须用显式 token CAS，不能依赖 Core UPDATE 后 ORM history 自动识别。
- 接口6 `srcTktProcer/srcTktProcerDept` 必填且不得为空白；`tktInfo` 仍为可选。
- 可移植归档名统一拒绝控制字符、`<>:"/\\|?*`、尾随点/空格和 Windows 保留设备名。
- 文件工作线程在传播取消前必须等待线程结束；线程可能生成临时路径时，取消路径必须接收结果并清理。
- 固定历史时钟的 CAS/失租测试可关闭公共 heartbeat，以隔离其原本验证的赢家持久化语义；真实 heartbeat 由独立测试和 managed system matrix 覆盖。
- PowerShell 外层超时可能遗留 pytest 子进程。重跑前按完整 feature 命令行核对并仅清理本 feature 遗留进程，避免专用 PG 锁造成假挂起。
- Round39 修复后基线：相关 Backend `873 passed, 6 skipped`；接口32 app/PG `60 passed`；Mock 定向 `5 passed`；Acceptance 契约 `99 passed, 1 skipped`。

## Round 40 durable facts

- OSS 同 key 写入采用硬链接原子发布；PostgreSQL 元数据保存按 `file_key` 稳定哈希获取 transaction advisory lock。同内容重试复用元数据，不同内容拒绝覆盖。
- 失败或取消路径删除最终文件前必须确认当前 key 没有已提交元数据；元数据查询失败时保留文件，避免删除并发请求的有效证据。
- 接口32页面上传使用有界 `SpooledTemporaryFile` 和分块读取；单文件超限返回 413；文件名使用协议模块统一规则。
- 工单操作人和部门若提供则必须为非空白字符串；生产、Mock、Acceptance 对接口6保持一致。
- 前端业务 API 已新增 7 个：工单列表/详情/保存/上报 4 个，任务上报 1 个，平台日志列表/批量上报 2 个。旧文档中“URL 缺失”结论已作废。
- Round 40 P3：逐行 JSON 编码事件循环占用、Windows 上标保留名和注册表文档不阻塞 P0-P2 收敛；无新证据不得反复升级。
- Round 40 聚焦验证：OSS `4 passed`、上传 API `36 passed`、工单 `231 passed`、Mock `6 passed`、Acceptance `110 passed, 1 integration skipped`、Ruff 通过。

## Round 41 durable facts

- OSS 清理与元数据保存必须使用同一个 `file_key` advisory transaction lock。清理先拿锁、删除后，后续保存会因实体缺失失败；保存先拿锁、提交后，后续清理会看到元数据并保留实体。
- 元数据存在但实体缺失属于损坏状态，历史表无内容摘要，禁止自动绑定新内容；并发正常完成场景必须重新检查实体并按字节内容复用。
- 接口32 OSS key 不得嵌入用户原文件名，使用日期目录加 UUID；原文件名仅作为元数据，最长255字符。
- 接口32 OSS 成功但 `ReportFileRecord` 未持久化时执行补偿删除；若提交结果无法确认则优先保留，不误删可能已关联的文件。
- 接口32上报顺序为文件分片成功后发送306元数据，不得在交付文档写成元数据先行。
- App 测试夹具可能复用单连接，不能用于真正并发数据库断言。真实并发用例必须从 `CHENG_TEST_LOCAL_PG_DSN` 创建独立 engine/pool；这属于测试隔离要求，不是生产连接限制。
- Backend 全量必须明确传 `app/tests` 和 `tests`，不能传 `.`，否则会把二进制 `test_sk.txt` 当 doctest 收集。
- Round41 最终证据：Backend `1765 passed, 14 skipped`；Mock `371 passed`；Acceptance `343 passed, 49 skipped`；追加系统 `90 passed`（run `20260717_025223_13628_740739100`）；原接口系统 `22 passed`（run `20260717_025654_3248_075627000`）；历史 parse/system `7/14 passed`。
- 最新交付证据目录为 additional/current `final-20260717-r9`、historical `parse-final-20260717-r6`/`final-20260717-r6`；`EVIDENCE.md` 状态为 `ROUND_42_REVIEW_PENDING`。

## Round 42 durable facts

- 接口32上报前必须对所有 `svcType` 的本地/历史 `ReportFileRecord` 执行统一协议校验；不能只校验 `svcType=99`。非法记录返回422、状态为 `invalid_local_state`，不得调用部侧网络。
- OSS删除使用同 key PostgreSQL advisory transaction lock；实体先原子移动到隔离路径，元数据提交失败或任务取消时恢复，提交成功后才删除隔离文件。工作线程操作必须等待结束后再传播取消。
- 接口32单文件上限为100 MiB，超限返回413；原文件名最长255字符，OSS key不嵌入原文件名。
- 事件门闩类并发测试必须使用有界等待。Round42旧夹具的 `.txt` 文件遗漏 `data_type="txt"`，表现为首请求422后等待事件；这属于测试数据未同步，不是生产死锁。
- 强杀超时pytest可能留下子进程和 PostgreSQL idle transaction；重跑前检查精确pytest进程，并使用新建独立 `codex_*` 数据库。不要把这种环境锁污染判为生产缺陷。
- Round42最终证据：Backend `1771 passed, 14 skipped`；Mock `371 passed`；Acceptance `343 passed, 49 skipped`；追加/原接口系统 `90/22 passed`；历史解析/系统 `7/14 passed`。
- 最新交付证据目录为 additional/current `final-20260717-r10`、historical `parse-final-20260717-r7`/`final-20260717-r7`；`EVIDENCE.md` 状态为 `ROUND_43_REVIEW_PENDING`。

## Round 43 durable facts

- `PlatformRole.super_admin=0` 是合法协议值。接口6反向映射角色时不得使用真值回退；仅当数据库值为 `None` 时才使用 `PlatformRole.security_audit_admin` 兼容默认值。
- 接口6页面保存/上报要求 `prc_vul_num`，并要求 `dst_vul_stat`/`suc_vul_num` 各为状态码0..10对应的固定11槽数组；未使用槽填 `-1`，目标槽必须与接口5原始目标状态一致。
- 测试数据worker同时出现业务异常和真实 `LeaseLostError` 时，失租必须作为主异常；业务异常保存在失租 evidence 的 `cleanupError`。`run_once` 捕获失租后不得调用 `_mark_failed` 或 `_release_retryable`。
- 接口32删除冲突和本地协议校验使用 FastAPI `{"detail":"..."}`；上游拒绝等业务响应使用 `DataResponse`。前端必须按HTTP状态和实际响应结构共同判断，并读取完整上报状态/回执/租约字段。
- Round43最终证据：Backend `1772 passed, 14 skipped`；Mock `371 passed`；Acceptance `343 passed, 49 skipped`；追加/原接口系统 `90/22 passed`；历史解析/系统仍为 `7/14 passed`。
- 最新交付证据目录为 additional/current `final-20260717-r11`、historical `parse-final-20260717-r7`/`final-20260717-r7`；`EVIDENCE.md` 状态为 `ROUND_44_REVIEW_PENDING`。

## Round 44 durable facts

- 接口6保存边界与出站协议一致：`prc_vul_num <= 9999`，最多99个唯一 `product_vul_ids`。历史越界记录在页面上报时返回结构化HTTP 422，不得成为500。
- 接口32上传在 `db.flush()` 后提交；session为 `expire_on_commit=False`，提交成功后直接序列化内存对象，不执行可能把已提交成功响应成失败的 `refresh()`。
- heartbeat先失租和双方同时结束两个分支都必须把非取消型业务清理异常附加到 `LeaseLostError.evidence.cleanupError`；失租日志必须包含exception evidence，数据库终态仍不得写入。
- 顶层交付范围为 `3-8、11-12、15、17-19、21-22、24、26-27、29-32`；16/20/23/25/28/33只是共享入口重构回归，399为负向用例。
- Round44最终证据：Backend `1778 passed, 14 skipped`；Mock `371 passed`；Acceptance `343 passed, 49 skipped`；追加/原接口系统 `90/22 passed`；历史解析/系统 `7/14 passed`。
- 最新交付证据目录为 additional/current `final-20260717-r12`、historical `parse-final-20260717-r7`/`final-20260717-r7`；`EVIDENCE.md` 状态为 `ROUND_45_REVIEW_PENDING`。

## Round 45 durable facts

- 接口4所有四位计数字段允许 `-1` 占位或 `0..9999`；页面保存、协议模型和固定槽验证必须一致拒绝10000。
- 接口32对账的CAS更新使用 `synchronize_session=False` 时，提交后必须同步已加载 identity-map 对象；在 `expire_on_commit=False` 会话中直接 `db.get()` 不会自动刷新，不能返回旧的 `report_status`/`report_time`。
- 接口32CAS后的四类响应均有回归断言：文件成功、元数据成功、文件拒绝、元数据拒绝。
- 真实PG短租约并发夹具在全量负载下不得短于测试自身等待窗口；测试租约2秒，心跳50毫秒，生产租约仍为15分钟。
- Round45最终证据：Backend `1788 passed, 14 skipped`；Mock `371 passed`；Acceptance `343 passed, 49 skipped`；追加/原接口系统 `90/22 passed`；历史解析/系统仍为 `7/14 passed`。
- 最新交付证据目录为 additional/current `final-20260717-r13`、historical `parse-final-20260717-r7`/`final-20260717-r7`；`EVIDENCE.md` 状态为 `ROUND_46_REVIEW_PENDING`。

## Round 46 durable facts

- 接口4页面与协议模型对协议整数、枚举和整数列表执行strict pre-validation：拒绝bool、数字字符串和浮点数；合法整数和IntEnum保持可用。
- 工单、任务和接口32的对账CAS提交后统一用 `set_committed_value()` 同步identity map。普通 `setattr()` 会留下dirty对象，并可能在FastAPI依赖退出的二次commit绕过CAS。
- 接口8与接口11/12共用 `_run_network_stage()`，业务发送期间持续续租；不能再退回直接调用 `upload()`。
- PG单飞测试的核心不变量是文件/业务网络各一次；并发调用者可以收到active lease busy，也可以在赢家完成后收到幂等成功。
- Mock `file_failed` 的route arm只消费一次，但文件传输失败终态会保留到显式reset。接口22三成员导出叠加1/2/4/8秒退避，Acceptance等待最终失败状态使用60秒；生产worker不因测试改动。
- Round46最终证据：Backend `1811 passed, 14 skipped`；Mock `371 passed`；Acceptance `343 passed, 49 skipped`；追加/原接口系统 `90/22 passed`；历史解析/系统仍为 `7/14 passed`。
- 最新交付证据目录为 additional/current `final-20260717-r14`、historical `parse-final-20260717-r7`/`final-20260717-r7`；`EVIDENCE.md` 状态为 `ROUND_47_REVIEW_PENDING`。

## Round 47 durable facts

- 接口6 `sucVulNum` 固定11槽，每槽只能为 `-1..9999`。生产、Mock、Acceptance Oracle和前端文档必须保持同一边界；9999接受，10000拒绝。
- Round47只修改Mock、Acceptance与文档，未修改生产后端；因此Backend与追加接口系统证据沿用Round46 fresh结果。
- Round47最终证据：Backend `1811 passed, 14 skipped`；Mock `373 passed`；Acceptance `345 passed, 49 skipped`；追加/原接口系统 `90/22 passed`；历史解析/系统仍为 `7/14 passed`。
- 最新交付证据目录为 additional `final-20260717-r14`、current `final-20260717-r15`、historical `parse-final-20260717-r7`/`final-20260717-r7`；`EVIDENCE.md` 状态为 `ROUND_48_REVIEW_PENDING`。

## Round 48 durable facts

- 协议字段的单值边界用例也必须满足跨字段业务关联规则。接口6的9999合法样例必须同时设置 `prcVulNum=9999`、原目标状态槽和对应成功数9999，并保持全部成功结果。
- Round48只修正Mock/Acceptance测试数据，生产后端未改；生产关联函数已对该样例实测返回 `None`。
- Round48最终证据：Backend `1811 passed, 14 skipped`；Mock `373 passed`；Acceptance `345 passed, 49 skipped`；追加/原接口系统 `90/22 passed`；历史解析/系统仍为 `7/14 passed`。
- 最新交付证据目录为 additional `final-20260717-r14`、current `final-20260717-r16`、historical `parse-final-20260717-r7`/`final-20260717-r7`；`EVIDENCE.md` 状态为 `ROUND_49_REVIEW_PENDING`。

## Round 49 durable facts

- Reviewer A/B/C均确认无新增或未解决P0/P1/P2，review-loop停止条件满足。
- 两项P3非阻断观察已记录：原始共享5/6 fixture的直接配对语义、前端详情示例的完整可上报性。managed r16系统builder与完整保存/上报章节不受影响。
- 最终证据：Backend `1811 passed, 14 skipped`；Mock `373 passed`；Acceptance `345 passed, 49 skipped`；追加/原接口系统 `90/22 passed`；历史解析/系统 `7/14 passed`。
- 最终证据目录为 additional `final-20260717-r14`、current `final-20260717-r16`、historical `parse-final-20260717-r7`/`final-20260717-r7`；`EVIDENCE.md` 状态为 `PASS`。

## Round 50 scope - 下级平台日志页面业务接口

- 本轮是用户在既有 feature 上追加的窄范围 review，只审查接口31页面侧的四个业务接口：查询、详情、下载、批量上报。
- 目标契约：`verify/frontend-business-api/PRIORITY_TABS_TARGET_API_GUIDE.md` 的“二、下级平台日志上报”；实施清单：`implementation/2026-07-20-platform-log-business-api.md`。
- 代码范围仅包括：
  - `vul/backend/app/api/miit_report_device_management_api.py`
  - `vul/backend/app/services/platform_log_report_service.py`
  - `vul/backend/app/schemas/device_management/platform_log.py`
  - `vul/backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`
- feature worktree 还有其他既有未提交修改，均不属于本轮，不得修改或据此扩大审查。
- 当前分支：`codex/20260719/vul-full-review-high-reasoning`。
- 验证环境：Windows PowerShell；解释器 `vul/backend/.venv/Scripts/python.exe`；数据库 `127.0.0.1:5432/codex_zheng_full_system`，为本 feature 本地专用测试库；环境从 `.env.system.full-review.local` 注入。
- 设计决定：四类枚举直接使用工信部数字值；详情和下载由同一序列化路径从 `ledger_log` 及协议内容生成；不把 `log_content_file` 当平台日志主文件；批量上报一次发送有效记录并逐条投影结果。
- 已验证：新增业务接口用例 `20 passed`；既有平台日志上报兼容用例 `4 passed`；相关 Ruff 和 `git diff --check` 通过。
- 已知非生产问题：测试总 conftest 在会话收尾尝试 `drop_all` 时可能因既有外键顺序打印警告；本轮聚焦用例退出码和断言均正常，不作为生产缺陷。

## Round 50 fixes

- Reviewer A/B/C 共报告 10 项，其中缺内容问题重复 3 次，合并后为 7 个独立 P1/P2；全部为本轮有效问题并已修复。
- 查询、详情、下载统一要求 `ministry_outbound:view`；同发生时间按 `id DESC` 稳定分页。
- 列表 `reportCode` 优先读取 latest outbound attempt；`reportTime` 仍只表示成功上报时间。
- 除 `logType=1010` 外，缺少协议内容的详情/下载返回 409，批量上报按单条失败且不阻断有效日志。
- 用户可见日志制品使用新的严格展示脱敏；协议重放和审计使用的既有 `sanitize_ministry_value` 行为未改变。
- 批量 `procTime` 由有效日志时间 min/max 生成；已成功日志不再次发送；上级成功回执后只有本地成功投影的记录才返回 `completed`。
- 代码范围新增共享安全依赖 `vul/backend/app/integrations/ministry_conn/sanitization.py`，用于集中实现严格展示脱敏。
- 修复后验证：新增业务接口 `31 passed`；既有平台日志兼容 `4 passed`；相关 Ruff 通过。

## Round 51 and user-requested pause

- Reviewer A/B found two unique issues: visible `reportCode` filtering did not follow the latest outbound attempt, and concurrent identical report requests could still use different upstream identities.
- Both were fixed with a correlated latest-attempt filter and a canonical stable idempotency identity; regression coverage now includes concurrent independent HTTP sessions.
- Final focused verification: `108 passed, 2 warnings in 17.32s`; scoped Ruff and `git diff --check` passed.
- The user explicitly paused further review looping because other interfaces still need adjustment. Reviewer C's fresh Round 51 re-review was therefore interrupted, and this round is not recorded as formal feature-review-loop convergence.

## Rounds 52-54 scoped review cycle (three priority Tabs)

- User-requested bounded cycle: run exactly three fresh rounds (52, 53, 54) with the same three reviewers; stop after Round 54 unless a P0 remains.
- Scope is limited to the approved target guide and implementation files explicitly named by these plans:
  - `implementation/2026-07-20-platform-log-business-api.md`
  - `superpowers/plans/2026-07-20-test-data-task-refresh-adapter.md`
  - `superpowers/plans/2026-07-21-test-data-interaction-business-api.md`
  - `superpowers/plans/2026-07-21-business-statistics-tab-backend.md`
  - `verify/frontend-business-api/PRIORITY_TABS_TARGET_API_GUIDE.md`
- Product scope: lower-platform log reporting, test-data interaction, and business-statistics reporting. Other dirty worktree changes are not part of this review cycle.
- Current branch: `codex/20260719/vul-full-review-high-reasoning`.
- Preflight on 2026-07-21 used the managed feature runner and loopback project PostgreSQL environment: 357 passed, 5 skipped, 2 existing Pydantic deprecation warnings in 49.60s.
- Reviewers may inspect direct dependencies to validate behavior, but must not expand findings into unrelated historical feature work without concrete P0 evidence.

## Round 52 durable facts

- Platform-log capability flags now require valid protocol content, except maintenance log type 1010 which permits empty content. `canReport` follows the outbound claim state machine: draft and explicit `failed/sent=false/retryable=true` are allowed; rejected, uncertain, reporting, completed and non-retryable failures are not.
- Platform-log success, partial, uncertain and failed responses expose only the approved `status/items` data shape.
- Test-data interaction list filters use the protocol log-type and A.25 action enums. System-vulnerability list/mutation operations are limited to test types 5/6.
- A single association request accepts at most 100 strict positive vulnerability IDs. Candidate source fields return Chinese display labels; unknown codes return null.
- Multi-file ZIP construction is offloaded from the event loop. Interface 27 retains its no-parameter legacy list behavior; explicit page/page_size remains invalid for 27.
- The fine-grained RBAC gap on historical `/retry` and statistics resource CRUD/detail endpoints is an out-of-scope P1 escalation. Do not change those permissions inside this three-Tab cycle without an explicit compatibility decision.
- Round 52 final scoped evidence: `368 passed, 5 skipped`; scoped Ruff, diff check, and target Markdown checks passed.
