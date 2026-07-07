# 部委协议定义中心后续 feature 方案

本文用于后续启动 new feature 时作为背景材料。当前 `zheng-protocol-interfaces-5-8-15-24-29-32` feature 已经补齐接口 5/6、7/8、15、24、29/30/31/32 的最小闭环，但人工 review 过程中暴露出一个更基础的问题：部委协议原文内容多、术语庞杂，当前代码和测试里的协议定义分散在多个文件中，不利于理解、维护、debug 和回查原文。

推荐 feature id：

```text
zheng-ministry-protocol-contract-center
```

## 背景

部委接口不是普通内部 API。很多数字、字段和命名都直接来自协议原文，例如：

```text
orderID = 一级指令 + 二级指令 + 19位随机整数，通过 "-" 链接
orderType=1 表示工单类
orderType=2 表示任务/数据传输类
dataType=1 表示统计数据
dataType=2 表示数据传输
orderSubType/dataSubType=11/12/21/22/101/201/301...309
statusCode=0/1/6/7/133/255 等响应码
```

这些值看似只是数字，但在协议项目里都是业务含义。如果散落在 handler、service、schema、mock、acceptance tests 里，会带来几个问题：

1. 新人或后续维护者不知道某个数字来自哪里，只能全局搜索。
2. 修改一个协议值或字段名时，很难确认 mock、acceptance、backend 是否同步。
3. debug 联调问题时，无法快速从代码跳回协议原文确认。
4. 同一个概念可能出现多套定义，例如 `OrderSubType` 和 `InterfaceCommandCode` 都覆盖 11/12/21/22/101/201/301~309。
5. 文档原文较长且混合示例、解释性问题、接口表和注意事项，直接阅读成本高。

因此后续需要一个专门 feature：把协议原文翻译成维护友好的 Markdown，再把运行时代码中的协议码表、格式约束和映射关系集中到明确模块里。

## 当前现状

当前项目不是完全没有集中定义，而是有多个局部中心。

### 1. 原始协议资料

主要来源：

```text
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\基础电信企业安全漏洞管理平台接口示例2025-V2.2(1)_1776952398_2.docx
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\平台接口示例_text.txt
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\接口示例-字段注释.md
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\接口-SQL映射文档.md
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\下级平台操作手册.md
```

示例：orderID 原文出处在：

```text
平台接口示例_text.txt:166
166: orderID（解释性、规范性问题）
167: 使用orderID = 一级指令+二级指令+19位随机整数，通过“-”链接
```

这些资料本身很重要，但原文混合了接口示例、解释性问题、字段说明、文件传输注意事项、加密说明和业务规则。它们更像原始证据，不适合作为日常开发时的第一阅读入口。

### 2. 运行时代码里的集中点

当前 feature 已经把一部分协议数字集中到了：

```text
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\core\constants.py
```

这里包含：

```text
OrderType
DataType
OrderSubType
PRODUCT_VUL_WORKORDER_* subtype 分组
STATISTICS_DATA_SUBTYPES
DATA_TRANSFER_SUBTYPES
DATA_TYPE_BY_SUBTYPE
FileTransferStatus
FileTransferDirection
PlatformLogType / PlatformLogLevel / PlatformLogResult
若干协议默认值和本地状态值
```

问题是这个文件名是 `core/constants.py`，里面既有部委协议，也有本地业务状态。它当前能降低裸数字风险，但不是清晰的协议事实源。

### 3. 历史协议附录码表

另一个重要位置是：

```text
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\enums\assessment.py
```

其中：

```text
L2ResponseCode        # A.2 L2 响应报文错误码表
InterfaceCommandCode  # A.3 接口指令码表
```

`InterfaceCommandCode` 已经覆盖很多 `OrderSubType` 的值，例如：

```text
11/12/21/22
101/102/103/104/105/1061
201/202/203
301/302/303/304/305/306/307/308/309
```

