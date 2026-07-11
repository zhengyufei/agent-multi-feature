# 本地 Python 验证环境

- Feature：`zheng-device-management`
- 工作区：`D:\work\multi-feature_cheng`
- Python：`D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe`
- Python 版本：`3.11.15`
- pytest 版本：`9.1.1`

本 feature 工作区没有共享 `.venv`。复现本包证据时，不要使用裸 `python` 或 `pytest`，应明确使用上述解释器或等价的 `conda run --no-capture-output -n vul-backend-py311 python`。

## 环境检查

```powershell
cd D:\work\multi-feature_cheng
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -c "import sys, select, pytest; print(sys.executable); print(sys.version.split()[0]); print(select.__file__); print(pytest.__version__)"
```

预期输出包含解释器路径、`3.11.15`、`select.pyd` 和 `9.1.1`。

## 数据库说明

- direct API 旧测试环境使用 `localhost:54321/dev_test_vul`。
- 本机 PostgreSQL 实际监听 `localhost:5432` 时，需按验收准备流程提供 `54321 -> 5432` 的临时 TCP 代理，或显式覆盖测试连接配置。
- 运行真实服务验收前，先确认主干基线已部署，再按 [可运行 DDL](../sql/device_management_handoff.sql) 和 [运维说明](../../../ops.md) 执行等效准备步骤。
