# Local Python Test Environment

本文档记录本报告包使用的长期维护测试环境。该环境位于当前 feature worktree 根目录，由 `uv` 管理，供 `vul/backend`、`cheng-mock-suite`、`cheng-acceptance-tests` 和 `historical-apifox-replay` 共享。

## 环境位置

- Feature root: `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32`
- Python: `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe`
- Python version: `3.11.15`
- uv: `C:\Users\catwo\.local\bin\uv.exe`

## 背景

当前机器的 `D:\Programs\Miniconda3\envs\vul-backend-py311` 会在 `import select` 时被 Windows Code Integrity / Smart App Control 拦截，拦截文件为：

```text
D:\Programs\Miniconda3\envs\vul-backend-py311\DLLs\select.pyd
```

事件日志为 `Microsoft-Windows-CodeIntegrity/Operational`，事件 ID 为 `3033/3077`。因此本报告不再使用该 conda 环境作为正式 pytest 入口。

## 重建命令

```powershell
cd D:\work\multi-feature_cheng
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://astral.sh/uv/install.ps1 | iex"

cd D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32
& 'C:\Users\catwo\.local\bin\uv.exe' python install 3.11
& 'C:\Users\catwo\.local\bin\uv.exe' python pin 3.11
& 'C:\Users\catwo\.local\bin\uv.exe' venv --python 3.11 .venv
& 'C:\Users\catwo\.local\bin\uv.exe' pip install --python .venv\Scripts\python.exe -r vul\backend\requirements.txt -e cheng-mock-suite -e cheng-acceptance-tests
```

## 最小健康检查

```powershell
cd D:\work\multi-feature_cheng
& 'D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe' -c "import select, pytest, fastapi, sqlalchemy, sqlmodel, gmssl, requests, yaml; print('env-ok'); print(select.__file__); print(pytest.__version__)"
```

本机结果：

```text
env-ok
C:\Users\catwo\AppData\Roaming\uv\python\cpython-3.11-windows-x86_64-none\DLLs\select.pyd
9.1.1
```

## 运行入口

所有 pytest 命令均使用：

```powershell
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe -m pytest
```

不要使用裸 `python`、裸 `pytest`，也不要使用旧的 `vul-backend-py311` conda 环境作为本报告的正式测试入口。