问题是当前运行时代码主要引用 `core.constants.OrderSubType`，而部分 schema 又引用 `InterfaceCommandCode`。两者语义重叠，会增加未来双写和漂移风险。

### 4. 信封和 orderID 解析

当前统一入口使用：

```text
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\models\envelope.py
```

这里包含：

```text
OrderID.parse()
MinistryEnvelope
MinistryResponseEnvelope
orderID 格式常量
```

它适合作为 envelope/orderID 解析中心，但不应该继续吸收完整协议码表和接口映射。

### 5. 其他重复或半重复定义

还存在这些分散点：

```text
backend/app/schemas/common.py                    # OuterRequest / OuterResponse
backend/app/schemas/miit_response.py             # MessageResponse / L2 响应结构
backend/app/schemas/device_management/report.py  # DataTransferReqMsgCnt / DataTransferRspMsgCnt
cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/contracts.py
cheng-acceptance-tests/tests/common/ministry/cases.py
backend/tests/ministry_contract_templates.py
```

mock、acceptance tests 和 backend 测试各自维护接口号、orderID、payload 示例和 subtype 集合。它们能做验收，但不应成为多套独立协议事实源。

## 问题总结

当前最大问题不是“没有常量”，而是：

```text
原文证据、中文解释、运行时代码定义、mock contract、acceptance case 没有形成一条清晰链路。
```

理想链路应该是：

```text
协议原文
  -> 翻译/整理后的协议 Markdown
  -> 代码中的协议定义和映射
  -> handler/service/schema 引用
  -> mock 和 acceptance tests 校验
  -> debug 时可以从错误码/字段/接口号快速跳回原文
```

现在的链路更像：

```text
原始 docx/txt/md
  -> 人肉理解
  -> 分散写入 constants / assessment / envelope / schema / mock / tests
  -> 出问题时再全局搜索
```

## Feature 目标

这个 feature 要解决三件事。

### 目标 1：建立翻译好的协议说明 Markdown

新增一份维护友好的协议说明文档，例如：

```text
_hub/plans/zheng-ministry-protocol-contract-center/ministry-protocol-map.md
```

该文档不复制完整原文，而是做“开发翻译”：

1. 按开发视角组织协议，不按原始 Word 排版。
2. 每个协议概念说明来源、中文解释、代码名称和使用位置。
3. 每个关键数字都能看到原文出处。
4. 对容易混淆的概念给出明确边界。

建议章节：

```text
1. 外层信封
   - orderID/orgCode/ispCode/ctxCode/reqMsgCnt/sign
   - response orderID/statusCode/statusText/rspMsgCnt
   - 加密头 X-Enc-*

2. orderID 格式
   - 原文：一级指令+二级指令+19位随机整数，通过 "-" 链接
   - 代码：OrderID.parse()
   - 注意：第三段在回传/文件关联中必须保持一致

3. 路由字段
   - orderType/orderSubType
   - dataType/dataSubType
   - 二者的兼容关系和冲突处理

4. 接口号和 subtype 的关系
   - 接口号不是 subtype
   - 例如接口5对应 orderType=1, orderSubType=11/12
   - 接口6对应 orderType=1, orderSubType=21/22
   - 接口29/30/31/32分别落到 dataSubType=303/304/305/306 与文件通道

5. 响应码
   - L2ResponseCode A.2
   - 指令交互响应 0-127
   - 主动上报响应 128-255

6. 文件传输
   - /api/ministry/file
   - orderID/fileID/fileChunkID/fileMD5
   - svcType/objectID/reserved
   - 业务接口与文件接口的一致性关系

7. 本 feature 已覆盖接口
   - 5/6/7/8/15/24/29/30/31/32

8. 后续接口接入规则
   - 新增协议数字必须先进入协议中心
   - handler/service 不直接写协议裸数字
```

### 目标 2：建立代码中的协议定义中心

新增明确的协议模块，例如：

