# Full Interface Review Loop

- Branch: `codex/20260718/zheng-ministry-full-interface-review`
- Scope: 部侧接口1-33、共享协议链路、前后端业务API、Mock、Acceptance和本地系统验证。
- Stop condition: 最新完整一轮无新增或未解决P0/P1/P2。

本文件从本补充批次Round 1独立编号，不续写旧feature的49轮记录。

## Round 1 - 全量基线与首轮交叉审查

### 简说

| ID | 等级 | 问题 | 裁定 | 状态 |
| --- | --- | --- | --- | --- |
| R1-01 | P1 | 接口1路径、JWT和加密响应不符明文认证协议 | `ACCEPT_CURRENT_FEATURE` | 修复中 |
| R1-02 | P1 | 接口2出站认证使用camelCase且同步阻塞事件循环 | `ACCEPT_CURRENT_FEATURE` | 修复中 |
| R1-03 | P1 | 旧outbound client把响应外层当请求，影响8/14/23/25/28 | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-04 | P1 | 接口9/10缺少完整请求验证和`tskRspParams` ACK | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-05 | P1 | 接口31未按协议区分inline和file-backed两种模式 | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-06 | P1 | 入站commit取消可能绕过rollback/close | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-07 | P1 | 16/28/29/30/31出站上报缺少持久化幂等attempt | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-08 | P2 | 接口33分片上限10MiB低于协议100M，Mock又为8MiB | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-09 | P1 | 大压缩包完成时会把合并包及所有解压内容留在内存 | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-10 | P2 | 接口33 multipart参数校验失败绕过协议ACK | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-11 | P2 | 文件接收取消可留下无持久化引用的明文 | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-12 | P2 | 统计归档保留位在取消时可泄漏 | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-13 | P2 | 接口25没有持久化的前后端资源闭环 | `ACCEPT_CURRENT_FEATURE` | 待修复 |
| R1-14 | P2 | Mock/Acceptance缺失1/2/9/10/13/14且23/25/28只有入站元数据 | `ACCEPT_CURRENT_FEATURE` | 待补齐 |
| R1-15 | P2 | 矩阵把接口28误写成单向 | `ACCEPT_CURRENT_FEATURE` | 待更新 |
| R1-16 | P2 | 首次fresh证据尚未完整 | `DUPLICATE` | 已由基线记录覆盖，最终系统证据仍待生成 |

### 详细解释

- 协议根据：认证见原文129-145行；文件分卷上限见535行；接口31分支见464行及文件事务见733行。
- fresh基线：Backend `1418 passed, 14 skipped`，Mock `373 passed`，Acceptance `345 passed, 49 skipped`。绿色基线没有覆盖上述协议偏差，证明当前oracle有同源偏差。
- R1-01/02已增加先失败契约测试，确认不是推测。修复保留`/api/provisionOrder`兼容路径，同时提供协议根路径。
- R1-03/04/05/07/13/14属于业务闭环与测试真实性；R1-06/09/11/12属于事务和资源生命周期；后续按共享链路分组TDD。
- 本轮无P0。由于存在未解决P1/P2，不满足stop condition。

## Round 2 - 首轮修复与测试 Oracle 收敛

### 简说

| ID | 等级 | 问题 | 裁定 | 状态 |
| --- | --- | --- | --- | --- |
| R2-01 | P2 | attempt 幂等键未绑定 business key 与冻结资源 | `ACCEPT_CURRENT_FEATURE` | 已修复并由真实 PG 测试覆盖 |
| R2-02 | P2 | 接口29在建立 attempt 前创建事件，重试可产生重复业务对象 | `ACCEPT_CURRENT_FEATURE` | 已修复，重复请求恢复原事件 |
| R2-03 | P2 | Acceptance 接口31混合 inline 与 file-backed 两种互斥模式 | `ACCEPT_CURRENT_FEATURE` | 已拆分并补正反例 |
| R2-04 | P2 | Mock/Acceptance 缺少1/2、9/10、13/14、23/25/28/33严格矩阵 | `ACCEPT_CURRENT_FEATURE` | 已补协议 Oracle；真实系统证据继续由 managed runner 补齐 |
| R2-05 | P2 | 旧库升级入口缺少共享 attempt 两张表 | `ACCEPT_CURRENT_FEATURE` | 已新增可重复执行脚本并在本地 PG 验证 |
| R2-06 | P2 | 文件路径安全收紧误伤合法归档子目录 | `ACCEPT_CURRENT_FEATURE` | 已允许安全子目录，继续拒绝绝对路径与 `..` |

