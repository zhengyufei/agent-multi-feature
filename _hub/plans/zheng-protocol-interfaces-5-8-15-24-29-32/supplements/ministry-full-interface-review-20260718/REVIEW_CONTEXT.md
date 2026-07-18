# Full Interface Review Context

## 固定范围

- 协议接口：1-33。
- 共享链路：认证、统一入口、加密、路由、ACK、审计、幂等、工单任务、文件OSS、测试数据、注册设备、统计、时间与日志。
- 工程：`vul`、`cheng-mock-suite`、`cheng-acceptance-tests`。
- 前端边界：只审计后端提供的浏览器业务API，不修改前端代码。
- 分支：`codex/20260718/zheng-ministry-full-interface-review`。

## Reviewer固定职责

- Reviewer A：协议、方向、字段、业务闭环、前后端契约。
- Reviewer B：事务、并发、持久化、幂等、租约、重试和回归。
- Reviewer C：安全、运维、可观测性、资源限制、测试Oracle和证据。
- Reviewer A：`019f73ff-97ea-7f03-97e4-774c58666955`（Lovelace）。
- Reviewer B：`019f73ff-ab8b-7360-82b9-13eb4be688e0`（Feynman）。
- Reviewer C：`019f73ff-d0e8-7f23-b626-4c0d78ffdb38`（Avicenna）。
- 上述三名reviewer在轮次间复用，不重新创建；只有agent不可用时才替换。

## 已知环境事实

- Python：`features/zheng-protocol-interfaces-5-8-15-24-29-32/.venv/Scripts/python.exe`。
- PG目标：`127.0.0.1:5432`，数据库`codex_zheng_full_review`；只允许loopback和`codex_*`数据库。
- 2026-07-18合并后全量测试前313项通过，随后Docker承载的`54321`先拒绝SSL upgrade再停止监听。根因是`com.docker.service`停止且当前终端不能控制该服务，不是生产断言失败。
- 本机原生PostgreSQL 18.4在`5432`可用；已创建专用库并用统一runner验证PG聚焦用例`1 passed, 2 warnings in 3.53s`。
- 2026-07-18 fresh 基线：Backend `1418 passed, 14 skipped`，Mock `373 passed`，Acceptance `345 passed, 49 skipped`。
- 本地安全软件曾误删 Acceptance 系统 runner 契约测试；已从 HEAD 恢复并完成干净复跑。后续若出现无断言摘要的 `Bad file descriptor` 或运行至 100% 却退出 1，先检查文件隔离和仓库完整性，不重复修改测试或生产代码。
- 长测试前必须先跑单个PG用例；不得依赖ambient `DB_*`或`.env.dev`。
- Managed runner 需要完整业务库，Backend pytest 的按需建表库不能替代。当前系统库为从本地 `vul` 克隆并执行两份 feature 升级脚本得到的 `codex_zheng_full_system`。
- 本机 Redis 容器映射为 `127.0.0.1:16379`，不是默认 `6379`。端口错误会造成接口2认证成功但 token 无法缓存，随后所有主动上报统一报 `Authorization=None`；该现象是环境配置问题。
- Redis 容器要求密码 `planx-local-only`；系统测试专用、未跟踪的 `.env.system.full-review.local` 同时设置端口和密码。缺少密码与端口错误表现相同，均不得归为生产业务缺陷。
- 克隆库中的历史 `test_data_interaction.status=0` 会被启动 worker 认领，触发数据库 guard。系统测试前只在专用克隆中把历史待处理行固定为终态，不能修改共享或生产脱库。
- Managed 健康检查超时必须记录最后一次 HTTP 状态、响应体或连接异常，不能只保留“timed out”。
- 2026-07-19 最终 fresh 自动化结果：Backend `1485 passed, 14 skipped, 2 warnings`；Mock `423 passed`；Acceptance `382 passed, 53 skipped`；current managed HTTP+PG `22 passed`（run ID `20260719_003508_35744_388967900`）；additional managed HTTP+PG `94 passed`（run ID `20260719_003004_1808_266768200`）。
- additional 首轮 final 复跑为 `91 passed, 1 failed`，唯一失败是 mock 未登记接口25的 `business201_failure` 故障场景；补齐映射及契约测试后完整矩阵 `92 passed`。Acceptance 健康检查诊断曾假定测试 double 必有 `response.text`，已兼容只有 `json()` 的轻量响应并由全量 `367 passed` 验证。
- 生产改动范围（排除历史测试夹具）的 Ruff 检查为 `All checks passed`；三个仓库 `git diff --check` 无空白错误。
- Mock必须同时接受生产配置的四类正式出口：`/provinceAPI/provisionOrderMiit`、`/provinceAPI/deviceManagementMiit`、`/provinceAPI/businessStatistics`、`/provinceAPI/fileMiit`；只监听通用`/ministry/*`会制造出站404假失败。
- 接口14系统夹具必须满足生产schema：`vulInfoLst`为列表、已修复状态使用协议原因、`logNum>=0`。接口23的`engType`是协议位掩码，不是逗号列表原样透传。
- Windows CIM 子进程枚举仅用于附加核验；若查询超时但 `taskkill /T` 成功且父进程确认退出，不把环境抖动记为业务失败。CIM 查询失败且 `taskkill /T` 非零时 fail-closed；父进程、本轮已枚举子进程或清理目录残留仍严格失败，并用进程启动时间排除旧 PID 复用误报。
- Current managed 只启动真实 Backend、Redis 和 PostgreSQL，不启动出站 Mock；Additional managed 才覆盖生产四类出站路径和真实 Mock。
- 不为Windows长路径、密钥profile、Docker停止或测试等待窗口修改生产协议兼容逻辑。

## 沿用的项目约束

- 协议数字集中定义，不散落在调用点；普通索引和计数不做过度常量化。
- 使用f-string；不新增`.format()`、`%s`格式化或U16可读字符串。
- 注释优先中文。
- 新增或修改的PostgreSQL naive业务时间保存Asia/Shanghai墙上时间。
- 项目要求保留完整业务报文便于重放，但Authorization、Cookie、accessToken、SM2/SM4密钥和认证头不得记录。
- 旧`order.txt`和Apifox材料只作为独立历史回放，不驱动生产兼容分支。

## Stop条件

最新完整一轮没有新增或未解决P0/P1/P2。测试绿色不能替代review结论；P3必须裁定和记录，但不单独驱动下一轮。
