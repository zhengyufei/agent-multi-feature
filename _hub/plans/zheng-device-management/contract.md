# 契约 - zheng-device-management

## 数据结构

| 结构 | 字段 | 语义 | 兼容性 |
|---|---|---|---|
| 307 请求 | `dataType=2`, `dataSubType=307`, `tstReqParams.tstType=1..6`；文件型还要求 `data.numFiles`、`data.numTgzs`、`data.fileInfoLst` | 测试数据交互接口 17-22 | envelope 兼容；文件数据按协议必填字段和长度严格校验 |
| 307 响应 | `dataType=2`, `dataSubType=307`, `tstResParams.tstProcRslt` | 测试数据处理结果，`0` 成功、`-1` 失败 | 从当前顶层 `tstProcRslt` 收敛到规范嵌套结构 |
| 307 文件关联 | `data.fileInfoLst[].name/dataType/objectID/svcType/reserved`，可选 `fileID/fileMD5` | 业务单只关联 `/api/ministry/file` 产生的规范文件单 `0-0-<末尾19位序列>`，再按文件标识/名称匹配 | 只接受完整分片、存储根目录内落盘路径真实存在、解包完成的 RECEIVE 文件记录；缺失、未完成或歧义时明确失败，不创建 PENDING 占位 |
| 设备标识 | `engHash`, `devHash`, `device_hash` | 工信部安全设备、平台设备、本地检测工具的标识映射 | 本 feature 固化映射表，不破坏旧字段读取 |

## Service 接口

| 接口 | Provider | Consumer | Request / Response | 兼容性 |
|---|---|---|---|---|
| `POST /api/ministry/receive#dataSubType=307` | `vul` | 工信部/部侧平台、mock suite、acceptance tests | encrypted outer envelope + 307 inner message; response inner uses `tstResParams` | backward |
| `POST /api/ministry/receive#device-management-303-309` | `vul` | 工信部/部侧平台、mock suite | 设备管理相关 inner message，包括 303-306、308、309 的本地语义和证据 | backward |
| `POST /api/ministry/file#307-file-linkage` | `vul` | 工信部/部侧平台、mock suite | multipart `fileChunk` + encrypted metadata; 307 查询规范文件单 `0-0-<19位序列>` 后按文件标识/名称关联 | backward |
| `GET/POST /api/miit-report/device-management/*` | `vul` | 前端或本地调用方 | direct API 只执行本地设备信息、监控、策略、事件和文件记录操作，不代表部委外联成功 | breaking（移除旧 direct API 隐式外联语义） |

## Events / Messages

无新增 MQ、异步 event channel 或外部消息 topic。本 feature 只处理 HTTP contract、数据库记录和 mock/acceptance 证据。

## 共享字段

| 字段 | Object | Producer | Consumer | 默认行为 |
|---|---|---|---|---|
| `orderID` / `order_id` | envelope, `TestDataInteraction`, `FileTransferRecord`, `ReportFileRecord` | 工信部请求、后端 service | 后端、mock、evidence | 307 业务单和文件单前缀不同；文件单必须为 `0-0-<业务单末尾19位序列>`，完整 orderID 仍用于各自幂等 |
| `dataSubType=307` | inner message | 工信部请求、mock fixture | dispatcher、service、tests | 进入测试数据交互分支 |
| `tstType=1..6` | `tstReqParams` | 工信部请求、mock fixture | `DataTransferService` | 选择接口 17-22 的处理分支 |
| `tstProcRslt` | `tstResParams` | `DataTransferService` | 工信部/部侧平台、tests | `0` 表示处理成功，`-1` 表示处理失败；错误或降级需有 evidence |
| `engHash` / `devHash` / `device_hash` | device payload/model | 工信部请求、后端 model | scheduler、设备管理 API、307 evidence | 通过映射表固定含义，避免混用 |
| `fileID` / `fileId` / `fileMD5` | 307 payload, file metadata | 工信部请求、mock fixture | file service、evidence | 可选通道扩展；有值时必须和已完成 `FileTransferRecord.file_id` 一致，无值时以同序列和 `name` 唯一关联 |

## 兼容性备注

- 新字段：不默认新增数据库字段；规范响应中的 `tstResParams` 属于协议响应结构修正。
- Dual-write / dual-read：307 处理可以 dual-read 顶层 `tstType` 与 `tstReqParams.tstType`，但新响应必须输出 `tstResParams.tstProcRslt`。
- Direct API：设备管理前端接口有意收敛为本地事实操作，不再把保存、标记、记录描述为部委外联成功；需要外发的流程必须走显式协议客户端并配置 `UPSTREAM_BASE_URL`。
- Versioning：contract tag 使用 `ministry-test-data-307-v1`、`device-management-local-v1`、`mock-307-fixtures-v1`、`acceptance-307-smoke-v1`。
- 所有 service 升级前的行为：base gate 已支持统一入口和文件入口；本 feature 的新增语义在 feature branch 内验证后再交付。