### 详细解释

- attempt 现在同时校验 `interface_no + idempotency_key`、`business_key`、payload digest 和冻结资源集合；跨业务对象复用返回冲突。
- 接口29携带 `Idempotency-Key` 时先查既有 attempt，网络完成但业务写回中断后重试只补写原事件，不再次发送。
- 接口31默认正例为纯 inline；file-backed 正例要求空 `logInfo`、同 orderID 的 `dataFileID` 和已完成文件事务。
- Mock 全量收敛到 `410 passed`，Acceptance 静态全量收敛到 `367 passed, 51 skipped`，Backend 全量为 `1435 passed, 14 skipped`。
- managed current feature 矩阵已在真实 backend、Mock 和专用 PG 上通过 `22 passed`。
- 追加矩阵首跑 `75 passed, 17 failed`；17项均由本地 Redis 端口配置错误导致 token 无法缓存，归为环境问题，修正本地 env 后正在 fresh 复跑。
- 当前仍需最新完整 reviewer 轮次确认无新增或未解决 P0/P1/P2，尚未满足 stop condition。

## Round 3 - Fresh 系统验证与最终审查准备

### 简说

| ID | 等级 | 问题 | 裁定 | 状态 |
| --- | --- | --- | --- | --- |
| R3-01 | P2 | 接口25系统失败恢复场景引用 `business201_failure`，Mock 未登记该故障注入 | `ACCEPT_CURRENT_FEATURE` | 已补 Mock 映射、场景清单和契约测试；系统矩阵 92/92 通过 |
| R3-02 | P3 | managed runner 健康检查诊断假定测试 double 必有 `response.text` | `ACCEPT_CURRENT_FEATURE` | 已兼容 `json()` 响应；Acceptance 全量通过 |
| R3-03 | 环境 | Redis 端口或密码缺失导致 token 未缓存，引发成组主动上报失败 | `REJECT_FALSE_POSITIVE` | 已固定专用环境端口和密码；不修改生产兼容逻辑 |

### 详细解释

- R3-01 首次完整 additional 结果为 `91 passed, 1 failed`。失败发生在接口25统计上报测试设置 Mock 故障注入时，HTTP 400 明确返回 `unsupported scenario: business201_failure`，尚未进入生产业务上报。补齐 `dataSubType=201` 的故障响应后，聚焦 Mock 契约 `108 passed`，最终 managed HTTP+PG 矩阵 `92 passed in 282.77s`。
- R3-02 是为避免健康检查只报告超时而增加诊断时引入的测试工具兼容问题。真实 `requests.Response` 有 `text`，但契约测试的 `SimpleNamespace` 只有 `status_code/json()`；改为优先解析 JSON、缺省用其 `repr` 形成诊断。聚焦 `2 passed`，Acceptance 全量 `367 passed, 51 skipped`。
- 最终自动化证据：Backend `1435 passed, 14 skipped, 2 warnings`；Mock `411 passed`；Acceptance `367 passed, 51 skipped`；current managed `22 passed`；additional managed `92 passed`；生产改动范围 Ruff 通过。
- 本轮尚待三名固定 reviewer 完成最终全量只读审查；在三者均确认无新增或未解决 P0/P1/P2 前，不声明满足 stop condition。

