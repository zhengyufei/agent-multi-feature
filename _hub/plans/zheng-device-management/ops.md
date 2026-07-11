# 运维说明 - zheng-device-management

## 部署范围

- `vul`：部署后重启后端服务，并按本文件的 PostgreSQL 步骤完成校验。
- `cheng-mock-suite`、`cheng-acceptance-tests`：仅用于合同与验收验证，不部署到生产。
- 设备管理 direct API 保留主干既有的“本地持久化 + 按业务条件直报部侧”语义。数据库记录用于状态、审计和查询，不替代部侧调用成功；上游地址未配置时，调用会在出站前明确失败。

## 配置与运行前提

- 生产服务没有新增配置键，沿用现有 `UPSTREAM_*`、PostgreSQL、Redis 和部委加解密配置。
- `UPSTREAM_BASE_URL` 必须指向实际部侧环境；空值是受控失败，不应通过本地写库绕过。
- 验收工具的 PostgreSQL 写入保护只允许 loopback 测试库，物理隔离的其他目标必须显式设置 `CHENG_ACCEPT_ALLOW_PG_WRITES=1`；该开关不属于生产服务配置。
- 无新增定时任务或调度策略变更。

## 数据库变更

执行文件：

```text
features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql
```

该文件是**纯 feature 增量脚本**，不是三张表的 bootstrap 脚本。它只做以下事项：

1. 将 `file_transfer_record.object_id` 扩容至 `VARCHAR(1024)`。
2. 为 `key_value_store.key` 增加 `uk_key_value_store_key` 唯一约束。

脚本不会建表、加历史字段、修改已有索引、做兼容检测或清洗旧数据。`uk_file_chunk` 与 `uk_mma_order` 属于基线数据库，不属于本 feature 的 SQL 交付。

## 回滚边界

- 代码回滚不要求回滚这两个唯一约束或字段扩容；保留更安全，且不会破坏主干。
- 如确需删除约束，必须由 DBA 基于备份和现网依赖单独评估；本交付件不提供自动 DROP 脚本。

## 验证命令

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q

cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-mock-suite
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q

cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
conda run --no-capture-output -n vul-backend-py311 python -m pytest -q
```
