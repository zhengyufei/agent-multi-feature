# 当前 Feature 系统矩阵运行结果

## 环境

- 日期：2026-07-12
- 后端：当前 `vul` feature 分支，`http://127.0.0.1:8002`
- 配置：`ENV_FILE=.env.dev.local`、`SCHEDULER_ENABLED=false`
- PostgreSQL：`127.0.0.1:5432/vul`
- Redis：`127.0.0.1:6379`
- 请求入口：`POST /api/ministry/receive`
- 本轮序列：`1783809208250264500`

## 执行命令

```powershell
& '..\.venv\Scripts\python.exe' tools\run_current_feature_system_matrix.py `
  --backend-url http://127.0.0.1:8002 `
  --env-file '..\vul\backend\.env.dev.local' `
  --report-dir 'reports\current_feature_evaluation_20260712'
```

## 精确结果

```text
collected 4 items
tests/blackbox/ministry/test_current_feature_system_builder.py ...
tests/scenario/ministry/test_current_feature_system_matrix.py .
4 passed in 5.02s
```

- 构造器合同：3 passed。
- 真实 HTTP + PostgreSQL 系统场景：1 passed，场景内部依次执行 10 个接口。
- 10 个接口均为 HTTP 200、`statusCode=0`、审计 `responded`、业务证据不少于 1 条。
- 请求、响应、审计和业务结果均已复制到 `evidence/interface-*/`。
- 本轮只运行测试和更新报告，没有修改生产代码。

完整 pytest 结果：[summary.md](evidence/summary.md)、[manifest.json](evidence/manifest.json)。