```text
backend/app/integrations/ministry_conn/protocol/
  __init__.py
  codes.py
  envelope.py
  routes.py
  files.py
```

职责建议：

```text
codes.py
  - OrderType
  - DataType
  - OrderSubType 或 InterfaceCommandCode 的统一出口
  - L2ResponseCode 的统一出口或 re-export
  - data_type_for_subtype()
  - subtype 分组

envelope.py
  - orderID 格式常量
  - OrderID parse/build helpers
  - 外层字段名
  - 加密头字段名

routes.py
  - 接口号 <-> orderType/dataType/subType 的映射
  - 路由 family：work_order/task/data_transfer/file
  - 方向：部->省、省->部、双向
  - handler registry 可引用的 route metadata

files.py
  - 文件传输 svcType
  - objectID 约束说明
  - 文件接口和业务接口 orderID 关联规则
```

最关键的设计点：

```text
先确定 InterfaceCommandCode 和 OrderSubType 谁是唯一事实源。
```

建议选择保守路线：

1. 保留 `assessment.py` 中的 `L2ResponseCode` 和 `InterfaceCommandCode` 作为历史附录码表。
2. 新增 `protocol/codes.py` 作为业务代码统一 import 入口。
3. `protocol/codes.py` 可以先 re-export 或 alias 现有枚举，避免一次性改动过大。
4. 后续逐步让 handler/service/schema/mock/test 都从 `protocol` 层读取。

### 目标 3：建立映射和漂移保护

新增测试保证协议定义不会再次散开：

```text
backend/tests/test_ministry_protocol_contract_center.py
cheng-mock-suite/tests/test_protocol_contract_center_alignment.py
cheng-acceptance-tests/tests/common/ministry/test_protocol_contract_cases.py
```

测试目标：

1. `OrderSubType` 与 `InterfaceCommandCode` 的重叠值一致。
2. 每个支持接口都有 route metadata。
3. route metadata 中的接口号、方向、orderType/dataType、subType 一致。
4. mock 的 known subtype 来源不再手写一套。
5. acceptance cases 的接口号和 subtype 能被 protocol route metadata 校验。
6. orderID 格式说明和 parser 规则一致。
7. 新增 handler 注册时必须引用 protocol route metadata，而不是直接写数字。

## 非目标

这个 feature 不应该做这些事：

1. 不新增新的部委业务接口。
2. 不改变接口 5/6/7/8/15/24/29/30/31/32 的业务行为。
3. 不重写加解密逻辑。
4. 不全面重构所有 schema。
5. 不把原始 Word 全量复制成 Markdown。
6. 不做完整设备管理、完整 307、完整文件传输业务扩展。
7. 不做全项目 Ruff 大清理。

## 推荐修改思路

总原则：

```text
不是只给新增代码提供一个 import 入口，而是要把当前已经散落在各处的协议定义规整到一个明确路径中。
```

建议统一路径：

```text
backend/app/integrations/ministry_conn/protocol/
```

后续如果出于兼容需要暂时保留旧文件，也应该让旧文件成为薄转发层或历史附录，不再作为新的事实源。最终开发者查协议定义时，应优先进入 `ministry_conn/protocol/`，而不是在 `core/constants.py`、`assessment.py`、`envelope.py`、schema、mock 和 tests 之间来回搜索。

### 阶段 1：只做文档和只读映射

先创建协议翻译文档和 route metadata，不迁移业务代码。

产物：

```text
_hub/plans/zheng-ministry-protocol-contract-center/ministry-protocol-map.md
backend/app/integrations/ministry_conn/protocol/routes.py
backend/tests/test_ministry_protocol_contract_center.py
```

验收：

1. 文档能解释接口 5/6/7/8/15/24/29/30/31/32 的协议码。
2. 每个协议码都能链接或标注原文出处。
3. route metadata 能覆盖当前 feature 已支持接口。
4. 测试确认 metadata 与现有 `OrderType/DataType/OrderSubType/InterfaceCommandCode` 一致。

