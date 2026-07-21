# 三个高优先级 Tab 枚举升级实施计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 为三个高优先级 Tab 生成可重复执行的 PostgreSQL 枚举升级脚本，并将执行、验证和回滚方式以中文补充到当前 feature 的 `ops.md`。

**Architecture:** 保持现有 `GET /api/enum-options` 和前端枚举 store 不变。独立 SQL 用临时期望值表作为唯一数据源，在显式事务内按分类 `code` 和选项 `(category_id, code)` UPSERT；上线文档把它安排在结构升级成功之后、代码部署之前。

**Tech Stack:** PostgreSQL 18、psql、FastAPI/SQLModel 现有枚举接口、Markdown 运维交付文档。

---

## 文件结构

- 新建 `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/sql/ops/priority_tabs_enum_options_upgrade.sql`：三个 Tab 的唯一枚举数据升级入口。
- 修改 `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/ops.md`：中文记录执行顺序、验证、接口检查和回滚。
- 不修改 `backend/app/api/enum_option.py`、前端代码或全量初始化脚本。

### Task 1：固化本地数据库与接口基线

**Files:**
- Read: `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/app/api/enum_option.py`
- Read: `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/frontend/src/store/modules/enum.js`
- Read: `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/.env.dev.local`

- [ ] **Step 1: 只读核对表和约束**

使用 `.env.dev.local` 中的连接参数但不输出密码，查询 `enum_category`、`enum_option`、`uk_enum_category_code`、`uk_enum_option` 和 `fk_eo_category`。

- [ ] **Step 2: 记录基线结果**

预期本地库为 `dev_test_vul`；两张表存在且唯一约束完整。记录当前分类数和选项数，作为执行前证据。

### Task 2：生成独立幂等枚举 SQL

**Files:**
- Create: `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/sql/ops/priority_tabs_enum_options_upgrade.sql`

- [ ] **Step 1: 建立事务和前置检查**

脚本必须使用：

```sql
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '2min';

DO $$
BEGIN
    IF to_regclass('public.enum_category') IS NULL
       OR to_regclass('public.enum_option') IS NULL THEN
        RAISE EXCEPTION 'enum_category and enum_option must exist before enum upgrade';
    END IF;
END $$;
```

- [ ] **Step 2: 建立临时期望值表并写入完整码表**

临时表字段固定为：

```sql
CREATE TEMP TABLE priority_tabs_enum_expected (
    category_code VARCHAR(64) NOT NULL,
    category_name VARCHAR(128) NOT NULL,
    category_description TEXT,
    option_code VARCHAR(64) NOT NULL,
    option_name VARCHAR(128) NOT NULL,
    option_description TEXT,
    sort_order INTEGER NOT NULL,
    PRIMARY KEY (category_code, option_code)
) ON COMMIT DROP;
```

写入下列精确数据：