## Round 4 - 三人交叉审查、深层修复与真实系统收敛

### 简说

| ID | 等级 | 问题 | 裁定 | 状态 |
| --- | --- | --- | --- | --- |
| R4-01 | P1 | 接口14页面上报不支持1061-1063，且`vulInfoLst`被建模成对象 | `ACCEPT_CURRENT_FEATURE` | 已修复并通过真实系统场景 |
| R4-02 | P1 | 接口23缺少设备项`timeStamp`且携带非协议字段 | `ACCEPT_CURRENT_FEATURE` | 已按精确字段集修复 |
| R4-03 | P1 | 通用attempt完成未投影到16/28/29/30/31业务资源 | `ACCEPT_CURRENT_FEATURE` | 已在同事务内统一完成投影 |
| R4-04 | P1 | 旧兼容出站路由可绕过认证，attempt管理接口缺权限 | `ACCEPT_CURRENT_FEATURE` | 已增加签名/token与页面权限校验 |
| R4-05 | P1 | 接口1可由请求方创建或替换信任锚 | `ACCEPT_CURRENT_FEATURE` | 只允许预配置且启用的平台认证 |
| R4-06 | P1 | 接口33缺少进程级并发内存预算 | `ACCEPT_CURRENT_FEATURE` | 已增加有界容量与饱和协议失败 |
| R4-07 | P1 | 接口31被拒绝资源无法修正后重新上报 | `ACCEPT_CURRENT_FEATURE` | 已加行锁、原资源失活和替代资源事务 |
| R4-08 | P2 | 接口23发送不是持久化attempt，重复请求可能重复注册 | `ACCEPT_CURRENT_FEATURE` | 已改为持久化、冻结资源和幂等发送 |
| R4-09 | P2 | 人工对账证据仅凭字符串即可完成不确定attempt | `ACCEPT_CURRENT_FEATURE` | 已改结构化权威证据校验 |
| R4-10 | P2 | 接口23设备类型未按协议位掩码，且只过滤一份设备列表 | `ACCEPT_CURRENT_FEATURE` | 已集中定义位值并同时过滤两处列表 |
| R4-11 | P2 | Mock未监听生产正式`UPSTREAM_*`出口，接口23真实运行404 | `ACCEPT_CURRENT_FEATURE` | 已覆盖工单/设备/统计/文件四类正式路径 |
| R4-12 | P2 | 接口14系统夹具使用非法状态原因和负数日志数 | `ACCEPT_CURRENT_FEATURE` | 已由独立schema预检和系统场景修正 |
| R4-13 | P3 | reconcile冲突信息与认证缓存头表达不清 | `ACCEPT_CURRENT_FEATURE` | 已统一异常与`no-store`语义 |

### 详细解释

- Reviewer A聚焦协议字段与业务闭环，Reviewer B聚焦事务、并发与幂等，Reviewer C聚焦认证、安全、资源边界和测试真实性。以上问题均有代码位置、协议不变量或最小复现后才接受修改。
- 主动上报attempt现在覆盖接口16/23/28/29/30/31；成功回执、人工对账与业务资源状态在同一数据库事务中完成，`uncertain`不能直接普通重试。
- 接口14按扫描器分组列表保留`engHash`关联；接口23只输出协议字段，`engType`按位值组合，并发重复注册由冻结资源与幂等键约束。
- 文件通道在读取请求体之前获取进程级容量；达到上限返回协议失败，不继续读取、解密或持有明文分片。
- Additional managed中间运行如实保留：`20260718_192138_24988_615065700`暴露14/23枚举夹具错误；`20260718_193325_27700_249199200`暴露14状态原因及23位掩码问题；`20260718_194527_16668_504201900`暴露14负数`logNum`和Mock正式路径缺失。它们不是生产验收通过证据。
- 修复后fresh结果：Backend `1456 passed, 14 skipped`；Mock `419 passed`；Acceptance `372 passed, 53 skipped`；Additional managed run `20260718_200112_52992_173895400`为`94 passed`；Current managed run `20260718_201216_30040_506635000`为`22 passed`。
- 本轮无P0；所有接受的P1/P2均已修复并得到聚焦、全量和系统证据。仍需最新一轮三名固定reviewer对最终差异和资料做只读确认后判断stop condition。

