# 运维与联调接口说明

完整验收结论见 [验收报告](REPORT.md)，命令与原始结果见 [运行结果](run-results.md)。

## 交付范围

| 类别 | 路径 | 本次确认范围 |
| --- | --- | --- |
| 部委普通报文入口 | `POST /api/ministry/receive` | `303-309`，其中 `307` 覆盖 `tstType=1..6` |
| 部委文件入口 | `POST /api/ministry/file` | 接收加密 multipart 分片，并为 307 文件类请求提供可验证证据 |
| 设备管理 direct API | `/api/miit-report/device-management/*` | 保留主干既有的本地持久化与部侧直报链路 |

## 307 处理边界

- `tstType=1/2/4`：仅在匹配到完整、已落盘、解压成功且方向为 RECEIVE 的文件证据后成功。
- `tstType=3/5/6`：当前无权威数据源和已验收的出站文件导出能力，内层返回 `tstProcRslt=-1`；不伪造文件或成功结果。
- 外层 ACK 成功仅表示协议报文已受理，不能替代真实文件导出或生产部委联调成功。

## 设备管理 direct API

现有 API 覆盖设备信息、策略、监测数据、平台事件和报告文件。调用先保存本地状态、审计或文件记录；在主干定义的上报条件满足时，继续按 `UPSTREAM_*` 配置直报部侧。

本地持久化不是“已上报成功”的替代语义：上游未配置或出站失败会明确返回失败，前端应以实际接口响应判断结果。当前 feature 未修改前端代码或 UI，只验证后端调用方契约。

## 数据库与部署

- [可运行增量 DDL](sql/device_management_handoff.sql) 只包含本 feature 的两项数据库变更：`object_id` 扩容，以及单例 key 唯一约束。
- 它不建表、不补旧字段、不改已有索引、不做兼容检测或数据清洗；`uk_file_chunk` 与 `uk_mma_order` 属于主干基线。回滚边界见 [运维说明](../../ops.md)。
- 不要以全量 `vul.sql` 作为本 feature 的运维脚本。

## 本地复现

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\test_ministry_contract_templates.py -q
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\test_ministry_test_data_307_service.py -q
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m pytest tests\test_device_management_handoff_sql.py -q
```