- `platform_log_type`：`1000 平台自定义系统日志`、`1010 漏管平台维护日志`、`1020 系统漏洞排查/弱口令扫描日志`、`1030 系统漏洞利用日志`、`1040 系统漏洞修复日志`、`1050 漏洞安全验证日志`、`1060 产品漏洞预警日志`、`1070 产品漏洞验证日志`、`1080 网络渗透测试日志`、`1090 产品漏洞挖掘日志`。
- `audit_action`：`1 下发排查任务（系统漏洞排查、弱口令扫描、产品漏洞预警）`、`2 获取任务进度`、`3 暂停/停止排查任务`、`4 恢复排查任务`、`5 获取任务结果（含人工排查）`、`6 利用取证成功（系统漏洞利用）`、`7 指派修复工单`、`8 修复完成上报（系统漏洞修复）`、`9 下发验证任务（漏洞安全验证）`、`10 获取验证任务结果`、`11 任务下发（产品漏洞挖掘/验证/分类）`、`12 验证处置完毕（产品漏洞验证、产品漏洞分类）`、`13 任务输入（网络渗透测试、产品漏洞挖掘、POC 开发验证）`、`14 状态上报`、`15 结果输出`、`101 登录（漏管平台维护）`、`102 登出`、`201 时钟事件（漏管平台运行）`。
- `platform_log_level`：`1 监测告警`、`2 运行事件`、`3 漏洞管理`、`255 其他/未知`。
- `platform_log_result`：`0 成功`、`1 失败`。
- `tst_type`：`1 预警资产数据下发`、`2 VPT 系统漏洞定级数据下发`、`3 漏管台账日志查询请求`、`4 VPT 文件下发`、`5 系统漏洞查询`、`6 系统漏洞组合查询`。
- `test_data_status`：`0 待处理`、`1 已完成`、`2 失败`、`3 处理中`。
- `sys_vuln_status`：`0 潜在预警`、`1 初始发现`、`2 已验证有效`、`3 已验证误报`、`5 已修复`、`6 核验修复中`、`7 核验未修复`、`8 验证失败`、`9 修复失败`、`10 核验失败`。
- `product_vuln_level`：A.7 的 `5 极高`、`4 高`、`3 中`、`2 低`、`1 提示`、`0 无漏洞`。
- `unscreened_reason`：`0 业务连续性（升级中、保障中等）`、`1 资产白名单`、`2 未上线`、`3 网络波动`、`4 防护设备隔离`、`5 权限不足`、`6 扫描资源不足`、`99 其他`。
- `business_statistics_interface`：`25 指令统计表上报`、`26 台账统计表上报`。

临时表必须有 10 个分类和 70 个目标选项；使用 `DO` 块在 UPSERT 前断言这两个数量。

- [ ] **Step 3: 同步历史显式 ID 导致的序列落后**

在锁定两张枚举表后，仅当表中最大 ID 大于对应序列当前值时向前推进序列，不能降低序列值。序列名使用 `pg_get_serial_sequence` 动态取得，不硬编码。

```sql
LOCK TABLE public.enum_category, public.enum_option IN SHARE ROW EXCLUSIVE MODE;

DO $$
DECLARE
    target_table REGCLASS;
    sequence_name TEXT;
    maximum_id BIGINT;
    sequence_value BIGINT;
BEGIN
    FOREACH target_table IN ARRAY ARRAY[
        'public.enum_category'::REGCLASS,
        'public.enum_option'::REGCLASS
    ] LOOP
        sequence_name := pg_get_serial_sequence(target_table::TEXT, 'id');
        IF sequence_name IS NULL THEN
            RAISE EXCEPTION 'missing id sequence for %', target_table;
        END IF;
        EXECUTE format('SELECT COALESCE(MAX(id), 0) FROM %s', target_table)
            INTO maximum_id;
        EXECUTE format('SELECT last_value FROM %s', sequence_name)
            INTO sequence_value;
        IF maximum_id > sequence_value THEN
            PERFORM setval(sequence_name, maximum_id, TRUE);
        END IF;
    END LOOP;
END $$;
```

- [ ] **Step 4: UPSERT 分类和选项**

分类按 `enum_category(code)` 冲突更新中文名称和说明；选项通过分类 code 解析真实 `category_id`，按 `enum_option(category_id, code)` 冲突更新中文名称、说明和排序。不得删除历史扩展选项。

```sql
INSERT INTO public.enum_category (code, name, description)
SELECT DISTINCT category_code, category_name, category_description
FROM priority_tabs_enum_expected
ON CONFLICT (code) DO UPDATE
SET name = EXCLUDED.name,
    description = EXCLUDED.description;

INSERT INTO public.enum_option (category_id, code, name, description, sort_order)
SELECT category.id, expected.option_code, expected.option_name,
       expected.option_description, expected.sort_order
FROM priority_tabs_enum_expected AS expected
JOIN public.enum_category AS category
  ON category.code = expected.category_code
ON CONFLICT (category_id, code) DO UPDATE
SET name = EXCLUDED.name,
    description = EXCLUDED.description,
    sort_order = EXCLUDED.sort_order;
```

