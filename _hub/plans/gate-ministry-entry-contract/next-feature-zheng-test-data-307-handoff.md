# zheng-test-data-307 新 Feature 启动交接

生成时间：2026-07-05

## 给新 session 的一句话

下一个 feature 建议创建为 `zheng-test-data-307`，它应当以当前已 ready 的 `gate-ministry-entry-contract` feature branch 作为 base，而不是直接从 `master` 开始。

建议 base：

```text
zheng/20260702/feature/gate-ministry-entry-contract
```

原因：`gate-ministry-entry-contract` 已经修好统一入口、文件入口、响应加密、审计幂等和 contract/mock 验证底座。`zheng-test-data-307` 要做的是业务语义层，必须复用这些基础能力，否则会重新遇到之前的分发、加密、文件、幂等问题。

## 当前 feature 已完成什么

当前 feature：`gate-ministry-entry-contract`

状态：

- `phase: ready`
- `feature-verify`: PASS
- 后端测试：`137 passed, 2 warnings`
- mock suite：`43 passed`
- acceptance 默认骨架：`11 passed, 4 skipped`
- review loop：最终无 P0/P1/P2 阻断项

主要完成内容：

1. `/api/ministry/receive` 统一入口可以同时识别：
   - `orderType/orderSubType`
   - `dataType/dataSubType`
2. 201/202/203、301-309 进入明确路由，不再 fallback 到错误 handler。
3. unknown subtype 返回明确错误，不再误 ACK。
4. 响应加密由 dispatcher 统一负责，避免 service/dispatcher 双重加密。
5. 响应 envelope 和响应头规范化：
   - `rspMsgCnt`
   - `X-Enc-Key`
   - `X-Enc-Key-G`
   - `X-Enc-Nonce`
   - `X-Enc-Auth-Tag`
6. `/api/ministry/file` 已支持规范文件入口、分片、解密、回执和 `X-Enc-Auth-Tag-File`。
7. 新增 `ministry_message_audit`，用于原始报文、错误、响应、重复 `orderID` 和幂等审计。
8. 增强 `cheng-mock-suite`，默认覆盖 receive 和 file 的关键 contract 路径。
9. 建立 backend contract template，后续接口 feature 可以继续扩展。

重要运维提醒：

- `ministry_message_audit` DDL 已写入 `backend/sql/vul.sql`。
- 当前项目没有 Alembic migration 目录。
- 生产/测试/其他环境需要手动应用该 DDL。

## 新 feature 背景

依据：

- `docs/工作计划.xlsx` 的 `功能列表` sheet
- `_hub/plans/draft-feature/ZHENG_FEATURE_EXECUTION_PLAN.md`
- `_hub/plans/draft-feature/WORK_PLAN_FEATURE_GUIDE_FINAL.md`
- `docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md`
- `docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2-拆解说明.md`

之前计划中，当前 gate 完成后，优先做考核核心：

```text
zheng-test-data-307
```

它对应 Excel 中 row74：测试数据交互。

技术上它覆盖文档中的接口 17-22：

| 文档接口 | tstType | 内容 |
| --- | ---: | --- |
| 接口17 | 1 | 预警资产数据下发 |
| 接口18 | 2 | VPT 系统漏洞定级数据下发 |
| 接口19 | 3 | 漏管台账日志查询请求 |
| 接口20 | 4 | VPT 文件下发 |
| 接口21 | 5 | 系统漏洞查询 |
| 接口22 | 6 | 系统漏洞组合查询 |

统一协议字段：

```json
{
  "dataType": 2,
  "dataSubType": 307,
  "tstReqParams": {
    "tstType": 1
  }
}
```

注意：这里的“1 到 6”指 `tstType=1..6`，不是文档总接口的接口 1-6。文档总接口 1-6 是认证和工单类；本 feature 是接口 17-22。

## 新 feature 目标

`zheng-test-data-307` 不能只做到“收到后 ACK 成功”。它要让 307 的六种测试数据交互具备可验证业务语义。

最低目标：

