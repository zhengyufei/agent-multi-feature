# High Reasoning Review Context

## Round 42 已确认事实

- 序列同步只能处理 PostgreSQL 目录中通过 `pg_depend` 明确归属于表字段的序列；不得根据命名规则猜表名。
- 目录返回的 schema、表、字段和序列名称仍是不可信标识符，必须使用数据库方言的标识符引用；`setval` 的 regclass 名称和目标值使用绑定参数。
- 序列同步逐表取得与在线 DML 冲突的 `SHARE ROW EXCLUSIVE` 锁，然后重新读取 `MAX(column)` 与序列关系的 `last_value/is_called`。只允许向前设置准确的下一个值；空表保持首值 1。
- 真实 PostgreSQL 并发测试证明：未提交的显式 ID 50 写入会阻塞同步；写入提交后同步将下一默认 ID 推进到 51，不使用旧快照回退序列。
- advisory 连接失效任务本身失败时，必须分别保留失效异常和调用方取消。原始取消或清理期间新增取消优先传播，失效异常作为异常链留存。
- Round 42 聚合回归 `184 passed`，完整后端 `1935 passed, 14 skipped`，凭据扫描和静态检查通过。
- 用户要求 Round 42 完成后暂停；Round 43 尚未启动，当前 loop 还没有一轮对 Round 42 修复后的完整 diff 给出零 P0/P1/P2。

## Round 41 已确认事实

- 受跟踪生产代码不得包含带用户名和密码的数据库 URL。序列同步工具只接受显式 `SYNC_SEQUENCE_DATABASE_URL`；缺失配置时拒绝执行。
- `backend/sync_sequence.py` 是兼容入口，唯一实现位于 `backend/utils/sync_sequence.py`，不得再次复制维护脚本。
- 当前受跟踪生产后端文件已扫描确认不存在带密码的 PostgreSQL URL。此前硬编码值仍存在于 Git 历史，项目组必须轮换对应测试库管理员密码；代码删除不能使旧凭据失效。
- advisory-lock 获取或解锁先发生普通异常、连接失效期间再收到调用方取消时，必须在连接达到确定失效状态后传播取消，不能由原错误吞掉关闭信号。
- 测试轮次时间不得固定为即将到达的真实日期时间；使用明确冻结时钟或相对数据库时间，避免测试在运行期间自行过期。
- Round 41 聚合回归 `181 passed`，完整后端 `1932 passed, 14 skipped`，静态检查通过；Round 40 同工作树应用侧 `402 passed`、前端构建通过。

## Round 40 已确认事实

- PostgreSQL session advisory lock 的获取也存在不确定结果窗口：服务端可能已经取得锁，但等待中的客户端协程在收到结果前被取消。事务回滚不能释放 session lock。
- `_scheduler_claim` 在 `pg_try_advisory_lock` 执行或随后提交阶段遇到任意异常/取消时，必须可靠 invalidate 专用连接，并抵抗清理期间的重复取消；该连接不得返回连接池。
- advisory-lock 获取不确定和解锁失败共用同一连接失效助手，只有失效任务达到确定终态后才传播原异常或取消。
- 真实 PostgreSQL 测试已在服务端锁请求执行后制造取消窗口，并证明清理后独立连接可立即获取和释放同一锁键。
- Round 40 聚合回归 `176 passed`，完整后端 `1927 passed, 14 skipped`，应用侧 `402 passed`，前端构建和静态检查通过。

## Round 39 已确认事实

- PostgreSQL session advisory unlock 与业务 operation、heartbeat、持久租约释放使用同一重复取消安全等待。只有明确完成解锁后，连接才允许正常返回连接池。
- advisory unlock 执行异常或明确返回 false 时使当前连接失效；事务回滚不能替代 session advisory unlock。
- 清理等待区分子任务自身取消与等待者新增取消时，必须读取等待者的 `Task.cancelling()` 计数。子任务 `done()` 与等待者取消可能在同一事件循环轮次同时成立，不能作为唯一判断依据。
- Round 39 聚合回归 `174 passed`，完整后端 `1925 passed, 14 skipped`，应用侧 `402 passed`，前端构建和静态检查通过。

