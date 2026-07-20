# 当前代码接口基线文档格式重排设计

## 目标

在不修改现有 `URL_REQUEST_RESPONSE.md` 的前提下，新建一份只描述当前代码已实现接口的前后端对接文档。新文档采用 `_hub/docs/平台接口文档.md` 的表达方式，解决原文档层级不清楚、中文说明不足、请求与响应示例不易阅读的问题。

## 输入与事实边界

- 内容基线：`_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/URL_REQUEST_RESPONSE.md`。
- 格式参考：`_hub/docs/平台接口文档.md`。
- 事实校验：`features/zheng-device-management/vul` 的 `master@68b615a` 后端路由、schema 和 service。
- 原文档保持原样，不重命名、不改写、不删除。
- 新文档只写当前代码已经存在的业务 URL 和实际契约，不写产品匹配结论、缺口分析、建议 URL 或未来字段。

## 交付文件

新建：

`_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/CURRENT_CODE_API_GUIDE.md`

该文件作为后续产品匹配和契约调整的“初始代码基线版本”。已有 `FRONTEND_PRODUCT_API_GUIDE.md` 与 `PRIORITY_TABS_API_GAPS.md` 暂不改动，它们不作为本步骤的事实来源。

## 文档结构

1. 文档用途、代码基线和阅读说明。
2. 按业务模块排列的接口目录。
3. 每个接口按固定卡片格式展开：
   - 中文接口名称；
   - Method 与 URL；
   - 功能说明；
   - 路径、查询、请求体参数中文表格；
   - 请求示例；
   - 响应字段中文表格；
   - 带中文注释的 `jsonc` 响应示例；
   - 可直接复制的合法 JSON；
   - 当前实现中的状态码、枚举或使用备注。
4. 公共响应格式、通用错误码和枚举说明。

业务模块沿用当前代码资源边界，包括工单、任务、策略协商、安全设备指令、平台事件、平台状态、平台日志、平台文件、测试数据交互和统计资源。

## 内容转换规则

- 只做结构重排、中文释义补充和示例排版，不改变 Method、URL、参数名称、字段名称、类型、必填性或状态语义。
- 原文中先写后补的“追加接口”章节并入相应业务模块，避免同一资源分散在文档前后两处。
- 同一路由服务多个部委接口号时，在中文标题和说明中标出对应范围，但不把部委协议入口写成前端业务 URL。
- 对无法从当前代码确认的示例值，使用中性的示例值；不得补造当前代码不存在的字段。
- 建议、缺口和产品要求不得混入正文，可在文档开头明确指向后续分析文档，但不引用其建议作为当前事实。

## 验证标准

- `URL_REQUEST_RESPONSE.md` 的 Git blob 与实施前一致。
- 新文档覆盖原文档总表中的每个当前业务 URL，且 Method/URL 集合一致。
- 每个详细接口都有中文功能说明和参数说明；适用的 JSON 接口同时提供 `jsonc` 与合法 JSON。
- 所有合法 JSON 示例均可解析。
- Markdown 本地链接有效，不包含任何占位内容或未完成章节。
- `features/zheng-device-management/vul` 和 `features/ministry-interfaces-post-merge-review/vul` 均不产生代码修改。
