# 运维与联调接口说明

本说明用于中文运维、联调和新 session 复核。完整验收结论见 [验收报告](REPORT.md)，准确命令与原始结果见 [运行结果](run-results.md)。

## 交付范围

| 类别 | 路径 | 本次范围 |
| --- | --- | --- |
| 部委普通报文入口 | `POST /api/ministry/receive` | `303-309`，其中 `307` 覆盖 `tstType=1..6` |
| 部委文件入口 | `POST /api/ministry/file` | 接收加密 multipart 分片，并为 307 文件类建立前置证据 |
| 设备管理 direct API | `/api/miit-report/device-management/*` | 设备、策略、监控、事件、文件的本地记录与查询 |

## 部委协议入口

### 普通报文

- **方法/路径**：`POST /api/ministry/receive`
- **请求头**：生产协议使用 `X-Enc-Key`、`X-Enc-Key-G`、`X-Enc-Nonce`、`X-Enc-Auth-Tag`；本地验收使用既有 debug envelope。
- **外层字段**：`orderID`、`orgCode`、`ispCode`、`ctxCode`、`reqMsgCnt`。
- **内层路由字段**：数据传输使用 `dataType/dataSubType`；307 还使用 `tstReqParams.tstType`。
- **响应形态**：外层 ACK 的 `statusCode` 与加密 `rspMsgCnt`；307 的业务结果位于内层 `tstResParams.tstProcRslt`。

### 文件入口与 307 关联

- **方法/路径**：`POST /api/ministry/file`
- **文件字段**：`fileChunk`；文件名遵循 `{fileID}_{fileName}_{fileTotalChunk}_{fileChunkID}.tar.gz.bin`。
- **307 文件类**：`tstType=1/2/4` 必须提供 `numFiles/numTgzs/fileInfoLst`，并要求此前文件记录分片齐全、RECEIVE 方向正确、已落盘且解压成功。
- **兼容字段**：文件标识支持 `fileID/fileId`，摘要支持 `fileMD5/fileMd5/md5`；同义字段值冲突会被拒绝。
- **查询类边界**：`tstType=3/5/6` 当前没有真实导出器，inner 返回 `tstProcRslt=-1`，不生成伪造文件。

## 前端调用接口

| 方法 | 路径 | 作用 |
| --- | --- | --- |
| `GET` | `/device-hash` | 生成设备 hash |
| `POST` / `GET` | `/device-info` | 保存或读取本地设备信息 |
| `POST` / `GET` | `/policy` | 保存或读取本地策略 |
| `GET` | `/policy/history` | 查询本地策略保存历史 |
| `POST` / `GET` | `/monitor-data` | 保存或读取监控数据 |
| `POST` / `GET` | `/platform-event`、`/platform-events` | 创建或查询本地平台事件 |
| `GET` | `/report-files` | 查询本地文件记录 |
| `DELETE` | `/report-files/{report_file_id}` | 删除本地文件记录 |
| `POST` | `/report-files/{report_file_id}/report` | 生成本地文件记录编号 |
| `POST` | `/report-files/upload` | 走本地文件管理路径上传文件 |

这些接口只维护本地事实，不表示已向部委成功外联。真实主动出站必须显式配置 `UPSTREAM_BASE_URL`；未配置时会在请求前失败。

## 数据库与部署

- **可运行 DDL**：[device_management_handoff.sql](sql/device_management_handoff.sql)
- **目标表**：`ministry_message_audit`、`file_transfer_record`、`key_value_store`。
- **执行原则**：SQL 可重复执行；添加唯一约束前会检测重复数据并失败，不自动删除生产数据。
- **运维细节**：完整前置检查、验证查询与回滚边界见 `_hub/plans/zheng-device-management/ops.md`。

## 本地复现命令

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\test_ministry_contract_templates.py -q
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\test_ministry_test_data_307_service.py -q
```

运行真实本地服务和 PostgreSQL 的命令、环境变量与结果见 [运行结果](run-results.md) 和 [本地 Python 环境](docs/local-python-env.md)。

## 证据索引

- [请求矩阵](requests)
- [响应矩阵](responses)
- [307 接收验收](docs/acceptance-round17-receive/summary.md)
- [设备管理调用方验收](docs/acceptance-round17-frontend/summary.md)
- [Round 18 文件到 307 链路](docs/acceptance-round18-file-to-307/summary.md)
