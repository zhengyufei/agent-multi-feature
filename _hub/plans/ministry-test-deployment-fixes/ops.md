# 运维 - ministry-test-deployment-fixes

记录必须在常规 code review 之外检查或执行的部署相关变更。
不适用的章节写“无”。

## 需要部署或重启的 Services

- `vul` backend

## 配置变更

无

## 数据变更

> **仅限测试环境，禁止在生产库执行。**

不含 DDL，也不修改枚举表。部署代码后，先确认当前连接确实是目标测试库：

```powershell
$env:PGPASSWORD = "<测试库密码>"
try {
  & "<PostgreSQL bin>\psql.exe" `
    -h "<测试库地址>" -p 5432 -U "<测试库用户>" -d "<测试库名>" `
    -c "SELECT current_database(), inet_server_addr(), inet_server_port();"
  if ($LASTEXITCODE -ne 0) { throw "测试库连接身份检查失败，已停止。" }
} finally {
  Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
}
```

人工核对数据库名、地址和端口无误后执行初始化：

```powershell
$env:PGPASSWORD = "<测试库密码>"
try {
  & "<PostgreSQL bin>\psql.exe" `
    -h "<测试库地址>" -p 5432 -U "<测试库用户>" -d "<测试库名>" `
    -f "<代码目录>\backend\sql\ops\test_deployment_fixture_data.sql"
  if ($LASTEXITCODE -ne 0) { throw "联调数据初始化失败，已停止。" }

  & "<PostgreSQL bin>\psql.exe" `
    -h "<测试库地址>" -p 5432 -U "<测试库用户>" -d "<测试库名>" `
    -c "SELECT (SELECT count(*) FROM command_statistics WHERE snapshot_payload #>> '{pageMetadata,fixture}' = 'MOCK-DEPLOYMENT-20260722') AS command_count, (SELECT count(*) FROM tas_statistics WHERE snapshot_payload #>> '{pageMetadata,fixture}' = 'MOCK-DEPLOYMENT-20260722') AS ledger_count, (SELECT count(*) FROM test_data_interaction WHERE data_content ->> 'fixture' = 'MOCK-DEPLOYMENT-20260722') AS interaction_count;"
  if ($LASTEXITCODE -ne 0) { throw "联调数据计数检查失败，已停止。" }
} finally {
  Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
}
```

最终计数必须为 `3 / 3 / 6`。重复执行不会新增记录；若固定编号已被非本脚本数据占用，脚本会报错并整体回滚。脚本只写入：

- 接口 25 指令统计 3 条；
- 接口 26 台账统计 3 条；
- 测试数据交互类型 1 至 6 各 1 条；
- 不写 `file_transfer_record`，不触发部侧上报。

联调结束后如需清理：

```powershell
$env:PGPASSWORD = "<测试库密码>"
try {
  & "<PostgreSQL bin>\psql.exe" `
    -h "<测试库地址>" -p 5432 -U "<测试库用户>" -d "<测试库名>" `
    -f "<代码目录>\backend\sql\ops\test_deployment_fixture_cleanup.sql"
  if ($LASTEXITCODE -ne 0) { throw "联调数据清理失败，已停止。" }

  & "<PostgreSQL bin>\psql.exe" `
    -h "<测试库地址>" -p 5432 -U "<测试库用户>" -d "<测试库名>" `
    -c "SELECT (SELECT count(*) FROM command_statistics WHERE snapshot_payload #>> '{pageMetadata,fixture}' = 'MOCK-DEPLOYMENT-20260722') AS command_count, (SELECT count(*) FROM tas_statistics WHERE snapshot_payload #>> '{pageMetadata,fixture}' = 'MOCK-DEPLOYMENT-20260722') AS ledger_count, (SELECT count(*) FROM test_data_interaction WHERE data_content ->> 'fixture' = 'MOCK-DEPLOYMENT-20260722') AS interaction_count;"
  if ($LASTEXITCODE -ne 0) { throw "清理后计数检查失败，已停止。" }
} finally {
  Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
}
```

清理后计数必须为 `0 / 0 / 0`。清理脚本同时校验固定编号和数据标识，只删除本脚本拥有的 12 条模拟记录，不使用模糊匹配。

## Jobs / Schedules

无

| Job | 变更 | 备注 |
|---|---|---|
| | | |

## 回滚清单

- [ ] 回退后端代码以恢复旧 `logIds` 请求契约。
- [ ] 按清理 SQL 删除固定测试记录。
- [ ] 确认未修改数据库枚举。

