# Deliverable Templates

交付件模板用于把 feature 的验证证据整理成可审计、可复制、可交接的目录。

## 可用模板

| 模板 | 目标目录 | 适用场景 |
| --- | --- | --- |
| [local-mock-interface-report](local-mock-interface-report/) | `_hub/plans/<feature-id>/verify/local-mock-interface-report/` | 本地接口 mock / contract / fixture 自证、运维联调说明、历史 Apifox 数据解释。 |

## 约定

- 不要把模板目录直接当作 feature 证据；复制到具体 feature 的 `verify/` 下并替换占位。
- 不要把本地 mock 成功写成生产部委联调成功。
- 外部历史数据必须和当前 feature 主验收矩阵分开。