### 阶段 2：统一 import 入口

把新代码和本 feature 改动范围内的 handler/service 改为从 `ministry_conn.protocol` 引用协议定义，并开始把现有零散定义收拢到这个路径下。

迁移原则：

```text
先 alias，不大搬家
先统一出口，再迁移旧引用
先 handler/service，后 schema/mock/acceptance
```

例如：

```python
from app.integrations.ministry_conn.protocol import OrderType, OrderSubType, DataType
```

而不是：

```python
from app.core.constants import OrderType, OrderSubType, DataType
```

这一步不一定要移动原枚举定义，可以先在 `protocol/codes.py` re-export，降低风险。

但迁移目标必须写清楚：

```text
已有运行时代码中的部委协议码表、orderID 格式、envelope 字段名、加密头字段名、接口路由 metadata、文件传输协议约束，最终都应归到 ministry_conn/protocol/ 下。
```

### 阶段 3：mock 和 acceptance 对齐

让 mock 和 acceptance tests 不再自己维护一套 subtype 集合。

可选路线：

1. 生成一个 JSON contract artifact，mock/acceptance 读取它。
2. 或在各自仓库复制一个小的协议定义文件，并用测试校验它与 backend 输出一致。
3. 或保持独立文件，但增加“对齐测试”，每次 feature 验证时比较值。

推荐先用方案 3，因为它对多仓库最稳，不要求马上引入构建步骤。

### 阶段 4：规整已有零散定义

确认 route metadata 和统一 import 入口稳定后，把当前已经分散的定义逐步迁入 `ministry_conn/protocol/`。这一步不是可选 cleanup，而是该 feature 的核心收口目标。

```text
core/constants.py 中纯部委协议定义 -> protocol/codes.py
models/envelope.py 中 orderID/envelope 格式定义 -> protocol/envelope.py，原模型可保留引用
schemas/common.py / miit_response.py 与 ministry envelope 的重复外层定义 -> protocol/envelope.py 或薄转发
mock contracts.py 里的手写 known subtype -> 由 protocol route metadata 生成或对齐校验
acceptance cases.py 里的接口号/subtype/orderID 规则 -> 引用或校验 protocol route metadata
文件传输 svcType/objectID/orderID 关联规则 -> protocol/files.py
```

允许保留的例外：

```text
协议原文摘录、fixture 报文样例、测试 payload 中用于表达原始协议报文的数字可以保留；
生产逻辑判断、默认值、路由分发表、mock known subtype、acceptance 元数据不应再维护第二套事实源。
```

清理顺序要小步提交，每一步都跑相关测试，并给每个旧入口留下迁移说明或兼容 re-export，避免一次性打断历史调用。

## 推荐文件结构

后续 feature 工作区建立后，建议创建：

```text
_hub/plans/zheng-ministry-protocol-contract-center/
  feature.yaml
  proposal.md
  design.md
  tasks.md
  ministry-protocol-map.md
  source-index.md
  verify/EVIDENCE.md
```

后端建议创建：

```text
vul/backend/app/integrations/ministry_conn/protocol/
  __init__.py
  codes.py
  envelope.py
  routes.py
  files.py
```

测试建议创建：

```text
vul/backend/tests/test_ministry_protocol_contract_center.py
vul/backend/tests/test_ministry_protocol_route_metadata.py
cheng-mock-suite/tests/test_protocol_contract_alignment.py
cheng-acceptance-tests/tests/common/ministry/test_protocol_contract_alignment.py
```

## 协议翻译文档要求

`ministry-protocol-map.md` 必须服务开发和联调，不只是搬运原文。

每个条目建议格式：

