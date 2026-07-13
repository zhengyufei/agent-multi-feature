# 运行结果

## 环境

- 日期：2026-07-12
- 后端：当前 `vul` feature 分支，Uvicorn `http://127.0.0.1:8002`
- 配置：`ENV_FILE=.env.dev.local`，`SCHEDULER_ENABLED=false`
- PostgreSQL：`127.0.0.1:5432`，数据库 `vul`
- Redis：`127.0.0.1:6379`
- 原始日志：`D:/work/multi-feature_cheng/_hub/docs/order.txt`
- 原始日志 SHA-256：`95f66648b5d13dde4d85185f2e290fa13b8bbb5705cfa167e33637d7bf3f2e35`

## 执行轨迹

本次验收使用以下命令重新运行，不沿用旧 pytest 结果：

```powershell
& '..\.venv\Scripts\python.exe' tools\run_historical_order_log_replay.py `
  --mode system `
  --source 'D:\work\multi-feature_cheng\_hub\docs\order.txt' `
  --backend-url http://127.0.0.1:8002 `
  --env-file '..\vul\backend\.env.dev.local' `
  --report-dir 'reports\historical_order_acceptance_20260712'
```

精确结果：

```text
collected 13 items
tests/blackbox/ministry/test_historical_order_log_parser.py ......
tests/scenario/ministry/test_historical_order_log_replay.py .FF..F.
3 failed, 10 passed in 6.66s
```

1. 解析测试：`6 passed`，确认流式解析、请求/响应区分、加密头配对、去重、来源哈希和路由库存。
2. 本地生产脱库 schema 前置测试：`1 passed`。
3. 真实 HTTP 重放：接口 7、15、共享 307 通过；接口 5 子类型 11/12 和接口 24 失败。
4. 完整 pytest 输出见 [summary.md](evidence/summary.md) 和 [manifest.json](evidence/manifest.json)。

## 发现的问题

### P1：接口 5 不兼容去年真实工单参数

- 子类型 11：历史样本的 `vulTktReqParams.tktSLA` 使用浮点数 `1.0`，当前代码要求 `type(value) is int`。
- 子类型 12：历史样本没有 `tktSLA`，当前代码把它列为必选字段。
- 实测：HTTP 200，但外层和 inner ACK 均为 `statusCode=7`、`参数解码错误`；没有 `work_order` 业务记录。
- 影响：运维按去年部侧数据原样重放时，接口 5 无法形成产品漏洞工单闭环。

### P1：接口 24 不兼容去年真实设备指令结构

- 去年所有完整 `2-309` 样本均为 `registerReqParams={devHash, devIp}`。
- 当前代码要求 `engHash`（兼容读取 `devHash`）以及必填 `reqAct`；历史样本没有 `reqAct`。
- 实测：HTTP 200，返回 `statusCode=6`、`missing registerReqParams.reqAct`，未执行设备指令。

### P1：本地/部署数据库升级脚本存在结构漂移风险

- 初始本地库缺少 `work_order` 4 列和 `task` 5 列，导致接口 5/7 在业务查询阶段返回 133。
- `work_order` 的补列语句已出现在 `backend/sql/vul.sql`；`task` 新字段主要存在于建表定义，对已有数据库未看到对应 `ALTER TABLE ... ADD COLUMN IF NOT EXISTS`。
- 本轮只在本地库补齐字段以继续验证，没有修改生产仓 SQL；上线前必须核对生产库实际列和手工 SQL。

## 通过项

- 接口 7：真实密文成功解密、验签、路由，响应 `statusCode=0`，审计为 `responded`，`task` 中存在相同 `order_id`。
- 接口 15：真实密文成功处理，`policy_negotiation` 和审计均有对应记录。
- 307 回归：真实密文进入当前统一入口和 `test_data_interaction`；该历史 `tstType` 按当前业务能力记录处理结果，不把它夸大为接口 17-22 全量成功。
- 本地 schema 检查：补齐后测试通过，证据中列出当前代码要求的字段。

## 生产代码状态

本次第三条线报告生成没有为通过测试而修改 `vul` 生产代码。被测工作区已包含接口 31 协议时间边界修复，但 `order.txt` 没有接口 31 完整入站请求体，因此第三条线不对该修复作历史兼容性声明。上述三个失败代表本次运行时当前代码对去年接口 5/24 报文的实际处理结果。
