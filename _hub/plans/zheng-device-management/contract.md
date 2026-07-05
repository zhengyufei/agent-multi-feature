# 契约 - zheng-device-management

## 数据结构

| 结构 | 字段 | 语义 | 兼容性 |
|---|---|---|---|
| 307 请求 | `dataType=2`, `dataSubType=307`, `tstReqParams.tstType=1..6` | 测试数据交互接口 17-22 | 新增更完整校验，保持旧 envelope 兼容 |
| 307 响应 | `dataType=2`, `dataSubType=307`, `tstResParams.tstProcRslt` | 测试数据处理结果，0 表示成功 | 从当前顶层 `tstProcRslt` 收敛到规范嵌套结构 |
| 307 文件关联 | `data.fileInfoLst[]`, `fileID/fileId/fileMD5/fileName` | 文件型测试数据和 `/api/ministry/file` 的追踪关系 | 缺失时返回明确错误或降级 evidence，不默默伪成功 |
| 设备标识 | `engHash`, `devHash`, `device_hash` | 工信部安全设备、平台设备、本地检测工具的标识映射 | 本 feature 固化映射表，不破坏旧字段读取 |

## Service 接口

| 接口 | Provider | Consumer | Request / Response | 兼容性 |
|---|---|---|---|---|
| `POST /api/ministry/receive#dataSubType=307` | `vul` | 工信部/部侧平台、mock suite、acceptance tests | encrypted outer envelope + 307 inner message; response inner uses `tstResParams` | backward |
| `POST /api/ministry/receive#device-management-303-309` | `vul` | 工信部/部侧平台、mock suite | 设备管理相关 inner message，包括 303-306、308、309 的本地语义和证据 | backward |
| `POST /api/ministry/file#307-file-linkage` | `vul` | 工信部/部侧平台、mock suite | multipart `fileChunk` + encrypted metadata; 307 通过 orderID/fileID 关联 | backward |
| `GET/POST /miit-report/device-management/*` | `vul` | 前端或本地调用方 | direct API 的设备信息、监控数据、策略、事件、文件管理 | backward |

## Events / Messages

无新增 MQ、异步 event channel 或外部消息 topic。本 feature 只处理 HTTP contract、数据库记录和 mock/acceptance 证据。

## 共享字段

| 字段 | Object | Producer | Consumer | 默认行为 |
|---|---|---|---|---|
| `orderID` / `order_id` | envelope, `TestDataInteraction`, `FileTransferRecord`, `ReportFileRecord` | 工信部请求、后端 service | 后端、mock、evidence | 作为跨 307、文件通道和审计的主关联键 |
| `dataSubType=307` | inner message | 工信部请求、mock fixture | dispatcher、service、tests | 进入测试数据交互分支 |
| `tstType=1..6` | `tstReqParams` | 工信部请求、mock fixture | `DataTransferService` | 选择接口 17-22 的处理分支 |
| `tstProcRslt` | `tstResParams` | `DataTransferService` | 工信部/部侧平台、tests | 0 表示处理成功；错误或降级需有 evidence |
| `engHash` / `devHash` / `device_hash` | device payload/model | 工信部请求、后端 model | scheduler、设备管理 API、307 evidence | 通过映射表固定含义，避免混用 |
| `fileID` / `fileId` / `fileMD5` | 307 payload, file metadata | 工信部请求、mock fixture | file service、evidence | 关联 `FileTransferRecord.file_id` 或生成可追踪 placeholder |

## 兼容性备注

- 新字段：不默认新增数据库字段；规范响应中的 `tstResParams` 属于协议响应结构修正。
- Dual-write / dual-read：307 处理可以 dual-read 顶层 `tstType` 与 `tstReqParams.tstType`，但新响应必须输出 `tstResParams.tstProcRslt`。
- Versioning：contract tag 使用 `ministry-test-data-307-v1`、`device-management-local-v1`、`mock-307-fixtures-v1`、`acceptance-307-smoke-v1`。
- 所有 service 升级前的行为：base gate 已支持统一入口和文件入口；本 feature 的新增语义在 feature branch 内验证后再交付。