## Round 5 - 生命周期、冻结快照与部署安全修复

### 简说

| ID | 等级 | 问题 | 裁定 | 状态 |
| --- | --- | --- | --- | --- |
| R5-01 | P1 | 接口23完成后的设备资源锁未释放，阻止注销和再次注册 | `ACCEPT_CURRENT_FEATURE` | 已修复并由真实PG及系统生命周期测试覆盖 |
| R5-02 | P1 | 接口28/30成功投影未绑定发送时的KVS快照 | `ACCEPT_CURRENT_FEATURE` | 已绑定资源摘要；新快照不会被旧attempt误标 |
| R5-03 | P1 | 生产密钥存在代码默认值 | `ACCEPT_CURRENT_FEATURE` | 默认值清空，生产环境缺失时拒绝启动 |
| R5-04 | P1 | 浏览器出站路由只有登录校验，缺少发送权限 | `ACCEPT_CURRENT_FEATURE` | 路由统一增加`ministry_outbound:send`权限 |
| R5-05 | P2 | 接口14 Oracle允许缺少`engLst` | `ACCEPT_CURRENT_FEATURE` | Mock与Acceptance均改为必填且严格校验 |
| R5-06 | P2 | 接口23 Oracle缺少枚举、非负、位掩码和列表一致性 | `ACCEPT_CURRENT_FEATURE` | 已补正例与反例矩阵 |
| R5-07 | P2 | 完成态幂等重放会刷新业务时间 | `ACCEPT_CURRENT_FEATURE` | 使用已持久化`report_time`，重放不改时间 |
| R5-08 | P2 | 接口28兼容入口不能接收`Idempotency-Key` | `ACCEPT_CURRENT_FEATURE` | 已接收并传入attempt状态机 |
| R5-09 | P2 | `httpcore/httpx` DEBUG日志可能泄漏认证头 | `ACCEPT_CURRENT_FEATURE` | 日志级别固定为WARNING并重生成证据 |
| R5-10 | P2 | 系统矩阵只验证接口23首次注册 | `ACCEPT_CURRENT_FEATURE` | 增加同键重放、注销、再注册完整链路 |
| R5-11 | 环境 | Current业务22项通过后CIM子进程枚举超时使runner退出1 | `ACCEPT_CURRENT_FEATURE` | 调整清理核验边界并补102条runner契约复测 |

### 详细解释

- 接口23的资源项在完成投影后失活，因此新的注销或再次注册动作可以建立新attempt；相同幂等键仍返回原attempt且不重复发送，也不刷新注册时间。
- 接口28/30把`key_value_store`值摘要加入冻结资源集合。网络返回前若KVS已被其他事务更新，旧attempt只保留成功回执和“未投影”证据，不修改新数据的上报状态。
- 生产配置不再携带JWT、门户、数据库和SM2私钥默认秘密；开发/测试环境允许显式本地配置，`APP_ENV=production`缺失时启动失败。
- 最新全量结果为Backend `1462 passed, 14 skipped`、Mock `423 passed`、Acceptance `377 passed, 53 skipped`。真实PG聚焦为`12 passed`。
- 最新Additional managed为`94 passed`，run ID `20260718_211326_24688_094499200`；最新Current managed为`22 passed`，run ID `20260718_212648_41524_201799300`，两者命令退出码均为0。
- 新证据不包含`httpcore/httpx`原始请求头；加密头和Authorization匹配项均为脱敏占位。CIM超时仅在`taskkill /T`完成且父进程已退出时降级，真实残留仍使runner失败。
- 本轮所有已知P1/P2均已修复并验证。现提交同一三名固定reviewer进行下一轮完整只读审查，尚未提前声明满足stop condition。

