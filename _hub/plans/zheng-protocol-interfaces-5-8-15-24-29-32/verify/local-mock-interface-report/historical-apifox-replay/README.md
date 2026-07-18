# Historical Apifox Replay

这是一条独立的本地测试线，用来整理和验证对方提供的去年部侧下发 Apifox 数据。它不属于当前 feature 的 mock-suite、acceptance-tests 或 backend contract matrix，不和 `requests/` / `responses/` 的当前接口报告样例混用。

## 目录说明

- `source/raw-apifox-export.json`: 原始 Apifox 导出的英文命名副本。微信缓存中的原始文件不修改。
- `extracted/`: 从 Apifox 导出中拆出的历史指令数据和 common scripts。
- `current-ministry-receive-envelopes/`: 把历史指令数据包成当前 `/api/ministry/receive` 本地 DEBUG 明文信封的样例。
- `tests/`: 独立 pytest，用于验证这条历史回放线的数据整理结果。

## 当前历史数据

| 文件 | 路由 | 说明 |
| --- | --- | --- |
| `extracted/case-password-dict-sync-103.json` | `orderType=2, orderSubType=103` | 口令字典同步任务；当前后端 registry 中有 `PwdDictSyncHandler`。 |
| `extracted/case-system-workorder-check-3.json` | `orderType=1, orderSubType=3` | 旧系统工单排查请求；当前后端 registry 未登记该旧路由，作为历史兼容风险/冒烟输入保留。 |

## 推荐运行方式

使用当前 feature worktree 共享 `.venv` 正式运行 pytest。环境说明见 [local-python-env.md](../docs/local-python-env.md)。

```powershell
cd D:\work\multi-feature_cheng
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe -m pytest _hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\verify\local-mock-interface-report\historical-apifox-replay\tests -q
```

期望输出：

```text
5 passed
```

## 标准库 runner

`run_replay_checks.py` 保留为无 pytest 依赖的辅助检查，便于排查测试框架不可用时的数据整理问题。

```powershell
cd D:\work\multi-feature_cheng
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe _hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\verify\local-mock-interface-report\historical-apifox-replay\run_replay_checks.py
```

期望输出：

```text
historical-apifox-replay checks passed
```

## conda 环境说明

当前机器的 `vul-backend-py311` conda-forge Python 3.11 会在 `import select` 时被 Windows Code Integrity / Smart App Control 拦截。该环境不再作为本测试线的正式入口。

## 口径

- 这条线验证的是“历史 Apifox 数据是否整理完整、能否转换为当前本地 DEBUG receive 信封、当前后端对历史路由的登记状态是什么”。
- 它不改变生产代码，不替代当前 feature 接口3-8、11-12、15、17-19、21-22、24、26-27、29-32的最终验证结论；最终口径以 [EVIDENCE.md](../../EVIDENCE.md) 为准。
- `current-ministry-receive-envelopes/` 中的 `reqMsgCnt` 是本地 DEBUG 明文 JSON 字符串；生产/联调环境仍应按 SM2/SM4 流程加密。
- 原始微信文件和 `source/raw-apifox-export.json` 的 SHA256 均为 `7CD21E3BA9744F34392CB5DBA6FA5ABE85C55907487552B22F0C75337C5C1D9C`。
- 本机 Code Integrity 事件记录显示被拦截文件为 `D:\Programs\Miniconda3\envs\vul-backend-py311\DLLs\select.pyd`，事件 ID 为 3033/3077。
