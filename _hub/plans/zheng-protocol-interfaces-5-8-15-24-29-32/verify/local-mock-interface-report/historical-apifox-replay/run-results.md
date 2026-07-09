# Historical Apifox Replay 运行结果

## 命令

```powershell
cd D:\work\multi-feature_cheng
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe -m pytest _hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\verify\local-mock-interface-report\historical-apifox-replay\tests -q
```

## 结果

```text
.....                                                                    [100%]
5 passed in 0.06s
```

## 说明

- 原微信缓存文件未修改。
- `source/raw-apifox-export.json` 是报告包内的英文命名副本。
- 原始微信文件和英文命名副本的 SHA256 均为 `7CD21E3BA9744F34392CB5DBA6FA5ABE85C55907487552B22F0C75337C5C1D9C`，大小均为 `87408` 字节。
- 历史数据没有放入 `requests/` / `responses/` 当前 feature 接口矩阵，而是保留在 `historical-apifox-replay/` 独立测试线。
- `2-103` 口令字典同步在当前源码常量和 registry 源码中存在对应关系。
- `1-3` 系统工单排查是旧历史路由；当前源码中的系统漏洞工单路由是 31/32/33/34，因此该 case 被标记为历史兼容冒烟输入，不混入当前 feature 交付结论。

## 标准库 runner 结果

```powershell
cd D:\work\multi-feature_cheng
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe _hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\verify\local-mock-interface-report\historical-apifox-replay\run_replay_checks.py
```

```text
PASS check_raw_copy
PASS check_path_separation
PASS check_legacy_routes
PASS check_current_receive_envelopes
PASS check_current_source_route_status
historical-apifox-replay checks passed
```

## conda 环境说明

直接使用 `vul-backend-py311` conda 环境跑 pytest 时，本机会在 pytest 导入阶段失败：

```powershell
cd D:\work\multi-feature_cheng
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest _hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\verify\local-mock-interface-report\historical-apifox-replay\tests -q
```

```text
ImportError: DLL load failed while importing select: 应用程序控制策略已阻止此文件。
```

Windows Code Integrity 日志确认原因是 `D:\Programs\Miniconda3\envs\vul-backend-py311\DLLs\select.pyd` 不满足 Enterprise signing level requirements，事件 ID 为 3033/3077。

因此本报告改用 feature worktree 共享 `.venv` 作为正式测试环境。环境重建命令见 [local-python-env.md](../docs/local-python-env.md)。