- [ ] **Step 5: 在提交前断言最终数据**

将临时期望值表与实际两表按分类 code、选项 code 连接；任何分类缺失、选项缺失、中文名称不一致或排序不一致都 `RAISE EXCEPTION`。校验通过后 `COMMIT`。

### Task 3：用中文更新 feature 运维文档

**Files:**
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/ops.md`

- [ ] **Step 1: 增加“三个高优先级 Tab 枚举数据升级”章节**

章节说明接口路径、十个分类、通用 `code` 返回字符串，以及业务接口提交数字枚举时由前端转为 number。

- [ ] **Step 2: 写清执行顺序**

在结构升级和必要索引完成后、部署新代码前执行：

```powershell
psql -v ON_ERROR_STOP=1 -f backend/sql/ops/priority_tabs_enum_options_upgrade.sql
```

不得用 `enum_data.sql` 或 `enum_data_1.sql` 代替旧库升级脚本。

- [ ] **Step 3: 写入验证 SQL 和失败处理**

验证十个分类、目标选项数、重复计数，并要求连续执行两遍后快照摘要不变。任一步报错时停止代码部署，保留事务回滚结果并修复数据库约束或历史冲突后重跑。

- [ ] **Step 4: 写入回滚策略**

默认保留枚举数据。复用分类不得整类删除；五个新增分类只有在前后端均回滚、完成枚举表备份且确认无其他消费者后才能单独评审删除。

### Task 4：在本地 PostgreSQL 执行和验证

**Files:**
- Verify: `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/sql/ops/priority_tabs_enum_options_upgrade.sql`
- Verify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/ops.md`

- [ ] **Step 1: 第一次执行 SQL**

从 `.env.dev.local` 安全读取连接信息，使用本地 psql 对 `dev_test_vul` 执行脚本。预期退出码 `0`，目标分类 `10`，目标选项 `70`。

- [ ] **Step 2: 获取第一次确定性快照**

按 `category_code, sort_order, option_code` 排序后，对分类 code、名称、选项 code、名称和排序拼接结果计算 MD5，并保存为 PowerShell 变量，不写入仓库。

- [ ] **Step 3: 第二次执行并比较快照**

再次执行同一 SQL，重新计算摘要。两个摘要必须相同，重复分类和重复选项查询都必须返回 `0`。

- [ ] **Step 4: 直接调用现有枚举服务函数**

使用 feature `.venv`、`ENV_FILE=.env.dev.local` 和真实异步数据库 session 调用 `get_all_enum_options(None, session)`；断言响应 `code=200`，上述十个分类均在 `data` 中，并确认选项字段仍为 `id/category_id/code/name`。

- [ ] **Step 5: 文档和差异检查**

运行 `git diff --check`；检查 SQL/ops 中无密码、密钥、真实外部地址，且本次没有修改后端 Python 或前端文件。

## 完成边界

本计划只生成 SQL 和运维文档并在用户指定的本地 PostgreSQL 验证，不提交、不推送，也不继续此前暂停的 review 修复。

## 执行结果（2026-07-21）

- Task 1 完成：本地 `dev_test_vul` 的两张枚举表存在，三个唯一/外键约束完整，执行前分类和选项均为 0。
- Task 2 完成：已生成独立事务脚本，内置 10 个分类、70 个目标选项、序列前移保护、UPSERT 和提交前断言。
- Task 3 完成：`ops.md` 已用中文补充接口用法、执行顺序、验证、失败处理、本地证据和回滚。
- Task 4 完成：脚本连续执行两遍摘要均为 `dcdab24e5e2163073bbdd918ced6e02a`；重复分类和选项均为 0；真实枚举服务函数返回 10 个分类、70 个选项，`code` 类型为字符串。
- 本计划没有修改 `backend/app/api/enum_option.py` 或前端枚举 store，没有提交或推送实现文件。
