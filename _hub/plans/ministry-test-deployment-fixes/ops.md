# 运维 - ministry-test-deployment-fixes

记录必须在常规 code review 之外检查或执行的部署相关变更。
不适用的章节写“无”。

## 需要部署或重启的 Services

- `vul` backend

## 配置变更

无

## 数据变更

不含 DDL。实施后登记联调数据写入与清理 SQL；SQL 只操作带固定 `MOCK-DEPLOYMENT-20260722` 标识的记录。

## Jobs / Schedules

无

| Job | 变更 | 备注 |
|---|---|---|
| | | |

## 回滚清单

- [ ] 回退后端代码以恢复旧 `logIds` 请求契约。
- [ ] 按清理 SQL 删除固定测试记录。
- [ ] 确认未修改数据库枚举。

