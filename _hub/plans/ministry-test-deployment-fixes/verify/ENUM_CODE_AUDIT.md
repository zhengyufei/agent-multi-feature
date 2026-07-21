# 三个 Tab 枚举核对记录

## 数据源规则

- 唯一判定来源：测试环境数据库 `enum_category`、`enum_option`，即 `/api/enum-options` 的持久化来源。
- 不使用本地 `vul` 库或历史升级 SQL 替代测试环境实值。
- 本 feature 只同步接口文档，不修改枚举表和枚举接口代码。

## 待核对分类

`platform_log_type`、`audit_action`、`platform_log_level`、`platform_log_result`、`tst_type`、`test_data_status`、`sys_vuln_status`、`product_vuln_level`、`unscreened_reason`、`business_statistics_interface`。

## 当前状态

2026-07-22 已使用测试环境 `.env.dev` 的地址、端口、用户和库名执行只读查询；实现完成前再次重试，连接均在 8 秒后超时。未读取到任何测试库枚举值。因此当前不能宣称活动文档中的码表已与测试库一致，也没有拿本地值覆盖文档。

本地 `vul` 库只读预检查共查到 49 条、覆盖 5 类：`audit_action`、`product_vuln_level`、`sys_vuln_status`、`tst_type`、`unscreened_reason`。本地缺少另外 5 类，并且已发现部分名称与当前文档不同，因此本地结果只能用于暴露风险，不能作为测试环境最终值。

## 另一台 PC 执行

连接 VPN 后，在仓库根目录运行以下命令；把占位符替换为测试库连接信息：

```powershell
$env:PGPASSWORD = "<测试库密码>"
try {
  & "<PostgreSQL bin>\psql.exe" `
    -h "<测试库地址>" -p 5432 -U "<测试库用户>" -d "<测试库名>" `
    -f ".\_hub\plans\ministry-test-deployment-fixes\verify\query-enum-codes.sql" `
    2>&1 | Tee-Object ".\enum-code-result.txt"
  if ($LASTEXITCODE -ne 0) { throw "枚举只读查询失败。" }
} finally {
  Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
}
```

执行完成后保留根目录下的 `enum-code-result.txt`。该文件是下一步逐项修改接口文档的输入，不需要在测试库执行任何 INSERT、UPDATE 或升级 SQL。

独立 SQL 文件内容如下，便于在数据库客户端中直接复制执行：

```sql
SELECT
    c.code AS category_code,
    c.name AS category_name,
    o.code AS option_code,
    o.name AS option_name,
    o.sort_order
FROM enum_category c
JOIN enum_option o ON o.category_id = c.id
WHERE c.code IN (
    'platform_log_type',
    'audit_action',
    'platform_log_level',
    'platform_log_result',
    'tst_type',
    'test_data_status',
    'sys_vuln_status',
    'product_vuln_level',
    'unscreened_reason',
    'business_statistics_interface'
)
ORDER BY c.code, o.sort_order, o.id;
```

## 完成条件

- 十类枚举均得到测试库查询结果；缺失分类也要明确记录为“测试库缺失”，不能用本地默认值补齐。
- 活动文档中的每个数字编码、中文名称与测试库逐项一致。
- 如代码常量与测试库不一致，仅记录差异，不在本任务中静默修改代码。
