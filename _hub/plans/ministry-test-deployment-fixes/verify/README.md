# Verify Deliverables

本目录用于保存 feature 的验证证据和可交付验收材料。

## 常规文件

- `EVIDENCE.md`: `feature-verify` 的正式验证证据，记录测试命令、reviewer 裁决、未解决项和 PASS/FAIL。
- `REVIEW_LOOP.md`: `feature-review-loop` 的多轮审查记录。
- `local-mock-interface-report/`: 面向运维、部署评审或低信任交接的本地接口验收报告包。

## 本地接口报告包

需要验收交付件时，从以下模板复制：

```text
_hub/templates/deliverables/local-mock-interface-report/
```

目标目录：

```text
_hub/plans/<feature-id>/verify/local-mock-interface-report/
```

报告包应至少包含：

```text
REPORT.md
OPS_INTERFACE_GUIDE.md
run-results.md
requests/
responses/
docs/
```

如收到外部 Apifox 历史数据，才保留 `historical-apifox-replay/`，且不得把历史数据混入当前 feature 主交付矩阵。

## 证据等级

| 等级 | 名称 | 含义 |
| --- | --- | --- |
| L1 | route | 路由识别、拒绝保护、unknown subtype 等保护生效。 |
| L2 | ACK | 信封、`statusCode`、基础参数校验和 ACK 稳定。 |
| L3 | business evidence | 本地业务证据可追踪，例如落库、状态、文件 metadata、查询响应文件说明。 |
| L4 | closed loop | 请求、回调、文件、幂等、重试或查询链路在本地形成闭环。 |
| LIVE | joint/integration | 真实环境或真实对端联调的实测结果。 |

只按真实证据声明等级。只有 ACK 的接口不要写成 L3/L4；本地 mock/contract 成功不要写成生产部委联调成功。

## zip 口径

zip 只是需要外发时的可选打包产物，不是 PlanX 的标准源交付件。标准交付件以目录内容为准；如果生成 zip，必须在最后一次编辑后重新生成，并重新打开确认关键文件和 cache 排除情况。