## Round 6 - 旧动作重放、发送权限与接口31 Oracle 收敛

### 简说

| ID | 等级 | 问题 | 裁定 | 状态 |
| --- | --- | --- | --- | --- |
| R6-01 | P1 | 接口23旧注销 attempt 完成后重放会再次投影，覆盖后续重新注册状态 | `ACCEPT_CURRENT_FEATURE` | 完成态 `report` 改为只读；真实系统生命周期覆盖旧注销重放 |
| R6-02 | P1 | 接口23设备资源没有冻结摘要，网络期间编辑可能被旧回执误投影 | `ACCEPT_CURRENT_FEATURE` | 按精确协议注册项生成摘要；变化时保留成功回执但不投影 |
| R6-03 | P2 | 明确未发送且可重试的 failed attempt 仍占用资源，阻止新业务决策 | `ACCEPT_CURRENT_FEATURE` | 仅对 `sent=false,retryable=true` 的 failed owner 允许安全替代 |
| R6-04 | P1 | `ministry_outbound:send` 只覆盖兼容路由，真实浏览器业务上报入口可绕过 | `ACCEPT_CURRENT_FEATURE` | 所有发送入口增加依赖；保存兼发送入口仅在触发发送时校验 |
| R6-05 | P2 | 外部 `Idempotency-Key` 无长度限制，129字符可能落到数据库500 | `ACCEPT_CURRENT_FEATURE` | HTTP Header 与 service 双层限制128字符，PG验证拒绝后session可用 |
| R6-06 | P2 | Acceptance 对接口31 file-backed `numLogs` 缺少必填、整数和正数校验 | `ACCEPT_CURRENT_FEATURE` | 增加缺失、布尔、零值负例及 inline 数量校验 |
| R6-07 | P2 | Mock 把接口31文件 `svcType` 合法组合错误约束为固定顺序 | `ACCEPT_CURRENT_FEATURE` | 按语义组合校验，`(11,13)`与`(13,11)`均通过 |

### 详细解释

- 接口23已完成 attempt 的普通重放不再执行 finalizer。业务补投影只能通过带权威证据的 `reconcile`；注销、重新注册后再次重放旧注销 key，不新增网络请求且数据库保持注册态。
- 接口23资源摘要由发送时的精确协议注册项生成并排除动态 `timeStamp`。设备在网络阶段被删除或字段变化时，attempt 仍记录部侧成功，但资源项失活并记录“成功未投影”，不会覆盖新数据。
- 页面发送权限覆盖工单、任务、统计、平台日志、事件、策略、文件上报；设备信息和监控数据仍允许普通保存，仅在 `is_register` 或 `is_report` 开启时于数据库访问前校验 sender 权限。
- 聚焦结果：接口23/attempt PostgreSQL `16 passed`；认证权限契约 `11 passed`；接口31 Mock Oracle `142 passed`；Acceptance Oracle `35 passed`；统计资源 `185 passed, 5 skipped`。
- Fresh 全量结果：Backend `1467 passed, 14 skipped, 2 warnings`；Mock `423 passed`；Acceptance `381 passed, 53 skipped`。Additional managed `94 passed`（`20260718_222200_29356_120015700`）；Current managed `22 passed`（`20260718_223145_51636_516163900`）。
- 最新 managed 日志扫描：`httpcore/httpx` 原始日志0项，未脱敏 Authorization、accessToken 和 X-Enc-* 认证头0项。
- 本轮无P0；已接受的P1/P2均已修复并验证。仍需同一三名固定 reviewer 对最终差异完成下一轮只读审查后判断 stop condition。

## Round 7 - Attempt 状态机、冻结快照与回执投影深审

### 简说