```markdown
### orderID

原文出处：
- `平台接口示例_text.txt:166-167`

原文摘要：
- 使用 orderID = 一级指令 + 二级指令 + 19位随机整数，通过 "-" 链接。

开发解释：
- 对应 `{orderType}-{orderSubType}-{randomSeq}`。
- 第三段 randomSeq 是跨回传、文件和关联接口的关键关联值。

代码定义：
- `OrderID.parse()`
- `ORDER_ID_PART_SEPARATOR`
- `ORDER_ID_EXPECTED_PART_COUNT`

常见问题：
- `maxsplit=2` 是实现推导，不是协议原文直接给出的数字。
- list 下标 `parts[0]/parts[1]/parts[2]` 不需要协议常量化。
```

接口条目建议格式：

```markdown
### 接口 5：产品漏洞排查验证/修复验证工单请求

原文出处：
- `接口示例-字段注释.md:<line>`

协议路由：
- endpoint: `/api/ministry/receive`
- direction: 部 -> 省
- route family: work_order
- orderType: 1
- orderSubType: 11/12

业务边界：
- 落本地 `WorkOrder`
- 不等同完整工单系统
- 与接口 6 通过 orderID 第三段关联

代码入口：
- `TicketHandler`
- `WorkOrderService`

验收：
- 请求持久化
- 重复 orderID replay
- malformed payload 返回明确 ACK
```

## 验收标准

这个 feature 完成时，需要满足：

1. 有一份开发可读的 `ministry-protocol-map.md`，覆盖当前已做接口和核心外层/envelope/文件规则。
2. 每个当前已支持接口都有 route metadata。
3. `OrderType/DataType/OrderSubType/InterfaceCommandCode/L2ResponseCode` 的关系有明确唯一入口或对齐测试。
4. 当前已有的部委协议定义已经规整到 `ministry_conn/protocol/`，旧位置只保留兼容转发、历史附录或非协议业务常量。
5. 生产代码新增协议判断时从 `ministry_conn.protocol` 引用，不再直接新增裸数字。
6. 已有生产逻辑中不再散落协议事实源；允许保留的数字仅限协议原文、fixture 样例、测试 payload 和文档说明。
7. mock 和 acceptance tests 至少有对齐测试，能发现 subtype 集合漂移。
8. debug 某个字段或数字时，可以从代码定义跳到协议翻译文档，再从翻译文档回到原文出处。
9. 当前接口行为不变，现有测试和 review loop 通过。

## 风险和注意事项

1. 不要一次性大搬家。协议治理本身就容易影响范围过大。
2. 不要为了“统一”删除历史枚举。`assessment.py` 可能仍被旧 schema/API 使用。
3. 不要把协议翻译文档写成第二份完整协议原文。它应该是开发索引和解释层。
4. 不要让 mock/acceptance 直接 import backend 源码，除非三仓库运行环境已经明确支持。多仓库之间优先用生成物或对齐测试。
5. 不要把本地业务状态和部委协议状态混成一个枚举。
6. 不要把接口号和 subtype 混淆。接口号是验收/文档口径，subtype 是协议路由口径。

## 推荐启动前阅读

后续 session 开始该 feature 前，应先读：

```text
D:\work\multi-feature_cheng\AGENTS.md
D:\work\multi-feature_cheng\_hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\manual-review-notes.md
D:\work\multi-feature_cheng\_hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\contract.md
D:\work\multi-feature_cheng\_hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\verify\EVIDENCE.md
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\平台接口示例_text.txt
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\接口示例-字段注释.md
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\core\constants.py
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\enums\assessment.py
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\models\envelope.py
```

## 推荐结论

这个 feature 值得单独做。它不是为了“代码更好看”，而是为后续所有部委协议开发建立一条可追溯链路：

```text
协议原文 -> 开发翻译文档 -> 协议代码定义 -> 业务实现 -> mock/acceptance 校验
```

如果不做，当前 feature 后续继续扩展 307、设备管理、文件传输、运行证据上报时，会继续遇到“数字是什么意思、原文在哪里、mock 为什么和 backend 不一致”的问题。

如果做得克制，第一阶段只建立文档和 route metadata，就能明显降低理解和 debug 成本，同时不会大幅增加当前接口回归风险。
