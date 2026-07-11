# 交付包检查清单

## 内容

- [x] `REPORT.md`、`OPS_INTERFACE_GUIDE.md`、`run-results.md` 已按中文交付口径更新。
- [x] `requests/` 与 `responses/` 保留 12 组 307/协议回归证据。
- [x] `docs/` 包含环境、调用方契约和本地服务验收说明。
- [x] `sql/device_management_handoff.sql` 只包含本 feature 的两项 PostgreSQL DDL，不是表结构 bootstrap 脚本。

## 口径

- [x] 明确 mock/合同/本地 PostgreSQL 验收不等同生产部委联调。
- [x] `tstType=1/2/4` 标为已验证的文件关联证据。
- [x] `tstType=3/5/6` 标为明确不可提供结果，不声称已实现真实导出。
- [x] 设备管理 direct API 保留“本地持久化 + 按主干条件直报部侧”语义；本地记录不替代上报成功。
- [x] DDL 仅包含 `object_id` 扩容和 `uk_key_value_store_key` 唯一约束。

## 打包

- [x] 常规交付不要求 zip；如需外发压缩包，应在最终内容复核后另行生成。
- [ ] 外发前由交付人按 [运维说明](../../ops.md) 在目标环境执行 DDL 前后检查。
