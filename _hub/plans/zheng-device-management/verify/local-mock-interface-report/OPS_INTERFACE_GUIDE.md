# 运维接口说明

本文档面向运维联调和新 session 复核。完整结论见 [REPORT.md](REPORT.md)，命令输出见 [run-results.md](run-results.md)。

## 1. Ministry Protocol Entrypoints

### 普通报文入口

- Method: `POST`
- Path: `/api/ministry/receive`
- 当前 feature 重点覆盖:
  - `dataSubType=303` 平台事件
  - `dataSubType=304` 平台状态
  - `dataSubType=305` 平台日志
  - `dataSubType=306` 平台文件 metadata
  - `dataSubType=307` 测试数据交互，`tstType=1..6`
  - `dataSubType=308` 安全设备注册回归
  - `dataSubType=309` 安全设备指令注册

### 文件入口

- Method: `POST`
- Path: `/api/ministry/file`
- 307 和 306 的 `fileInfoLst` metadata 通过 `orderID`、`fileID`、`fileMD5`、`objectID` 与文件通道记录建立本地可追溯关系。
- 本 feature 没有声明真实文件内容解析闭环。

## 2. Direct API For Frontend

Base path: `/miit-report/device-management`

| Method | Path | 用途 |
| --- | --- | --- |
| `GET` | `/device-hash` | 生成设备 hash。 |
| `POST` | `/device-info` | 保存或更新设备信息。 |
| `GET` | `/device-info` | 获取设备信息。 |
| `POST` | `/policy` | 保存或更新协商策略。 |
| `GET` | `/policy` | 获取协商策略。 |
| `GET` | `/policy/history` | 查询策略协商历史。 |
| `POST` | `/monitor-data` | 保存监控数据。 |
| `GET` | `/monitor-data` | 获取监控数据。 |
| `POST` | `/platform-event` | 创建平台事件。 |
| `GET` | `/platform-events` | 查询平台事件。 |
| `GET` | `/report-files` | 查询文件列表。 |
| `DELETE` | `/report-files/{report_file_id}` | 删除文件记录。 |
| `POST` | `/report-files/{report_file_id}/report` | 生成本地文件上报记录。 |
| `POST` | `/report-files/upload` | 上传文件并保存文件记录。 |

结论: 当前 frontend 对接可继续使用上述 master/current 接口，不需要为了本 feature 新增 direct API。

## 3. Local Verification Commands

Backend:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Mock suite:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-mock-suite
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Acceptance:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Direct API, requires local PostgreSQL-compatible endpoint:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
conda run --no-capture-output -n vul-backend-py311 python -m pytest app\tests\api\miit_report_device_management -q
```

## 4. Evidence Files

- Request fixtures: [requests](requests)
- Expected/local response evidence: [responses](responses)
- Local environment: [docs/local-python-env.md](docs/local-python-env.md)
- Frontend API review: [docs/frontend-api-review.md](docs/frontend-api-review.md)
- Acceptance summary copy: [docs/acceptance-summary-20260709_192532.md](docs/acceptance-summary-20260709_192532.md)
- Local service frontend acceptance: [docs/local-service-frontend-acceptance-20260709.md](docs/local-service-frontend-acceptance-20260709.md)
- Live-only acceptance summary: [docs/acceptance-live/summary.md](docs/acceptance-live/summary.md)
- Full live acceptance summary: [docs/acceptance-full-live/summary.md](docs/acceptance-full-live/summary.md)

## 5. Handoff Notes

- 307 `tstType=1,2,4` require complete input file metadata: `fileID`、`fileName`、`fileMD5`。
- 307 `tstType=3,5,6` produce local response file metadata with a `degradation` note because source facts are unavailable in this feature scope.
- Unknown production integration issues should be reproduced against `/api/ministry/receive` with the same outer envelope and inner route fields before changing direct APIs.
- Do not claim live ministry integration from this report package alone.