## Round 38 已确认事实

- 生产关闭必须使用 `stop_async()`：停止 APScheduler 后，等待注册恢复 worker 和 DetectionTask/Ministry Task 两条活动父协程完成取消、同步线程、heartbeat 与持久租约收尾，最后才清空进程内映射并结束 lifespan。
- 清理等待必须抵抗重复 `cancel()`。`asyncio.shield` 循环区分“子任务自身已取消”和“等待者再次被取消”，吸收后者直到子任务达到确定终态，再统一传播取消。
- 所有扫描器同步 SDK 调用通过取消安全线程包装；Python 线程无法强制停止，因此只有等待实际线程完成，才能保证租约释放边界成立。
- 持久对账在锁行的同一 PostgreSQL 会话中读取数据库北京时间。数据库时钟决定轮次、租约和 wakeup 是否到期；应用节点时间只用于 APScheduler 本地唤醒和进程内退避。
- 参数匹配且 `next_run_time` 已在 misfire 宽限之外的旧主 job 不构成有效唤醒，必须恢复数据库当前轮次。
- Round 38 调度契约 `106 passed`，数据库时钟真库 `1 passed`，聚合 `170 passed`，完整后端 `1923 passed, 14 skipped`，应用侧 `402 passed`，前端和静态检查通过。

## Round 37 已确认事实

- 持久轮次已经到期时，job args 匹配并不足以证明存在接管唤醒。对账还必须确认当前轮次有未过期租约、主 job 即将唤醒，或确定性 claim-retry job 仍在 misfire 宽限内。
- claim-retry job ID 由任务来源、任务 ID 和持久轮次确定，同一轮次重复调度只替换同一个 retry。
- `_recover_running_execution_id` 会把较旧的重复运行记录置为失败。注册恢复和周期对账在健康 job 快速返回前必须提交该清理；真实 PostgreSQL 两条调用路径均已覆盖。
- 父调度协程取消时必须先等待业务 operation 的取消清理，再停止 heartbeat，最后释放持久租约。否则其他实例可能在旧操作尚未退出时接管。
- `asyncio.to_thread` 的线程不会随等待协程自动停止。扫描器 SDK 的全部同步调用使用取消安全包装：线程调用结束后才向上传播取消，从而让租约释放顺序真实成立。
- Round 37 调度契约 `104 passed`，真实 PostgreSQL 快速路径 `2 passed`，聚合回归 `167 passed`，完整后端 `1918 passed, 14 skipped`，应用侧 `402 passed`，前端和静态检查通过。

## Round 36 已确认事实

- 持久任务对账不能只判断 APScheduler job 是否存在；必须在锁行重载数据库当前状态后，严格比较 job args 中的任务 ID、轮次和 DetectionTask execution_id。
- 对账语义比较必须严格处理空轮次。通用回调兼容逻辑允许空回调轮次，但不能复用于持久状态对账。
- 健康且与数据库当前状态完全匹配的 job 不应反复提高注册代际或重新注册；参数过旧、缺失或不一致的 job 必须按当前数据库状态替换。
- 注册恢复与周期对账使用相同的父任务行锁和 `populate_existing` 重载规则，并在锁后及运行记录恢复后重新核对代际，较新的显式注册始终获胜。
- claim retry、持久主任务和周期对账统一使用 `SCHEDULER_MISFIRE_GRACE_SECONDS`。
- 应用侧测试不能并行指向尚未建立 schema 的新空库；先由后端全量建立本地隔离库，再分进程运行 `app/tests`。该 fixture 前置条件错误不得计为生产失败。
- Round 36 调度契约 `99 passed`，真实 PostgreSQL 预检 `1 passed`，聚合回归 `159 passed`，完整后端 `1911 passed, 14 skipped`，应用侧 `402 passed`，前端构建和静态检查通过。

