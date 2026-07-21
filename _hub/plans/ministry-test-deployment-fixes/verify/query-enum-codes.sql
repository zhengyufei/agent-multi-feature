\set ON_ERROR_STOP on

-- 只读：导出三个高优先级 Tab 涉及的枚举，供测试环境核对接口文档。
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