1. `tstType=1..6` 都有 unified entry contract test。
2. 响应使用规范字段：

```json
{
  "dataType": 2,
  "dataSubType": 307,
  "tstResParams": {
    "tstProcRslt": 0
  }
}
```

3. 文件型场景能和接口 33 文件通道关联。
4. `tstType=1/2/4` 能接收或关联文件数据。
5. `tstType=3/5/6` 能基于本地台账/系统漏洞数据生成响应文件说明。
6. 21/22 至少能基于系统漏洞事实表或当前可用模型返回可验收数据；如果事实表不足，要在本 feature 中明确缺口和降级策略。

## 建议先做完整性检查

新 session 启动后不要马上改业务代码，先检查当前实现：

1. `backend/app/services/data_transfer_service.py`
   - 查看 `handle_test_data_interaction()` 是否仍只是保存 `TestDataInteraction` 并 ACK。
   - 检查是否区分 `tstReqParams.tstType`。
   - 检查响应是否是 `tstResParams.tstProcRslt`。
2. `backend/app/models/platform_extra.py`
   - 查看 `TestDataInteraction` 目前存了哪些字段。
   - 判断是否足够支撑 1-6 的业务状态。
3. `backend/tests/ministry_contract_templates.py`
   - 当前只覆盖了 `interface_17_test_data_307_tst_type_1` 模板。
   - 新 feature 应扩展到 `tstType=1..6`。
4. `cheng-mock-suite`
   - 增加 307 六类 send cases。
   - 每类用例要能记录 request/response 和 contract 校验结果。
5. 本地 PostgreSQL
   - 确认当前 restored DB 是否已有系统漏洞、资产、台账日志、VPT 相关表和可用数据。

## 建议任务拆分

### T0：新 feature scaffold

使用 `feature-new`，新 feature ID 建议：

```text
zheng-test-data-307
```

base 应选择：

```text
zheng/20260702/feature/gate-ministry-entry-contract
```

而不是 `master`。

### T1：现状审计和 baseline evidence

目标：证明当前 307 行为是什么。

建议跑：

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_dispatcher_routing.py tests\test_ministry_response_payloads.py -q
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py -q
```

并用 `cheng-mock-suite` 增加或运行 307 样例，生成 baseline 报告。

### T2：contract template 扩展到 tstType 1-6

目标：先补测试，不先写实现。

建议扩展：

- `backend/tests/ministry_contract_templates.py`
- `backend/tests/test_ministry_contract_templates.py`
- `cheng-mock-suite/fixtures/protocol_ministry_platform/manifest.json`
- `cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`

每个 `tstType` 至少有：

- 成功路径
- 缺少 `tstReqParams`
- 非法 `tstType`
- 文件元数据缺失或不匹配场景

### T3：实现 307 分支处理

目标：把 `handle_test_data_interaction()` 从单一 ACK 改成按 `tstType` 分发。

建议先保持简单，不要做过度大改：

- `tstType=1`：保存预警资产下发任务和文件 metadata。
- `tstType=2`：保存 VPT 系统漏洞定级数据下发任务和文件 metadata。
- `tstType=3`：生成平台日志文件响应 metadata。
- `tstType=4`：保存 VPT 文件下发任务和文件 metadata。
- `tstType=5`：生成系统漏洞数据集合响应 metadata。
- `tstType=6`：组合生成日志文件和系统漏洞文件响应 metadata。

如果当前系统漏洞/台账模型不足，不要假装完整；应在 evidence 中标注缺口，并提供可重复 fixture 或 mock-backed 输出。

### T4：文件通道关联

目标：让 307 业务报文中的 `data.fileInfoLst` 与 `/api/ministry/file` 的文件上传形成可追踪关系。

应复用当前 gate 已修好的：

- `/api/ministry/file`
- `FileTransferRecord`
- `ministry_message_audit`

### T5：真实验证和 review loop

目标：和当前 gate 一样，保留证据。

至少跑：

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
conda run --no-capture-output -n vul-backend-py311 ruff check <changed files>
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

在 `cheng-mock-suite` 中跑：

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
conda run --no-capture-output -n vul-backend-py311 ruff check <changed files>
```