## Round 35 已确认事实

- 对账不得直接注册查询得到的旧 ORM 快照。每个候选先预留本地注册代际，再在独立事务中锁父任务行并重载；若并发显式注册推进了代际，对账立即退出。
- 对账 SQL 只使用单调 ID 游标和固定 LIMIT，不展开本实例全部 job ID。查询后在 Python 中通过 APScheduler `get_job()` 核实 map 引用；失效引用会被清除并重新注册。
- DetectionTask 与 Ministry Task 两条候选扫描分别失败隔离；每个候选也单独隔离。注册异常进入同一有界、指数退避的恢复队列，不阻断同批后续任务。
- 持久任务统一设置可配置 misfire 宽限，默认 300 秒；即使超过宽限被 APScheduler 删除，周期对账也会通过真实 job 核实重新发现。
- 任何发现数据库轮次已变化的分支都必须清空旧回调 `execution_id`，由新轮次从数据库恢复当前运行记录。
- Round 35 聚焦回归 `182 passed`，真实 PostgreSQL 运行期发现通过，完整后端回归 `1905 passed, 14 skipped`，静态检查通过。

## Round 34 已确认事实

- 持久租约只解决“谁执行”，不能解决“哪些实例知道任务存在”。每个存活实例现在按配置间隔执行有界数据库对账，分批发现本实例 map 和注册恢复队列均缺失的可恢复 DetectionTask/Ministry Task。
- 对账使用每条任务链独立 ID 游标和单批上限，避免一次无界扫表；新建、重跑或已到期任务立即恢复，未来轮次保持数据库计划时间。
- 多实例都发现同一任务是预期行为，最终执行仍由 occurrence、token、lease 和数据库时钟围栏保证全局单次。
- 数据库轮次与旧回调轮次不一致时，不得把旧回调的 `execution_id` 带入新轮次。新轮次从数据库恢复当前运行记录，避免人工重跑记录悬挂并另建错误记录。
- Round 34 聚焦回归 `177 passed`，真实 PostgreSQL 运行期发现通过，完整后端回归 `1900 passed, 14 skipped`，静态检查通过。

## Round 33 已确认事实

- 周期 job 的回调携带注册时轮次。持久租约领取失败时必须读取数据库当前 `next_run_at`：数据库仍是同轮次才安排 claim retry；数据库已推进则同步本实例 job 的参数和唤醒时间；轮次为空或任务不存在则移除本实例 job。
- Task 软删除提交后立即移除当前实例调度 job；其他实例在下一次旧轮次核对时根据数据库空轮次自行移除，避免永久空转。
- `_create_execution_record` 是调度启动事务的内部步骤，只能 flush 取得执行记录 ID，不能 commit。执行记录创建、父任务运行状态和开始日志必须在同一父行锁事务中提交。
- 真实 PostgreSQL 测试已证明：创建执行记录返回后、调用方提交前，另一个会话仍无法获得父任务行锁。
- Round 33 聚焦回归 `172 passed`，完整后端回归 `1897 passed, 14 skipped`，应用侧 `402 passed`，前端构建和静态检查通过。

## Round 32 已确认事实

- DetectionTask 的停用、删除、启用、重跑和取消都必须先锁父任务行；执行启动也必须先锁父任务行。这样控制操作与新建运行记录采用一致锁序，停用或删除提交后不会出现迟到的运行记录。
- 停用任务不能人工重跑，接口统一返回 409。人工重跑已耗尽次数的失败任务时，重跑替换已消耗的最后一次尝试，避免新执行被调度器按次数上限直接判定完成。
- 跨实例取消是持久调度控制操作：必须撤销 token/until/occurrence，并依据数据库任务配置计算周期任务下一轮，不能依赖当前实例 `_job_map`。
- 启用入口锁定仍未删除的父任务行；删除事务先持有同一行锁，因此启用不能复活并发删除的任务。
- Ministry Task 软删除必须同时置为停止、清空 `next_run_at` 和三项持久租约，不能只设置 `is_deleted`。
- 真库并发测试中的调度器替身必须实现生产服务调用的 `_get_max_runs` 契约。缺少该方法属于测试夹具失败，不是生产缺陷。
- Round 32 聚焦回归 `160 passed`，真库并发 `3 passed`，完整后端回归 `1895 passed, 14 skipped`，静态检查通过。

