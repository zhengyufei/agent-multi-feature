# 交付包检查清单

## 内容

- [x] `REPORT.md`、`OPS_INTERFACE_GUIDE.md`、`run-results.md` 已中文化。
- [x] 主报告含“简说”和逐 case 的“详细解释”。
- [x] `requests/` 与 `responses/` 各 12 份，名称一一对应。
- [x] `docs/` 包含中文环境说明、调用方契约评审和原始验收证据。
- [x] `sql/device_management_handoff.sql` 为可运行 PostgreSQL 增量 DDL。

## 口径

- [x] 明确本地 mock/contract/fixture 验收不等同生产部委联调。
- [x] 307 的 `tstType=1/2/4` 标为文件交付关联证据。
- [x] 307 的 `tstType=3/5/6` 标为明确不可用证据，不写成已实现导出。
- [x] 前端仅作为 API 调用方契约参考，不声明 UI 验收。

## 检查命令

```powershell
$report = 'D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\verify\local-mock-interface-report'
Get-ChildItem $report -Recurse -Directory -Filter '__pycache__'
Get-ChildItem $report -Recurse -File -Filter '*.pyc'
rg -n 'TODO|FIXME|待办|待补|\?\?\?' $report
```

## 打包

- [x] 所有 Markdown 本地链接已检查。
- [x] 无 `__pycache__`、`.pytest_cache` 或 `.pyc`。
- [x] 本 feature 的常规交付不要求 zip；如需外发压缩包，应在最终内容刷新后另行生成并复核。
