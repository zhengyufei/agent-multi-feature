# 追加部侧接口本地模拟与系统验收报告

- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- 追加范围: 接口 3、4、11、12、17、18、19、21、22、26、27
- 回归范围: 原 feature 的接口 5、6、7、8、15、24、29、30、31、32，以及共享统一入口、文件通道、加密和审计链路
- 验证日期: 2026-07-17
- 验证性质: 本地真实 HTTP + 真实加密 + 本地 PostgreSQL + mock 的系统级自证
- 边界: 本报告不等同于生产环境上线验证，也不等同于工信部真实联合调试
- 前端统一文档: [URL_REQUEST_RESPONSE.md](../../frontend-business-api/URL_REQUEST_RESPONSE.md)
- 追加接口分项附录: [FRONTEND_INTEGRATION_GUIDE.md](FRONTEND_INTEGRATION_GUIDE.md)
- 运维文档: [OPS_INTERFACE_GUIDE.md](OPS_INTERFACE_GUIDE.md)
- 命令与结果: [run-results.md](run-results.md)
- 协议依据: [工信部接口示例 2025 V2.2 解析稿](docs/ministry-protocol-v2.2-parsed.md)
- 系统矩阵原始汇总: [system-matrix-summary.md](docs/system-matrix-summary.md)
- Review 问题摘要: [REVIEW_FINDINGS_SUMMARY.md](REVIEW_FINDINGS_SUMMARY.md)
- 最终总体验证证据: [EVIDENCE.md](../../EVIDENCE.md)

## 简说

