# 第三条线测试验收报告

| 项目 | 内容 |
| --- | --- |
| Feature | `zheng-protocol-interfaces-5-8-15-24-29-32` |
| 验证日期 | 2026-07-12 |
| 测试线 | 第三条线：老系统 `order.txt` 真实历史密文系统重放 |
| 被测入口 | `POST /api/ministry/receive` |
| 被测环境 | 当前 feature 后端 + 本地生产脱库 PostgreSQL + 本地 Redis |
| 验证性质 | 本地历史报文兼容性自证，不是生产环境部侧联合测试 |
| 总体判定 | **FAIL：不满足“去年部侧报文全部原样兼容”验收标准** |
| pytest 结果 | `10 passed, 3 failed in 6.66s` |

## 简说

| 编号 | 验收项 | 历史样本 | 预期 | 实测 | 判定 | 详细证据 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 原始日志指纹、解析、去重和路由库存 | `order.txt` | 解析结果与固化库存一致 | 713 条唯一完整加密请求，解析测试 6/6 通过 | PASS | [查看](#case-source-inventory) |
| 2 | 本地数据库 schema 前置 | 当前生产脱库 | 满足当前模型字段要求 | schema 检查通过 | PASS | [查看](#case-schema) |
| 3 | 接口 5，子类型 11 | `1-11-2002986485929869312` | `statusCode=0`，生成 `work_order` | `statusCode=7`，`malformed vulTktReqParams.tktSLA`，无业务记录 | **FAIL / P1** | [查看](#case-interface-5-11) |
| 4 | 接口 5，子类型 12 | `1-12-1987677984040542208` | `statusCode=0`，生成 `work_order` | `statusCode=7`，`malformed vulTktReqParams.tktSLA`，无业务记录 | **FAIL / P1** | [查看](#case-interface-5-12) |
| 5 | 接口 7 | `2-101-2002901443840909312` | ACK、审计、`task` 全部成功 | `statusCode=0`，审计 `responded`，业务记录 1 条 | PASS | [查看](#case-interface-7) |
| 6 | 接口 15 | `2-302-1966384408126693376` | ACK、审计、`policy_negotiation` 全部成功 | `statusCode=0`，审计 `responded`，业务记录 1 条 | PASS | [查看](#case-interface-15) |
| 7 | 接口 24 | `2-309-2002901329453850624` | `statusCode=0`，执行设备指令 | `statusCode=6`，缺少 `registerReqParams.reqAct` | **FAIL / P1** | [查看](#case-interface-24) |
| 8 | 共享入口 307 回归 | `2-307-2064919142532014080` | 入口重构未破坏既有路由 | `statusCode=0`，审计 `responded`，业务记录 1 条 | PASS | [查看](#case-shared-307) |
| 9 | 接口 6、8、29、30、31、32 历史原样重放 | `order.txt` 证据 | 需要完整入站请求体 | 原日志只有出站头或响应，不能构造原样入站重放 | NOT RUN | [查看](#case-evidence-only) |

### 测试结论

1. 第三条线的测试工具、原始文件识别、流式解析、加密头与报文配对、数据库 schema 检查均正常。
2. 6 个可执行真实 HTTP 重放场景中，接口 7、15、共享 307 三个场景通过；接口 5 的两个子类型和接口 24 三个场景失败。
3. 失败均发生在报文成功解密、验签和路由之后，属于当前生产行为与去年真实字段结构不兼容，不是测试脚本、网络或数据库连接故障。
4. 当前协议模板的全 feature 系统矩阵已独立达到 10/10，见[当前协议全接口报告](../current-feature-system-matrix/README.md)。该结论不能替代第三条线的历史兼容性失败，也不与其矛盾。
5. 若项目验收标准包含“去年部侧报文无需调整即可重放”，当前版本不得判定通过。

## 详细解释

<a id="case-source-inventory"></a>
### 1. 原始日志与解析库存

- 原始文件：`D:/work/multi-feature_cheng/_hub/docs/order.txt`，测试过程只读，未修改。
- 文件大小：`46,333,559` bytes；行数：`5,931`。
- SHA-256：`95f66648b5d13dde4d85185f2e290fa13b8bbb5705cfa167e33637d7bf3f2e35`。
- 解析得到：713 条唯一完整加密请求、175 条完整加密响应；历史响应中 `statusCode=0` 有 173 条，`statusCode=15` 有 2 条。
- 可重放 route 库存：`1-11=9`、`1-12=4`、`2-101=10`、`2-302=32`、`2-309=12`；共享回归 `2-307=109`。
- 证据：[source-index.json](source-index.json)、[pytest 摘要](evidence/summary.md)、[机器结果](evidence/manifest.json)。
- 结论：原始文件指纹和固化库存一致，解析与用例选择链路通过。

<a id="case-schema"></a>
### 2. 本地数据库 schema 前置

- 测试对象为本地生产脱库 PostgreSQL，连接由 `.env.dev.local` 提供。
- 测试先检查当前业务模型需要的 `work_order`、`task` 等列，避免把 schema 缺列误判为报文兼容问题。
- 实测 schema 检查通过。
- 证据：[schema 查询结果](evidence/schema/01_local_schema_result.json)。

<a id="case-interface-5-11"></a>
### 3. 接口 5，子类型 11

- 原始定位：`order.txt` 第 2308 行；orderID=`1-11-2002986485929869312`。
- 历史明文中的 `vulTktReqParams` 没有当前实现要求的合法整数 `tktSLA`。
- 预期：HTTP 200、`statusCode=0`、审计成功并创建 `work_order`。
- 实测：HTTP 200，`statusCode=7`、`statusText=参数解码错误`，inner ACK 为 `malformed vulTktReqParams.tktSLA`；审计记录存在，`work_order` 为 0 条。
- 输入：[原始请求](evidence/interface-5-subtype-11/01_historical_request.json)。
- 输出：[HTTP 响应](evidence/interface-5-subtype-11/02_http_response.json)、[审计证据](evidence/interface-5-subtype-11/03_audit_database_result.json)、[业务证据](evidence/interface-5-subtype-11/04_business_database_result.json)。
- 判定：**FAIL / P1**，历史接口 5 请求不能原样形成工单闭环。

<a id="case-interface-5-12"></a>
### 4. 接口 5，子类型 12

- 原始定位：`order.txt` 第 5649 行；orderID=`1-12-1987677984040542208`。
- 历史报文缺少 `vulTktReqParams.tktSLA`，当前实现将其作为必填整数校验。
- 实测：HTTP 200，`statusCode=7`，inner ACK 为 `malformed vulTktReqParams.tktSLA`；审计记录存在，`work_order` 为 0 条。
- 输入：[原始请求](evidence/interface-5-subtype-12/01_historical_request.json)。
- 输出：[HTTP 响应](evidence/interface-5-subtype-12/02_http_response.json)、[审计证据](evidence/interface-5-subtype-12/03_audit_database_result.json)、[业务证据](evidence/interface-5-subtype-12/04_business_database_result.json)。
- 判定：**FAIL / P1**。

<a id="case-interface-7"></a>
### 5. 接口 7

- 原始定位：`order.txt` 第 2191 行；orderID=`2-101-2002901443840909312`。
- 实测：完整历史密文成功解密、验签、路由；HTTP 200、`statusCode=0`、审计状态 `responded`，`task` 存在 1 条同 orderID 记录。
- 输入：[原始请求](evidence/interface-7/01_historical_request.json)。
- 输出：[HTTP 响应](evidence/interface-7/02_http_response.json)、[审计证据](evidence/interface-7/03_audit_database_result.json)、[业务证据](evidence/interface-7/04_business_database_result.json)。
- 判定：PASS。

<a id="case-interface-15"></a>
### 6. 接口 15

- 原始定位：`order.txt` 第 1706 行；orderID=`2-302-1966384408126693376`。
- 实测：HTTP 200、`statusCode=0`、审计状态 `responded`，`policy_negotiation` 存在 1 条同 orderID 记录。
- 输入：[原始请求](evidence/interface-15/01_historical_request.json)。
- 输出：[HTTP 响应](evidence/interface-15/02_http_response.json)、[审计证据](evidence/interface-15/03_audit_database_result.json)、[业务证据](evidence/interface-15/04_business_database_result.json)。
- 判定：PASS。

<a id="case-interface-24"></a>
### 7. 接口 24

- 原始定位：`order.txt` 第 2116 行；orderID=`2-309-2002901329453850624`。
- 历史 `registerReqParams` 只有 `devHash/devIp`；当前实现还要求必填 `reqAct`。
- 实测：HTTP 200，`statusCode=6`、`statusText=无必选参数`，inner ACK 为 `missing registerReqParams.reqAct`；未执行设备指令。
- 输入：[原始请求](evidence/interface-24/01_historical_request.json)。
- 输出：[HTTP 响应](evidence/interface-24/02_http_response.json)、[审计证据](evidence/interface-24/03_audit_database_result.json)。
- 判定：**FAIL / P1**，去年接口 24 报文不能原样兼容当前字段要求。

<a id="case-shared-307"></a>
### 8. 共享入口 307 回归

- 原始定位：`order.txt` 第 35 行；orderID=`2-307-2064919142532014080`。
- 目的：验证本 feature 对统一入口、解密、验签、路由和 ACK 的重构没有破坏既有 307 路由。
- 实测：HTTP 200、`statusCode=0`、审计状态 `responded`，`test_data_interaction` 存在 1 条业务记录。
- 输入：[原始请求](evidence/shared-route-307/01_historical_request.json)。
- 输出：[HTTP 响应](evidence/shared-route-307/02_http_response.json)、[审计证据](evidence/shared-route-307/03_audit_database_result.json)、[业务证据](evidence/shared-route-307/04_business_database_result.json)。
- 判定：PASS，但只证明共享入口和该历史 307 样本，不扩大为接口 17-22 全部历史场景通过。

<a id="case-evidence-only"></a>
### 9. 仅有历史证据、无法原样重放的接口

- 接口 6、8、29、30、31、32 在 `order.txt` 中缺少完整入站请求体，只有出站头、响应或不完整片段。
- 第三条线不伪造缺失报文，因此这些接口标记为 NOT RUN，不写成 PASS。
- 当前协议行为由[当前协议全接口系统矩阵](../current-feature-system-matrix/README.md)验证；历史兼容性仍需项目组提供完整历史入站报文后才能判断。

## 验收建议

| 验收目标 | 建议 |
| --- | --- |
| 当前 2025 V2.2 协议模板下的本地功能 | 参考当前协议 10/10 报告，可继续前后端联调 |
| 去年部侧接口 5/24 报文原样重放 | 当前不通过；需要产品/协议负责人决定兼容旧字段还是要求对端更新报文 |
| 接口 6、8、29、30、31、32 历史兼容性 | 当前证据不足；需要完整历史入站报文 |
| 生产部署结论 | 本报告不能替代生产环境部署、前端闭环验收或真实部侧联合测试 |

## 执行与证据

- 精确命令与运行轨迹：[run-results.md](run-results.md)。
- pytest 人读结果：[evidence/summary.md](evidence/summary.md)。
- pytest 机器结果：[evidence/manifest.json](evidence/manifest.json)。
- 后端运行日志：[evidence/backend.stdout.log](evidence/backend.stdout.log)。
- 第三条线说明：[README.md](README.md)。