## Round 31 已确认事实

- `asyncio.wait(FIRST_COMPLETED)` 返回的 done 集合可能同时含业务协程和 heartbeat。只要 heartbeat 已异常完成，就必须优先按租约丢失处理、取回业务协程结果并登记恢复，不能按集合判断顺序走成功分支。
- 人工重跑、停用和删除都是持久租约撤销操作。它们必须在父任务行锁事务中清空 token/until/occurrence；重跑同时取消旧运行记录，停用/删除同时将任务禁用并取消全部运行记录。
- 控制事务提交后才取消本实例内存协程，避免持锁等待扫描器退出；其他实例由下一次 heartbeat 和终态围栏发现租约失效。
- DetectionTask 终态围栏除 token、轮次、有效期和执行记录状态外，还要求父任务 `is_enabled=True` 且 `is_deleted=False`，因此停用/删除状态不能被迟到执行覆盖。
- 最小 PostgreSQL 临时 schema 不包含响应装配关联表时，应替换响应装配而不是把夹具缺表误判为生产失败。真实行锁、租约和执行记录仍必须走 PostgreSQL。
- Round 31 聚焦回归 `127 passed`，跨实例真库控制 `1 passed`，静态检查通过。

## Round 30 已确认事实

- 持久调度租约由 `scheduler_claim_token`、`scheduler_claim_until` 和 `scheduler_claim_occurrence_at` 共同定义，必须同时绑定任务、具体计划轮次和有效期；只验证 token 不足以阻止修改计划后的旧执行写终态。
- 租约领取、续租和终态围栏使用 PostgreSQL `clock_timestamp()` 转换出的 Asia/Shanghai naive 时间。应用节点时钟只用于 APScheduler 唤醒和进程内退避，不能决定分布式租约所有权。
- 持久租约领取失败后先核对数据库 `next_run_at`。只有同一轮次仍是当前轮次时才安排 claim retry；数据库轮次已推进、清空或任务不存在时，旧 DateTrigger 自然终止。
- 租约领取、轮次核对或 heartbeat 异常会进入统一注册恢复 worker；heartbeat 失败先取消本地业务协程，终态围栏继续阻止失去租约的实例写入。
- DetectionTask 修改调度字段时必须同时清空 `next_run_at` 和三项租约字段，再提交并重新注册。
- 升级前只存在 token/until、没有 occurrence 身份的旧租约无法安全续租；升级脚本清理这些旧租约，由启动恢复重新认领。
- 注册代际映射增长是已记录 P3。该映射当前用于防止旧恢复与后续新注册发生 ABA，不在本轮用不安全的删除方式处理。
- Round 30 聚焦回归 `136 passed`，Ruff `E9/F/I` 与 `git diff --check` 通过。

## Round 29 已确认事实

