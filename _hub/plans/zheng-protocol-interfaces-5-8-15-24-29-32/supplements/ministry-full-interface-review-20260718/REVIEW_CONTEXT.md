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
- Reviewer agent ID：在第一轮创建后写入，不在轮次间替换。

## 已知环境事实

- Python：`features/zheng-protocol-interfaces-5-8-15-24-29-32/.venv/Scripts/python.exe`。
- PG目标：`127.0.0.1:54321`，只允许`codex_*`数据库。
- 2026-07-18合并后全量测试前313项通过，随后PG先拒绝SSL upgrade再停止监听；这是本批次开始前的环境前置问题，尚未形成生产缺陷结论。
- 长测试前必须先跑单个PG用例；不得依赖ambient `DB_*`或`.env.dev`。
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