完成后使用：

- `feature-review-loop`
- `feature-verify`

## 设备管理是什么

这里有两个容易混的概念。

### 1. 文档里的“安全设备/设备管理”

在工信部接口文档里，设备不是普通服务器资产，而是参与漏洞检测和平台运行的安全能力节点，例如：

- 漏洞扫描器
- 弱口令检测工具
- BAS/攻击模拟工具
- WebRay、X-Ray、DAS、RASA 等外部检测工具
- 省侧漏洞管理平台自身的设备信息

它们通常用这些字段描述：

- `engHash`：设备唯一 hash。
- `engType`：设备类型。
- `engLst`：设备列表。
- `engRegParams`：设备注册参数。
- `registerReqParams`：设备指令注册或查询请求参数。

相关接口：

| 接口 | dataSubType | 含义 |
| --- | ---: | --- |
| 接口23 | 308 | 平台安全设备注册 |
| 接口24 | 309 | 平台安全设备指令注册 |
| 接口29 | 303 | 下级平台事件上报 |
| 接口30 | 304 | 下级平台状态消息上报 |
| 接口31 | 305 | 下级平台日志上报 |
| 接口32 | 306 | 下级平台文件上传 |

### 2. 当前代码里的“设备管理”

当前代码里可能涉及几类实现：

- `backend/app/models/detection_tool.py`
  - 扫描/检测工具模型，含 `device_hash`、`device_type`、`device_code` 等。
- `backend/app/services/data_transfer_service.py`
  - 已有 `handle_security_device_register()`、`handle_security_device_cmd()` 等路径。
- `backend/app/models/platform_extra.py`
  - `DeviceStatus`、`FileTransferRecord`、`TestDataInteraction` 等平台扩展表。
- `backend/app/api/miit_report_device_management_api.py`
  - 旧的或 direct API 风格的设备管理接口。
- `backend/app/tests/api/miit_report_device_management/`
  - direct API 的设备信息、hash、监控数据、平台事件等测试。

这意味着“设备管理”不是一个单一按钮或页面，而是一组能力：

1. 平台或扫描设备登记。
2. 设备能力声明。
3. 设备状态监控。
4. 设备事件上报。
5. 设备日志和文件证据上报。
6. 任务调度时按 `engHash` 选择实际检测工具。

对 `zheng-test-data-307` 来说，设备管理不是主目标，但会在这些地方产生依赖：

- `tstType=3` 查询台账日志时，日志可能带 `engHash`。
- `tstType=5/6` 返回系统漏洞数据时，漏洞实例可能带检测设备或日志链。
- 后续 `zheng-policy-device-command` 会正式处理接口 15 和 24。
- 后续 `zheng-runtime-evidence-reporting` 会正式处理接口 29-32。

所以本 feature 不应试图一次性做完整设备管理，只需要在 307 测试数据链路里保留设备字段和可追踪关系。

## 新 session 建议开场指令

可以直接这样开：

```text
读取 D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\next-feature-zheng-test-data-307-handoff.md。
我要启动 feature: zheng-test-data-307。
请使用 feature-new，以 zheng/20260702/feature/gate-ministry-entry-contract 作为 base 创建新 feature。
先完成现状审计和 feature plan，不要直接写业务代码。
```

## 注意事项

1. 当前本机还没 push，因为 VPN 未开；新 session 本地可以基于当前 branch 创建 worktree，但远端同步要等 VPN。
2. 如果 `feature-new` 脚本只默认从 `master` 创建，需要先调整或手动确认 base branch，不能默默回到 `master`。
3. `support-ministry-platform-mock` 的能力已经部分被当前 `cheng-mock-suite` 吸收，新 feature 可以直接扩展它，不一定再单独开 mock feature。
4. `support-test-target-asset-mock` 还没有正式作为 feature 完成；如果 307 需要标准答案 fixture，可以在 `zheng-test-data-307` 内先做最小 fixture，或先开支撑 feature，由项目负责人决定。