- PostgreSQL advisory lock 只保留为快速互斥，不能作为长时间远端扫描的唯一所有权。DetectionTask 与 Task 均使用 \`scheduler_claim_token/scheduler_claim_until\` 持久租约；heartbeat 失败会取消本地执行，终态写入再次验证有效 token。
- 注册恢复按 \`(task_source, task_id)\` 去重，但每次显式注册都有递增代际。较新的人工重跑会废止旧恢复；旧代际即使已经开始，也不能在 add_job 前越过代际围栏。
- 注册激活失败且已成功进入后台恢复队列时，注册函数返回 pending，不向已提交的创建/重跑或启动恢复抛 500。未运行调度器、无法建立恢复队列时仍抛出原异常。
- 全部注册失败共用一个 worker，每批最多 20 项，失败指数退避最高 60 秒；claim-retry 激活失败也进入该队列。
- 调度恢复异常日志必须通过 \`safe_error_context\`，业务报文可按项目要求完整记录，但数据库口令、令牌和密钥不能进入异常日志。
- DetectionTask 的 \`task_type\` 创建后不可跨类型修改；历史小写值按归一化后的同类型兼容。
- 重新启用过期任务使用 \`ministry_db_now()\` 与北京时间 naive 数据比较；测试必须让宿主机本地时间和业务时间给出相反结果，避免无效 monkeypatch。
- Round 29 调度与 SQL 合同 \`120 passed\`，真实 PostgreSQL 租约/恢复 \`13 passed\`。

## Round 28 已确认事实

- DetectionTask 只要实际构建为 DateTrigger，就严格只有一次执行机会；\`repeat_count_type\` 不能把一次性 trigger 解释为无限或多次。
- status=0/1 且仍可恢复的任务修改任一调度字段后必须重新注册；重新启用已过期任务时只提前唤醒，不改数据库中的原轮次身份。
- HOURLY 与 DAILY/WEEKLY/MONTHLY/CUSTOM 一样参与失败恢复和取消后的周期恢复。
- CUSTOM 周期必须提供正整数天数；CUSTOM/FIXED 次数必须提供正整数次数。创建和更新均执行同一校验。
- 周期任务数据库下一轮为空时，本实例和迟到副本都必须移除本地 job；取消后保留周期任务时，job args 与 next_run_time 必须同步数据库下一轮。
- 轮次提交成功但 APScheduler \`add_job\` 失败时，当前进程按 \`(task_source, task_id)\` 保留唯一重试协程。重试重新加载任务并复用持久轮次：未来轮次不提前，过期轮次立即接管；任务失效、成功注册或调度器停止即退出。
- Round 28 调度专项 \`104 passed, 10 skipped\`，受保护真实 PostgreSQL 恢复集 \`12 passed\`。

## Round 27 已确认事实

- advisory lock 只解决并发重叠，不能独立表达计划轮次。两条调度链现在以数据库 `next_run_at` 作为持久轮次身份，APScheduler 回调和 loser retry 都显式携带该身份，持锁后再次核对。
- `recover_now` 只把唤醒时间提前到当前北京时间，不修改原轮次身份。数据库首轮为空时使用任务行锁串行预留，多个实例必须取得同一轮次。
- 调度注册顺序为：锁行预留轮次 -> 提交数据库 -> 添加可运行 job。进程在提交后、添加 job 前退出时，其他实例或重启恢复仍可使用同一轮次。
- 周期执行完成后，本实例 job 的参数与 next_run_time 对齐数据库下一轮；迟到实例发现轮次不匹配时只同步本地 job，不执行旧轮。
- scheduler 及 Date/Interval/Cron trigger 统一使用 Asia/Shanghai；数据库仍按项目约定保存北京时间 naive datetime，APScheduler 边界转换为 aware datetime。
- status=0 且 next_run_at 已过期的 DetectionTask/Task 启动时立即唤醒，避免首次状态提交前崩溃后 misfire。
- 没有有效周期且没有次数类型的 DetectionTask 使用 DateTrigger，并固定只执行一次。
- 系统漏洞类型不允许创建/更新为空；工单历史扫描器快照保留 engType；接口 4 引擎数量上限为协议定义的 99。
- Round 27 聚合验证 `121 passed`，调度契约 `89 passed`，真实 PostgreSQL 调度竞态 `6 passed`，前端生产构建通过。

## Round 26 已确认事实

- ZIP EOCD 中的条目数是攻击者可控声明，不能作为唯一的分配前保护。产品漏洞 XLSX 现在在构造 ZipFile 前顺序扫描中央目录固定头，限制目录字节数和真实条目数，并核对 EOCD 声明、目录大小和偏移。
- 启动恢复时，状态为执行中的 DetectionTask 和 Ministry Task 必须立即运行恢复链，不能复用已经过期的 next_run_at；普通待调度任务仍按持久化计划恢复。
- 扫描器崩溃恢复优先使用 `find_task_by_name(expected_name, task_type)` 适配器合同。DAS 必须按 VUL/WEAK_PWD/HOST/WEB 选择 100/11/8/0 模块并使用非重叠 offset；X-Ray 必须将稳定键写入 plan_name 并从计划反查 xprocess。
- 系统漏洞更新先锁父记录，再执行字段更新和关联替换。`sys_vul_type` 省略表示保持，显式 null 表示非法，不允许产生页面不可见类型。
- 工单页面安全设备选择必须依据响应 total 加载全部分页，而不是固定第一页 100 条。
- Round 26 聚焦验证 `88 passed`，扩展调度/PG 验证 `50 passed`，专用适配器合同 `1 passed`。

## Round 25 已确认事实

- 所有 Round 25 的 P1/P2 以及两个本轮 P3、两个历史 P3 均已修复并完成聚焦验证。
- 产品漏洞导入必须在创建 `ZipFile`/OpenPyXL 工作簿前校验 EOCD 中的中央目录总条目；目录项也计入上限。加密或不支持的 ZIP 压缩方式属于客户端文件错误，返回 400。
- 产品漏洞逐行导入必须使用行级保存点。单行唯一约束错误不得让整个 SQLAlchemy 事务进入 PendingRollback。
- 远程扫描任务创建遵循：本地 `creating` 意图先提交 -> 使用确定名称调用外部创建 -> 回填 remote ID。进程在外部创建后崩溃时，通过确定名称分页对账；无法确认时阻断并要求人工对账，绝不自动重复创建。
- `remote_scan_execution.remote_task_id` 在 `creating` 阶段允许为空；新装 SQL、升级 SQL、模型和测试必须保持一致。
- 接口 4 冻结文件上报重试必须复用后端冻结快照，不再先调用编辑接口。接口 4/6 页面必须构造全部必需统计、引擎和结果字段。
- 系统漏洞更新中，字段未提供表示保持原值；显式 `null`/空数组表示清空。数据源切换时清理不再可见的口令和分组关联。
- 全仓 Ruff 历史告警不属于本轮批量修复范围；只对本轮改动和新增 Python 文件执行 `E9/F/I`。

## Round 25 验证基线

- 后端聚焦/回归：`58 + 86 + 258 = 402 passed`。
- 真实 PostgreSQL：产品导入 `8 passed`，持久化恢复 `8 passed`，SQL 升级契约 `1 passed`。
- 前端：生产构建通过，`1918 modules transformed`。
- 改动 Python 文件 Ruff 与 `git diff --check` 均通过。

## 起点

- 上一轮 Round 24 已达到无新增或未解决 P0/P1/P2。
- VUL 起点提交：`13ec92e`。
- 上一轮完整记忆保留于 `../vul-full-review-20260719/REVIEW_CONTEXT.md`，本文件只记录高推理轮次新增事实。

## 环境

- Python：feature 共享 `.venv/Scripts/python.exe`。
- PostgreSQL：`127.0.0.1:54321/codex_vul_full_review`。
- `backend/tests` 与 `backend/app/tests` 必须分进程运行。
- 真库测试使用 `_hub/scripts/run-feature-backend-pytest.ps1`。

## 本轮新增事实

- 平台日志恢复/对账错误必须兼容平铺及 detail 包装响应，失败后刷新持久状态。
- FastAPI lifespan 必须在每个组件成功启动后立即登记逆序回收；单个 stop 失败不能阻断其他组件回收。
- 产品漏洞 XLSX 的压缩文件大小不是充分资源边界；进入 OpenPyXL 前还需限制 ZIP 条目、单条目/总展开量、压缩比和工作表行列。
- Excel 解析使用 `read_only=True`、`data_only=True` 并在线程中执行；取消请求时等待线程结束后再关闭文件流。
- 正式导入直接读取 OSS 文件路径，不再把完整工作簿复制为 bytes；重复漏洞编号查询按 1000 条分批。