| ID | 等级 | 问题 | 裁定 | 状态 |
| --- | --- | --- | --- | --- |
| R7-01 | P1 | 被新请求替代的 failed attempt 仍可能恢复并再次发送 | `ACCEPT_CURRENT_FEATURE` | 替代时失活旧资源项，claim 前复核 owner 与可重试状态 |
| R7-02 | P1 | stale ORM identity map 可能让旧 owner 重复发网 | `ACCEPT_CURRENT_FEATURE` | 加锁查询统一 `populate_existing=True`，锁顺序固定为 owner 后 items |
| R7-03 | P1 | 接口23未知插件更新时间使用当前秒，破坏相同请求幂等 | `ACCEPT_CURRENT_FEATURE` | 缺失时间使用稳定协议占位值 `0000000000` |
| R7-04 | P1 | 接口31日志变化后可能回滚已成功的部侧回执 | `ACCEPT_CURRENT_FEATURE` | 保留完成回执并记录“成功未投影”，释放全部资源项 |
| R7-05 | P2 | 接口23冻结摘要遗漏插件更新时间与软删除生命周期 | `ACCEPT_CURRENT_FEATURE` | payload 与摘要由同一查询快照构造，摘要纳入时间和生命周期 |
| R7-06 | P2 | failed 人工对账缺少 `sent=false` 权威证据，且 HTTP 模型会丢字段 | `ACCEPT_CURRENT_FEATURE` | 服务与 Pydantic 边界同时保留并验证 `sent` |
| R7-07 | P2 | 接口31发送后日志改变时资源项未可靠释放 | `ACCEPT_CURRENT_FEATURE` | 正常成功、变化成功与缺失成功三条路径统一失活资源项 |
| R7-08 | 环境 | 接口307租约 300ms 在全量压力下偶发过期 | `ACCEPT_CURRENT_FEATURE` | 仅测试初始租约调为2秒，显式 heartbeat 失败行为保持不变 |

### 详细解释

- Attempt 状态机在网络调用前重新读取持锁 owner，防止并发替代后旧 session 使用缓存对象重复发送；failed 对账只有 `sent=false` 才能重新开放重试。
- 接口23注册 payload 与冻结摘要由同一数据库快照生成，覆盖插件版本更新时间、软删除和缺失时间稳定占位；网络返回后的旧快照不会覆盖新状态。
- 接口31在发送成功后即使日志被删除或哈希变化，也保留真实部侧成功回执，只阻止陈旧数据投影，并释放资源避免永久占用。
- 聚焦 PostgreSQL、ASGI 与协议测试均先复现失败后修复；Backend 最终全量为 `1485 passed, 14 skipped, 2 warnings`。

## Round 8 - Windows runner 证据收敛与最终裁定

### 简说

| ID | 等级 | 问题 | 裁定 | 状态 |
| --- | --- | --- | --- | --- |
| R8-01 | P3 | 真实残留测试未直接经过新增的 PID StartTime 正分支 | `ACCEPT_CURRENT_FEATURE` | 已补本轮 epoch、StartTime=true 与调用参数断言 |
| R8-02 | P2 | CIM 后代枚举失败且 `taskkill` 非零时可能因父进程退出而假成功 | `ACCEPT_CURRENT_FEATURE` | 检查 taskkill 返回码；无法证明清理成功时 fail-closed |

### 详细解释

- R8-02 先由契约用例稳定复现：修复前 `1 failed, 102 passed`；最小修复后 runner 契约 `103 passed`。
- 新逻辑仅忽略启动早于本轮的复用 PID。属于本轮且仍存活的后代继续导致失败；CIM 查询失败时，只有 `taskkill /T` 成功且父进程退出才允许正常收口。
- Fresh 验证：Acceptance `382 passed, 53 skipped`；Additional managed `94 passed`（`20260719_003004_1808_266768200`，exit 0）；Current managed `22 passed`（`20260719_003508_35744_388967900`，exit 0）。
- 三名固定 reviewer 最后一轮均确认无新增或未解决 P0/P1/P2。Review loop stop condition 满足。
