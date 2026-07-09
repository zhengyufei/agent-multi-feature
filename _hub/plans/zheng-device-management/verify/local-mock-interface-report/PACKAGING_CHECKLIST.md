# Packaging Checklist

在交付 `local-mock-interface-report/` 前逐项确认。本文件可以保留在报告包内，也可以复制到 feature 的 `verify/` 目录作为出包记录。

## 内容完整性

- [x] `REPORT.md` 已替换所有模板占位符。
- [x] `OPS_INTERFACE_GUIDE.md` 已替换所有模板占位符。
- [x] `run-results.md` 已替换所有模板占位符，并包含真实命令和输出。
- [x] `docs/local-python-env.md` 已替换所有模板占位符，并记录绝对 Python 路径。
- [x] `requests/` 每个 case 都有一个 `.json`。
- [x] `responses/` 每个 case 都有一个同名 `.json`。
- [x] acceptance summary、环境说明、前端 API 评审等引用文档都在 `docs/` 内。
- [x] 当前 feature 未纳入外部 Apifox 历史回放线，未保留 `historical-apifox-replay/`。

## 口径检查

- [x] 报告明确说明本地 mock / contract / fixture 自证不等同生产部委联调。
- [x] 每个 case 的等级为 `L1 route`、`L2 ACK`、`L3 business evidence`、`L4 closed loop` 或 `LIVE`。
- [x] 只有 ACK 的 case 没有写成 L3/L4。
- [x] 只有本地闭环的 case 没有写成生产部委联调。
- [x] 历史 Apifox 数据没有替代当前 feature 主矩阵。
- [x] 跳过项和非目标已明确说明。

## 本地检查命令

在 PowerShell 中从 workspace 根目录执行，并把结果写回 `run-results.md` 或 feature evidence：

```powershell
$report = "_hub\plans\<feature-id>\verify\local-mock-interface-report"

rg -n "\{\{[^}]+\}\}" $report
rg -n "PYTHONPATH|Codex bundled|cache\\codex-runtimes|docs/apifox-extracted|asset-dispatch-apifox|\\u[0-9a-fA-F]{4}|\.format\(|%s" `
  "$report\REPORT.md" `
  "$report\OPS_INTERFACE_GUIDE.md" `
  "$report\run-results.md" `
  "$report\docs\local-python-env.md"

Get-ChildItem $report -Recurse -Directory -Filter "__pycache__"
Get-ChildItem $report -Recurse -Directory -Filter ".pytest_cache"
Get-ChildItem $report -Recurse -File -Filter "*.pyc"
```

## 链接和打包

- [x] Markdown 本地链接已检查，所有链接目标都在报告包内。
- [x] `requests/` 与 `responses/` 数量一致。
- [x] 没有重复 raw Apifox JSON 被放入 `docs/`。
- [x] 没有 `__pycache__`、`.pytest_cache`、`.pyc`。
- [x] 当前未生成外发 zip。
- [x] 当前无 zip 产物需要复核。
