# 第三条线历史 order 日志验收报告

| 项目 | 内容 |
| --- | --- |
| Feature | `zheng-protocol-interfaces-5-8-15-24-29-32` |
| 验证日期 | 2026-07-17 |
| 数据源 | 老系统 `_hub/docs/order.txt` 原始加密日志，只读 |
| 被测入口 | `POST /api/ministry/receive` |
| 解析结果 | `7 passed` |
| 系统结果 | `14 passed in 5.72s` |
| 测试线判定 | **PASS：当前行为与固化的成功/严格拒绝预期一致** |
| 兼容性判定 | **部分兼容：历史接口 5 两类样本和缺少 `reqAct` 的接口24样本被当前严格协议拒绝** |
| 性质 | 本地历史报文行为自证，不是生产环境部侧联合测试 |

- 命令与解释：[run-results.md](run-results.md)
- 原始文件库存：[source-index.json](source-index.json)
- 解析汇总：[summary.md](evidence/parse-final-20260717-r7/summary.md)
- 验收汇总：[summary.md](evidence/final-20260717-r7/acceptance-report/summary.md)
- 运行身份：[run-identity.json](evidence/final-20260717-r7/run-identity.json)
- 逐用例证据：[evidence](evidence/final-20260717-r7/evidence)
- 最终总体验证证据：[EVIDENCE.md](../../EVIDENCE.md)

## 简说

| 编号 | 验收项 | 当前预期 | 实测 | 判定 | 详细 |
| ---: | --- | --- | --- | --- | --- |
| 1 | 原始日志解析与库存 | 指纹、配对、去重和路由库存稳定 | 解析测试 `7 passed` | PASS | [查看](#source) |
| 2 | 本地 schema 前置 | 满足当前模型字段 | schema 检查通过 | PASS | [查看](#schema) |
| 3 | 接口 5 subtype 11 | 严格拒绝非整数 `tktSLA` | `statusCode=7`，有审计、无工单 | PASS / 不兼容 | [查看](#interface-5-11) |
| 4 | 接口 5 subtype 12 | 严格拒绝缺失 `tktSLA` | `statusCode=7`，有审计、无工单 | PASS / 不兼容 | [查看](#interface-5-12) |
| 5 | 接口 7 | ACK、审计、`task` 成功 | 实测一致 | PASS | [查看](#interface-7) |
| 6 | 接口 15 | ACK、审计、策略落库 | 实测一致 | PASS | [查看](#interface-15) |
| 7 | 接口 24 | 缺少必填 `reqAct` 时严格拒绝 | `statusCode=6`，错误为 `missing registerReqParams.reqAct` | PASS / 不兼容 | [查看](#interface-24) |
| 8 | 共享 307 路由 | 统一入口回归不破坏路由 | 审计和交互记录存在 | PASS | [查看](#route-307) |
| 9 | 6/8/29/30/31/32 | 仅有完整入站密文才可重放 | 原日志证据不足，不伪造 | NOT RUN | [查看](#evidence-only) |

### 测试结论

1. runner 使用采集环境协议密钥解包历史密文，并固定历史 caller `000000`；没有拿临时 fixture 密钥冒充历史环境。
2. `14 passed` 表示成功样本和预期拒绝样本都被准确识别，不能解释成去年报文全部成功。
3. 当前接口 5 对历史 `tktSLA` 的类型/必填差异、接口24对缺失 `reqAct` 都保持严格拒绝；本 feature 不为 `order.txt` 增加生产兼容分支。
4. 当前合法协议模板的 10 接口矩阵已独立达到 10/10，见[当前接口报告](../current-feature-system-matrix/ACCEPTANCE_REPORT.md)。

## 详细解释

<a id="source"></a>
### 1. 原始日志解析与库存

- 原始文件 SHA-256：`95f66648b5d13dde4d85185f2e290fa13b8bbb5705cfa167e33637d7bf3f2e35`。
- 纯解析模式不启动服务、不访问数据库，验证请求/响应区分、加密头配对、来源行号、内容 Hash 和去重。

<a id="schema"></a>
### 2. 本地数据库 schema

- 系统模式连接专用 `codex_zheng_system_test`，先检查 `work_order`、`task` 等当前业务字段。
- 数据库连接、schema 不满足时测试直接失败，不把环境错误归为协议结果。

<a id="interface-5-11"></a>
### 3. 接口 5 subtype 11

- 历史样本使用浮点 `tktSLA`；当前协议模型要求整数。
- 实测解密、验签和路由后返回 `statusCode=7`，审计记录明确错误，未落错误工单。

<a id="interface-5-12"></a>
### 4. 接口 5 subtype 12

- 历史样本缺少当前必填 `tktSLA`。
- 实测同样严格拒绝并保留审计；这是已知兼容性边界，不是测试失败。

<a id="interface-7"></a>
### 5. 接口 7

- 历史预警任务密文成功进入当前统一入口。
- 实测 ACK 成功、审计 `responded`、`task` 存在对应 orderID。

<a id="interface-15"></a>
### 6. 接口 15

- 历史策略协商密文成功处理。
- 实测 ACK、审计和 `policy_negotiation` 记录一致。

<a id="interface-24"></a>
### 7. 接口 24

- 历史样本缺少当前协议必填的 `registerReqParams.reqAct`。
- 实测返回 `statusCode=6`、`missing registerReqParams.reqAct`，审计准确记录拒绝，不执行设备动作。

- 历史样本包含设备 Hash/IP，但缺少当前必填动作字段；当前实现保持严格拒绝，不应用默认动作。
- 本样本只证明拒绝结果和审计记录符合固化预期，不扩大为完整设备管理验收。

<a id="route-307"></a>
### 8. 共享路由 307

- 该场景只证明统一入口重构没有破坏历史 307 报文的解密、路由和交互记录。
- 不用单条历史样本替代接口 17/18/19/21/22 的完整当前协议矩阵。

<a id="evidence-only"></a>
### 9. 仅证据接口

- 接口 6、8、29、30、31、32 在日志中没有可信完整入站请求体。
- 测试线保留库存说明，不拼装、重签或修改 orderID 后冒充历史原始请求。
