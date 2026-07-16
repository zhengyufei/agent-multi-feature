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

## 最新验证基线

- Backend：`1246 passed, 14 skipped, 3 warnings in 164.43s`，使用本地 PostgreSQL 实际运行 PG 用例。
- Mock：`333 passed in 43.44s`。
- Acceptance 默认矩阵：`298 passed, 47 skipped in 8.71s`；skip 为显式 integration/PG 门，已由下面的真实系统矩阵覆盖。
- 新增接口真实系统矩阵：`88 passed in 601.95s`，报告目录 `reports/final-additional-20260716-r6/20260716_122250_2400_734128400`。
- 当前 10 接口真实系统矩阵：`22 passed in 28.07s`，报告目录 `reports/final-current-20260716-r4/20260716_123451_26068_846798500`。
- 历史日志纯解析：`7 passed in 1.44s`；历史加密报文真实重放：`14 passed in 22.84s`，报告目录 `reports/final-historical-system-20260716-r4/20260716_124135_10256_856523300`。
- `codex_zheng_backend_test` 和 `codex_zheng_system_test` 是长期复跑专用库，保留数据库本身；runner 已清理本轮拥有的业务行，不删除共享 `dev_test_vul`。
- 当前尚未完成：固定 reviewer 最终收敛轮、最终 gate 状态、配置索引刷新和提交/推送。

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