| 接口 | 方向与业务 | 本地闭环 | Request / Response | 系统证据 | 结果 |
| --- | --- | --- | --- | --- | --- |
| [3](#interface-3) | 部到省，系统漏洞工单下发 | 统一入口、DSL 匹配、工单及漏洞关联、页面读取/保存 | [request](requests/interface-03-subtype31-request.json) / [response](responses/interface-03-subtype31-response.json) | [observation](evidence/interface-03-subtype31-system-observation.json) | PASS |
| [4](#interface-4) | 省到部，系统漏洞工单回传 | 页面上报、四类 subtype、同序列关联、回执落库 | [41](requests/interface-04-subtype41-request.json) / [response](responses/interface-04-subtype41-response.json) | [41](evidence/interface-04-subtype41-system-observation.json) | PASS |
| [11](#interface-11) | 省到部，产品漏洞上传任务 | 创建/编辑任务、关联漏洞、文件先行、业务上报 | [request](requests/interface-11-request.json) / [response](responses/interface-11-response.json) | [observation](evidence/interface-11-system-observation.json) | PASS |
| [12](#interface-12) | 省到部，口令字典上传任务 | 创建/编辑任务、关联字典、文件先行、业务上报 | [request](requests/interface-12-request.json) / [response](responses/interface-12-response.json) | [observation](evidence/interface-12-system-observation.json) | PASS |
| [17](#interface-17) | 部到省，预警资产测试数据 | ACK、文件延迟到达、导入、失败替换、重试幂等 | [request](requests/interface-17-request.json) / [response](responses/interface-17-response.json) | [observation](evidence/interface-17-system-observation.json) | PASS |
| [18](#interface-18) | 部到省，VPT 系统漏洞测试数据 | ACK、文件延迟到达、导入、失败替换、重试幂等 | [request](requests/interface-18-request.json) / [response](responses/interface-18-response.json) | [observation](evidence/interface-18-system-observation.json) | PASS |
| [19](#interface-19) | 部到省请求，省到部导出台账日志 | ACK 后后台导出、文件上传、同记录重试 | [request](requests/interface-19-request.json) / [response](responses/interface-19-response.json) | [observation](evidence/interface-19-system-observation.json) | PASS |
| [21](#interface-21) | 部到省请求，省到部导出系统漏洞 | DSL 查询、后台导出、文件上传、同记录重试 | [request](requests/interface-21-request.json) / [response](responses/interface-21-response.json) | [observation](evidence/interface-21-system-observation.json) | PASS |
| [22](#interface-22) | 部到省请求，省到部组合导出 | 日志、配套数据、系统漏洞三类文件映射与上传 | [request](requests/interface-22-request.json) / [response](responses/interface-22-response.json) | [observation](evidence/interface-22-system-observation.json) | PASS |
| [26](#interface-26) | 省到部，台账统计上报 | 草稿、快照、租约、真实加密发送、回执 | [request](requests/interface-26-ctx0-request.json) / [response](responses/interface-26-ctx0-response.json) | [observation](evidence/interface-26-ctx0-system-observation.json) | PASS |
| [27](#interface-27) | 省到部，系统漏洞统计上报 | ctx 0/1/2/5/6、前置任务、文件先行、失败恢复 | [ctx2 request](requests/interface-27-ctx2-request.json) / [response](responses/interface-27-ctx2-response.json) | [ctx2](evidence/interface-27-ctx2-system-observation.json) | PASS |

系统矩阵 fresh 运行结果为 **90 passed**，run ID `20260717_063734_13648_574700300`，包含真实 FastAPI 服务、真实 mock HTTP 服务、真实 SM2/SM4 报文处理、本地 PostgreSQL 断言，以及接口 6 严格类型、字符串 ID 和路由一致性闭环。原始证据见 [本轮验收汇总](evidence/final-20260717-r14/acceptance-report/summary.md)，完整命令、三仓回归与 review 结论见 [run-results.md](run-results.md)。

## 详细解释

<a id="interface-3"></a>
### 接口 3：系统漏洞工单下发

- 协议依据: [接口 3 原文](docs/ministry-protocol-v2.2-parsed.md#接口3系统漏洞排查验证修复核验工单请求)。
- 路由: 部侧加密报文进入 `POST /api/ministry/receive`，`orderType=1`，`orderSubType=31..34`。
- 业务结果: 持久化 `work_order`，解析 `vulInfoRange`，关联匹配的 `sys_vulnerability`，前端通过已有工单资源读取并保存处置结果。
- 系统场景: 非空系统漏洞种子、DSL 匹配、关系表断言、重复报文幂等、四类工单 subtype 合同校验。
- 输入与输出: [subtype 31 request](requests/interface-03-subtype31-request.json)、[response](responses/interface-03-subtype31-response.json)。
- 数据证据: [system observation](evidence/interface-03-subtype31-system-observation.json) 中包含明文业务输入、加密信封、ACK 和 PostgreSQL 行。
- 预期 / 实测: ACK `statusCode=0`，工单及关联记录唯一；实测一致。

<a id="interface-4"></a>
### 接口 4：系统漏洞工单结果回传

- 协议依据: [接口 4 原文](docs/ministry-protocol-v2.2-parsed.md#接口4系统漏洞排查验证修复核验工单回传)。
- 触发: 前端保存后调用 `POST /api/work-orders/{id}/report`；后端按接口 3 原始 19 位序列生成对应 `41..44` 回传。
- 业务结果: 组装 `comVulLst/instVulLst`、处置数量、原因槽位和扫描器信息，发送后保存原始请求、原始响应、状态和上报时间。
- 四类证据: [41](evidence/interface-04-subtype41-system-observation.json)、[42](evidence/interface-04-subtype42-system-observation.json)、[43](evidence/interface-04-subtype43-system-observation.json)、[44](evidence/interface-04-subtype44-system-observation.json)。
- Request / Response: [41](requests/interface-04-subtype41-request.json) / [response](responses/interface-04-subtype41-response.json)，[42](requests/interface-04-subtype42-request.json) / [response](responses/interface-04-subtype42-response.json)，[43](requests/interface-04-subtype43-request.json) / [response](responses/interface-04-subtype43-response.json)，[44](requests/interface-04-subtype44-request.json) / [response](responses/interface-04-subtype44-response.json)。
- 预期 / 实测: subtype、19 位序列、非空漏洞结果和回执落库一致；实测通过。

<a id="interface-11"></a>
### 接口 11：产品漏洞上传任务

- 协议依据: [接口 11 原文](docs/ministry-protocol-v2.2-parsed.md#接口11产品漏洞上传任务)。
- 前端链路: `POST /api/tasks/report/product-vul` 创建任务，`PUT /api/tasks/{id}` 保存，关联接口维护产品漏洞，`POST /api/tasks/{id}/report` 上报。
- 顺序: POC 等文件通过部侧文件地址先完成上传，随后发送 `orderSubType=104` 业务报文。
- 输入 / 输出: [request](requests/interface-11-request.json)、[response](responses/interface-11-response.json)。
- 证据: [system observation](evidence/interface-11-system-observation.json) 同时记录页面 API 结果、部侧 mock 回执、任务行和请求/响应快照。
- 预期 / 实测: 文件先于业务报文、任务状态完成、重复触发不产生第二次成功上传；实测一致。

<a id="interface-12"></a>
### 接口 12：口令字典上传任务

- 协议依据: [接口 12 原文](docs/ministry-protocol-v2.2-parsed.md#接口12口令字典上传任务)。
- 前端链路: `POST /api/tasks/report/pwd-dict` 创建任务，关联口令字典，保存后由 `POST /api/tasks/{id}/report` 上报。
- 顺序: 字典文件先上传，再发送 `orderSubType=105` 业务报文；租约覆盖网络阶段，明确区分 rejected、failed 和 uncertain。
- 输入 / 输出: [request](requests/interface-12-request.json)、[response](responses/interface-12-response.json)。
- 证据: [system observation](evidence/interface-12-system-observation.json)。
- 预期 / 实测: 关联字典数量、文件先行、任务状态和回执一致；实测通过。

<a id="interface-17"></a>
### 接口 17：预警资产测试数据下发

- 协议依据: [接口 17 原文](docs/ministry-protocol-v2.2-parsed.md#接口17测试数据1-预警资产数据下发)。
- 路由: `dataType=2,dataSubType=307,tstType=1` 进入统一入口并先返回 ACK；业务文件允许在 8 小时内补达。
- 业务结果: 记录 `test_data_interaction`，文件到达后后台导入 `warning_asset`，重复 ACK、重复分片和 retry 不重复建业务行。
- 输入 / 输出: [request](requests/interface-17-request.json)、[response](responses/interface-17-response.json)。
- 证据: [system observation](evidence/interface-17-system-observation.json) 及 [system matrix summary](docs/system-matrix-summary.md) 中两种到达顺序、无效文件替换和自动重导场景。
- 预期 / 实测: ACK、延迟文件、导入和同记录重试均收敛；实测通过。

<a id="interface-18"></a>
### 接口 18：VPT 系统漏洞定级数据下发

- 协议依据: [接口 18 原文](docs/ministry-protocol-v2.2-parsed.md#接口18测试数据2-vpt系统漏洞定级数据下发)。
- 路由: `dataType=2,dataSubType=307,tstType=2`；同接口 17 使用 ACK 后延迟文件处理。
- 业务结果: 文件完成后解析系统漏洞集合并按协议 ID 幂等写入，保留导入摘要、错误和重试证据。
- 输入 / 输出: [request](requests/interface-18-request.json)、[response](responses/interface-18-response.json)。
- 证据: [system observation](evidence/interface-18-system-observation.json)。
- 预期 / 实测: 两种文件到达顺序、坏文件替换、自动重导和重复请求均通过。

<a id="interface-19"></a>
### 接口 19：台账日志查询与导出

- 协议依据: [接口 19 原文](docs/ministry-protocol-v2.2-parsed.md#接口19测试数据3-漏管台账日志查询请求)。
- 路由: 入站请求先 ACK，后台按 `procTime/orderIDLst/logType` 生成平台日志和配套数据文件，再通过文件通道上报。
- 文件映射: `svcType=11` 平台日志，`svcType=13` 日志配套数据。
- 输入 / 输出: [request](requests/interface-19-request.json)、[response](responses/interface-19-response.json)。
- 证据: [system observation](evidence/interface-19-system-observation.json) 包含导出成员、SHA-256、上传阶段和 PostgreSQL 状态。
- 预期 / 实测: ACK 后异步完成，同一 interaction retry 进入新的尝试周期而不复制业务行；实测通过。

<a id="interface-21"></a>
### 接口 21：系统漏洞查询与导出

- 协议依据: [接口 21 原文](docs/ministry-protocol-v2.2-parsed.md#接口21测试数据5-系统漏洞查询)。
- 业务结果: 严格解析白名单 DSL，查询系统漏洞，冻结导出制品，上传 `svcType=12` 系统漏洞文件。
- 输入 / 输出: [request](requests/interface-21-request.json)、[response](responses/interface-21-response.json)。
- 证据: [system observation](evidence/interface-21-system-observation.json)。
- 预期 / 实测: 查询、导出、文件上传、状态和 retry 证据一致；实测通过。

<a id="interface-22"></a>
### 接口 22：系统漏洞组合查询与导出

- 协议依据: [接口 22 原文](docs/ministry-protocol-v2.2-parsed.md#接口22测试数据6-系统漏洞组合查询)。
- 业务结果: 组合导出至少包含平台日志和日志配套数据；有匹配漏洞时同时包含 `svcType=12` 系统漏洞文件。
- 输入 / 输出: [request](requests/interface-22-request.json)、[response](responses/interface-22-response.json)。
- 证据: [system observation](evidence/interface-22-system-observation.json)。
- 争议说明: 协议正文示例与文件映射表存在口径差异，本实现按映射表固定系统漏洞文件为 `svcType=12`，并用合同测试防止漂移。
- 预期 / 实测: 三类文件、成员摘要、文件先行与最终状态一致；实测通过。

<a id="interface-26"></a>
### 接口 26：台账统计表上报

- 协议依据: [接口 26 原文](docs/ministry-protocol-v2.2-parsed.md#接口26台账统计表上报)。
- 前端链路: 统计资源 `POST/GET/PUT /api/miit-report/statistics/...` 创建、读取和编辑，`POST /api/miit-report/statistics/26/{id}/report` 上报。
- 业务结果: 事务内锁定记录并生成快照，使用 fencing token 和租约防止重复并发发送，保存完整请求、回执和阶段证据。
- 输入 / 输出: [request](requests/interface-26-ctx0-request.json)、[response](responses/interface-26-ctx0-response.json)。
- 证据: [system observation](evidence/interface-26-ctx0-system-observation.json)。
- 预期 / 实测: `dataSubType=202,ctxCode=0`，统计快照、回执和状态完成；实测通过。

<a id="interface-27"></a>
### 接口 27：系统漏洞表上报

- 协议依据: [接口 27 原文](docs/ministry-protocol-v2.2-parsed.md#接口27系统漏洞表上报常态化上报)。
- 前端链路: 与接口 26 共用统计资源，使用 `interface_no=27`。
- ctx 覆盖: `0`、`1`、`2`、`5`、`6`；需要文件的上下文执行接口 11 前置任务、制品冻结、文件先行、业务报文和回执持久化。
- 代表输入 / 输出: [ctx2 request](requests/interface-27-ctx2-request.json)、[ctx2 response](responses/interface-27-ctx2-response.json)。
- 全部上下文证据: [ctx0](evidence/interface-27-ctx0-system-observation.json)、[ctx1](evidence/interface-27-ctx1-system-observation.json)、[ctx2](evidence/interface-27-ctx2-system-observation.json)、[ctx5](evidence/interface-27-ctx5-system-observation.json)、[ctx6](evidence/interface-27-ctx6-system-observation.json)。
- 失败恢复: 系统矩阵注入接口 11 前置失败和文件失败，确认重试后不产生重复成功上传。
- 预期 / 实测: 五种上下文、文件顺序、失败恢复、租约和回执均一致；实测通过。

## 共同验证

1. 统一入口校验外层 `orderID` 与内层一级/二级类型一致，并使用真实 SM2/SM4 加解密。
2. 文件场景校验 `/api/ministry/file` 分片、认证标签、解压、成员映射、摘要和重复分片。
3. 入站接口校验 ACK、业务落库和幂等；出站接口校验页面资源、真实 mock HTTP、回执及失败分类。
4. 后台任务使用持久化租约、尝试次数和可恢复状态；系统矩阵结束后仅按本次运行所有权清理数据。
5. 原接口 5/6/7/8/15/24/29/30/31/32 使用独立 current-feature matrix 回归，历史 `order.txt` 使用独立 replay 线，未与追加接口样例混合。

## 结论边界

- 本地证据证明当前代码在给定协议样例、真实加密、本地 PostgreSQL 和 mock 部侧服务下完成预期闭环。
- 本地证据不能证明测试环境网络、生产密钥、工信部真实服务、运维部署顺序或真实前端页面已经完成联合验收。
- 部署前仍需执行旧库升级 SQL、配置并核对部侧公钥指纹、重启后端，并按 [OPS_INTERFACE_GUIDE.md](OPS_INTERFACE_GUIDE.md) 做目标环境 smoke test。
