# Hub Templates

本目录保存跨 feature 复用的交付件和控制面模板。

## 当前模板

| 模板 | 用途 |
| --- | --- |
| [deliverables/local-mock-interface-report](deliverables/local-mock-interface-report/) | 本地接口模拟测试报告包，面向运维、部署评审和低信任交接。 |

## 使用原则

- `_hub/plans/_TEMPLATE/` 负责每个 feature 默认生成的计划骨架。
- `_hub/templates/` 负责按需复制的交付件模板。
- 标准交付件以目录内容为准；zip 只作为需要外发时的可选打包产物。

