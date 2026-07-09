# Local Mock Interface Report Template

本模板用于生成 Cheng feature 的本地接口验收交付件。它面向运维、部署评审、低信任交接和后续 new session 复核，目标是让每个交付结论都有可追溯的输入、输出、命令、环境和边界说明。

正式交付目录放在：

```text
_hub/plans/<feature-id>/verify/local-mock-interface-report/
```

## 使用方式

1. 复制本目录中的模板文件到目标 feature 的 `verify/local-mock-interface-report/`。
2. 将所有 `{{...}}` 占位替换为当前 feature 的真实内容。
3. 删除不适用的可选章节；不能删除的必填章节应写“无”并说明原因。
4. 从真实测试或 fixture 产出 `requests/*.json` 与 `responses/*.json`，保证同名配对。
5. 将协议解析、acceptance summary、环境说明等引用文档复制到 `docs/` 内，报告不要链接到包外路径。
6. 如收到外部 Apifox 历史数据，才启用 `historical-apifox-replay/`；它必须与当前 feature 主矩阵保持独立。
7. 按 `PACKAGING_CHECKLIST.md` 完成交付前检查。

## 目录契约

```text
local-mock-interface-report/
  REPORT.md
  OPS_INTERFACE_GUIDE.md
  run-results.md
  PACKAGING_CHECKLIST.md
  requests/
    <case>.json
  responses/
    <case>.json
  docs/
    local-python-env.md
    <protocol-or-acceptance-source-copy>.md
  historical-apifox-replay/              # 可选
    README.md
    run-results.md
    run_replay_checks.py
    source/raw-apifox-export.json
    extracted/index.json
    extracted/APIFOX_IMPORT_NOTES.md
    extracted/<case>.json
    extracted/<script>.js
    current-ministry-receive-envelopes/<case>.json
    tests/test_historical_apifox_replay.py
```

## 证据等级

| 等级 | 名称 | 可以声明 | 不能声明 |
| --- | --- | --- | --- |
| L1 | route | 路由识别、拒绝保护、unknown subtype 等保护生效 | 接口业务成功 |
| L2 | ACK | 信封、加解密边界、`statusCode`、基础参数校验和 ACK 稳定 | 本地业务落库或闭环 |
| L3 | business evidence | 本地业务证据可追踪，例如落库、状态、文件 metadata、查询响应文件说明 | 完整请求/回调/文件闭环 |
| L4 | closed loop | 请求、回调、文件、幂等、重试或查询链路在本地形成闭环 | 生产部委联调通过 |
| LIVE | joint/integration | 真实环境或真实对端联调的实测结果 | 用本地 mock 冒充 live 结果 |

填写报告时，按真实证据选择最低可信等级。只有 ACK 的接口不要写成 L3/L4；只有本地闭环的接口不要写成生产部委联调。

## 与 feature-verify 的关系

- `verify/EVIDENCE.md` 是 formal verification 证据，关注测试、reviewer 裁决和 PASS/FAIL。
- `verify/REVIEW_LOOP.md` 是开发后 review loop 记录。
- `verify/local-mock-interface-report/` 是可交付报告包，关注验收矩阵、输入输出样例、运行环境、运维说明和边界说明。

三者可以互相引用，但职责不要混在一起。

