# 本地服务调用方契约验收

## 验收目标

本证据针对当前 feature worktree 启动的真实本地后端服务，通过 HTTP 调用设备管理 API，并使用本地 PostgreSQL `dev_test_vul` 验证后端调用方契约。它不证明前端 UI 行为。

- 服务地址：`http://127.0.0.1:8000`
- API 前缀：`/api/miit-report/device-management`
- 后端：`features/zheng-device-management/vul/backend`
- 验收仓：`features/zheng-device-management/cheng-acceptance-tests`

## 数据库准备

验收准备程序会创建所需 SQLModel 表、检查审计/文件约束并准备 replay 探针数据。生产环境应执行 [包内 DDL](../sql/device_management_handoff.sql) 的前后检查；该 DDL 只包含当前 feature 的窄增量，不要把全量 `vul.sql` 当作本 feature 的运维脚本。

## 服务启动示例

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
$env:DB_HOST='127.0.0.1'
$env:DB_PORT='5432'
$env:DB_NAME='dev_test_vul'
$env:SCHEDULER_ENABLED='false'
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

## 场景与结果

| 场景 | 覆盖内容 |
| --- | --- |
| 鉴权边界 | 缺失 bearer token 返回 401 |
| 设备与策略 | 设备 hash、登记、策略保存/读取/历史 |
| 监控与事件 | 监控保存/读取、平台事件创建/查询 |
| 文件边界 | 列表、生成本地记录、删除、不存在文件和缺失上传文件 |

最新调用方契约套件结果为 `5 passed`，原始逐用例结果见 [acceptance-round17-frontend](acceptance-round17-frontend/summary.md)。正向 OSS 上传依赖真实 OSS，不作为本 feature 本地闭环成功条件。

## 结论

当前 direct API 已满足本 feature 的后端调用方契约。前端源代码未被修改；只有产品需要 307 查询、文件 metadata 查看或 replay 操作时，才应另起 feature 设计新的 direct API。
