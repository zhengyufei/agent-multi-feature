# VUL 上线单文件执行手册

本文件包含数据库升级 SQL、配置模板、存储准备、部署与验证步骤。带到可连接 VPN 的运维电脑后，只需另外准备本次发布代码包；不依赖仓库中的其他说明或 SQL 文件。

## 1. 执行前准备

准备 PostgreSQL 客户端、目标环境数据库连接信息和发布代码包。停止旧后端，避免升级期间继续写入。

在 PowerShell 中设置数据库连接。密码应通过安全方式临时输入，不要写入本文件：

```powershell
$env:PGHOST = "<数据库地址>"
$env:PGPORT = "5432"
$env:PGUSER = "<数据库用户>"
$env:PGDATABASE = "<数据库名>"
$env:PGPASSWORD = Read-Host "数据库密码"
```

完整备份数据库：

```powershell
$backupFile = "vul-before-upgrade-$((Get-Date).ToString('yyyyMMdd-HHmmss')).dump"
pg_dump -Fc -f $backupFile
if ($LASTEXITCODE -ne 0) { throw "数据库备份失败" }
Get-Item $backupFile
```

## 2. 升级数据库

将下面完整 SQL 代码块保存为 `vul_upgrade.sql`，然后执行：

```powershell
psql -v ON_ERROR_STOP=1 -f .\vul_upgrade.sql
if ($LASTEXITCODE -ne 0) { throw "数据库升级失败，停止发布" }
```

说明：字段和约束升级各自提交；大表索引使用自动提交方式创建；枚举数据位于整份 SQL 的最后一段。任一错误都必须停止发布。

```sql
-- ============================================================================
-- zheng_protocol_interfaces_feature_upgrade.sql
-- ============================================================================
\set ON_ERROR_STOP on

BEGIN;

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30min';
SET LOCAL search_path = public, pg_catalog;

-- 字段和约束升级完成后，在本文件后续自动提交阶段创建在线索引。
DO $$
DECLARE
    missing_tables TEXT;
BEGIN
    SELECT string_agg(required_table, ', ' ORDER BY required_table)
    INTO missing_tables
    FROM unnest(ARRAY[
        'command_statistics',
        'file_transfer_record',
        'report_file_record',
        'sys_vul_statistics',
        'sys_vul_password_dict',
        'sys_vulnerability',
        'tas_statistics',
        'task',
        'test_data_interaction',
        'work_order'
    ]) AS required_table
    WHERE to_regclass('public.' || required_table) IS NULL;

    IF missing_tables IS NOT NULL THEN
        RAISE EXCEPTION 'feature upgrade missing prerequisite tables: %', missing_tables;
    END IF;
END $$;

-- COMMON_GATEWAY_DEPENDENCIES_BEGIN
-- 生产环境无自动迁移，统一入口的审计表必须随 feature 交付脚本补齐。
CREATE TABLE IF NOT EXISTS ministry_message_audit (
    id BIGSERIAL PRIMARY KEY,
    order_id VARCHAR(64),
    endpoint VARCHAR(128) NOT NULL DEFAULT '/api/ministry/receive',
    request_id VARCHAR(128),
    route_type INTEGER,
    route_sub_type INTEGER,
    outer_body JSONB,
    headers JSONB,
    inner_message JSONB,
    response_body JSONB,
    status VARCHAR(32) NOT NULL DEFAULT 'received',
    error_code VARCHAR(64),
    error_text TEXT,
    replay_count INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITHOUT TIME ZONE
        DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai'),
    updated_at TIMESTAMP WITHOUT TIME ZONE
        DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai'),
    CONSTRAINT uk_mma_order UNIQUE (order_id)
);

CREATE INDEX IF NOT EXISTS idx_mma_order_id ON ministry_message_audit(order_id);
CREATE INDEX IF NOT EXISTS idx_mma_route
    ON ministry_message_audit(route_type, route_sub_type);
CREATE INDEX IF NOT EXISTS idx_mma_status ON ministry_message_audit(status);

COMMENT ON TABLE ministry_message_audit IS
    '工信部统一入口原始报文、响应、错误和重复 orderID 审计表';
COMMENT ON COLUMN ministry_message_audit.order_id IS
    '工信部 orderID，成功和重放路径的幂等键';
COMMENT ON COLUMN ministry_message_audit.endpoint IS '工信部请求入口路径';
COMMENT ON COLUMN ministry_message_audit.request_id IS '请求跟踪ID';
COMMENT ON COLUMN ministry_message_audit.route_type IS 'dataType/orderType';
COMMENT ON COLUMN ministry_message_audit.route_sub_type IS
    'dataSubType/orderSubType';
COMMENT ON COLUMN ministry_message_audit.outer_body IS '外层原始信封';
COMMENT ON COLUMN ministry_message_audit.headers IS '请求头快照';
COMMENT ON COLUMN ministry_message_audit.inner_message IS '解密后的内层报文';
COMMENT ON COLUMN ministry_message_audit.response_body IS '响应信封快照';
COMMENT ON COLUMN ministry_message_audit.status IS
    'received/responded/replayed/failed';
COMMENT ON COLUMN ministry_message_audit.error_code IS '错误码';
COMMENT ON COLUMN ministry_message_audit.error_text IS '错误说明';
COMMENT ON COLUMN ministry_message_audit.replay_count IS
    '重复 orderID 命中次数';
-- COMMON_GATEWAY_DEPENDENCIES_END

-- INTERFACES_3_4_BEGIN
-- Historical epoch values are converted only after every non-sentinel value is validated.
DO $$
DECLARE
    discover_time_type TEXT;
    invalid_discover_time TEXT;
    max_discover_time_epoch CONSTANT NUMERIC := 253402271999;
BEGIN
    SELECT data_type
    INTO discover_time_type
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'sys_vulnerability'
      AND column_name = 'discover_time';

    IF discover_time_type IN (
        'smallint',
        'integer',
        'bigint',
        'numeric',
        'decimal',
        'real',
        'double precision',
        'character',
        'character varying',
        'text'
    ) THEN
        IF discover_time_type IN ('character', 'character varying', 'text') THEN
            SELECT discover_time::text
            INTO invalid_discover_time
            FROM sys_vulnerability
            WHERE discover_time IS NOT NULL
              AND CASE
                  WHEN btrim(discover_time::text) !~ '^[0-9]+([.][0-9]+)?$'
                  THEN TRUE
                  WHEN btrim(discover_time::text)::numeric = 0
                  THEN FALSE
                  ELSE btrim(discover_time::text)::numeric
                       NOT BETWEEN 1 AND max_discover_time_epoch
              END
            LIMIT 1;
        ELSE
            SELECT discover_time::text
            INTO invalid_discover_time
            FROM sys_vulnerability
            WHERE discover_time IS NOT NULL
              AND CASE
                  WHEN discover_time::text IN ('NaN', 'Infinity', '-Infinity')
                  THEN TRUE
                  WHEN discover_time::text::numeric = 0
                  THEN FALSE
                  ELSE discover_time::text::numeric
                       NOT BETWEEN 1 AND max_discover_time_epoch
              END
            LIMIT 1;
        END IF;

        IF invalid_discover_time IS NOT NULL THEN
            RAISE EXCEPTION
                'invalid sys_vulnerability.discover_time value: %. Expected NULL, sentinel 0, or epoch in range 1..%',
                invalid_discover_time,
                max_discover_time_epoch;
        END IF;

        ALTER TABLE sys_vulnerability
            ALTER COLUMN discover_time TYPE TIMESTAMP WITHOUT TIME ZONE
            USING CASE
                WHEN discover_time IS NULL
                     OR btrim(discover_time::text)::numeric = 0
                THEN NULL
                ELSE to_timestamp(
                         btrim(discover_time::text)::double precision
                     ) AT TIME ZONE 'Asia/Shanghai'
            END;
    ELSIF discover_time_type NOT IN (
        'timestamp without time zone',
        'timestamp with time zone'
    ) THEN
        RAISE EXCEPTION
            'unsupported sys_vulnerability.discover_time type: %',
            discover_time_type;
    END IF;
END $$;

DO $$
DECLARE
    task_sys_vul_view_definition TEXT;
    task_sys_vul_view_owner TEXT;
    task_sys_vul_view_comment TEXT;
    task_sys_vul_view_reloptions TEXT[];
    task_sys_vul_view_grants TEXT[];
    grant_statement TEXT;
BEGIN
    IF (
        SELECT character_maximum_length
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'sys_vulnerability'
          AND column_name = 'vul_info_id'
    ) IS DISTINCT FROM 255 THEN
        ALTER TABLE sys_vulnerability ALTER COLUMN vul_info_id TYPE VARCHAR(255);
    END IF;
    IF (
        SELECT character_maximum_length
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'sys_vulnerability'
          AND column_name = 'vul_id'
    ) IS DISTINCT FROM 255 THEN
        ALTER TABLE sys_vulnerability ALTER COLUMN vul_id TYPE VARCHAR(255);
    END IF;
    IF (
        SELECT data_type || ':' || COALESCE(character_maximum_length::text, '')
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'sys_vulnerability'
          AND column_name = 'vul_info_stat'
    ) IS DISTINCT FROM 'character varying:16' THEN
        IF to_regclass('public.v_task_sys_vul') IS NOT NULL THEN
            SELECT
                pg_get_viewdef(c.oid, TRUE),
                pg_get_userbyid(c.relowner),
                obj_description(c.oid, 'pg_class'),
                c.reloptions
            INTO
                task_sys_vul_view_definition,
                task_sys_vul_view_owner,
                task_sys_vul_view_comment,
                task_sys_vul_view_reloptions
            FROM pg_class c
            WHERE c.oid = 'public.v_task_sys_vul'::regclass;
            SELECT array_agg(
                format(
                    'GRANT %s ON TABLE public.v_task_sys_vul TO %s%s',
                    acl.privilege_type,
                    CASE
                        WHEN acl.grantee = 0 THEN 'PUBLIC'
                        ELSE quote_ident(pg_get_userbyid(acl.grantee))
                    END,
                    CASE WHEN acl.is_grantable THEN ' WITH GRANT OPTION' ELSE '' END
                )
            )
            INTO task_sys_vul_view_grants
            FROM pg_class c
            CROSS JOIN LATERAL aclexplode(c.relacl) AS acl
            WHERE c.oid = 'public.v_task_sys_vul'::regclass
              AND acl.grantee <> c.relowner;
            DROP VIEW public.v_task_sys_vul;
        END IF;
        ALTER TABLE sys_vulnerability
            ALTER COLUMN vul_info_stat TYPE VARCHAR(16) USING vul_info_stat::text;
        IF task_sys_vul_view_definition IS NOT NULL THEN
            EXECUTE format(
                'CREATE VIEW public.v_task_sys_vul AS %s',
                task_sys_vul_view_definition
            );
            EXECUTE format(
                'ALTER VIEW public.v_task_sys_vul OWNER TO %I',
                task_sys_vul_view_owner
            );
            IF task_sys_vul_view_reloptions IS NOT NULL THEN
                EXECUTE format(
                    'ALTER VIEW public.v_task_sys_vul SET (%s)',
                    array_to_string(task_sys_vul_view_reloptions, ',')
                );
            END IF;
            FOREACH grant_statement IN ARRAY COALESCE(task_sys_vul_view_grants, ARRAY[]::TEXT[])
            LOOP
                EXECUTE grant_statement;
            END LOOP;
            IF task_sys_vul_view_comment IS NOT NULL THEN
                EXECUTE format(
                    'COMMENT ON VIEW public.v_task_sys_vul IS %L',
                    task_sys_vul_view_comment
                );
            END IF;
        END IF;
    END IF;
    IF (
        SELECT character_maximum_length
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'sys_vulnerability'
          AND column_name = 'vul_trans_proto'
    ) IS DISTINCT FROM 32 THEN
        ALTER TABLE sys_vulnerability ALTER COLUMN vul_trans_proto TYPE VARCHAR(32);
    END IF;
    IF (
        SELECT character_maximum_length
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'sys_vulnerability'
          AND column_name = 'transfer_time'
    ) IS DISTINCT FROM 20 THEN
        ALTER TABLE sys_vulnerability
            ALTER COLUMN transfer_time TYPE VARCHAR(20) USING transfer_time::text;
    END IF;
END $$;

ALTER TABLE work_order
    ADD COLUMN IF NOT EXISTS src_tkt_procer VARCHAR(255),
    ADD COLUMN IF NOT EXISTS src_tkt_procer_dept VARCHAR(255),
    ADD COLUMN IF NOT EXISTS eng_lst JSONB,
    ADD COLUMN IF NOT EXISTS exploit_original_payload TEXT,
    ADD COLUMN IF NOT EXISTS exploit_response_payload TEXT,
    ADD COLUMN IF NOT EXISTS report_order_id VARCHAR(64),
    ADD COLUMN IF NOT EXISTS report_time TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS report_status VARCHAR(32) NOT NULL DEFAULT 'pending',
    ADD COLUMN IF NOT EXISTS report_attempt_count INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS report_request_digest VARCHAR(64),
    ADD COLUMN IF NOT EXISTS report_lease_token VARCHAR(36),
    ADD COLUMN IF NOT EXISTS report_lease_until TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS report_receipt JSONB;

-- 旧库可能仍使用 64 位协议字段；扩容时临时重建依赖 work_order 的详情视图。
DO $$
DECLARE
    work_order_view_definition TEXT;
    work_order_view_owner TEXT;
    work_order_view_comment TEXT;
    work_order_view_reloptions TEXT[];
    work_order_view_grants TEXT[];
    grant_statement TEXT;
BEGIN
    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'work_order'
          AND column_name IN ('trans_id', 'src_tkt_procer', 'src_tkt_procer_dept')
          AND character_maximum_length IS DISTINCT FROM 255
    ) THEN
        IF to_regclass('public.v_work_order_detail') IS NOT NULL THEN
            SELECT
                pg_get_viewdef(c.oid, TRUE),
                pg_get_userbyid(c.relowner),
                obj_description(c.oid, 'pg_class'),
                c.reloptions
            INTO
                work_order_view_definition,
                work_order_view_owner,
                work_order_view_comment,
                work_order_view_reloptions
            FROM pg_class c
            WHERE c.oid = 'public.v_work_order_detail'::regclass;
            SELECT array_agg(
                format(
                    'GRANT %s ON TABLE public.v_work_order_detail TO %s%s',
                    acl.privilege_type,
                    CASE
                        WHEN acl.grantee = 0 THEN 'PUBLIC'
                        ELSE quote_ident(pg_get_userbyid(acl.grantee))
                    END,
                    CASE WHEN acl.is_grantable THEN ' WITH GRANT OPTION' ELSE '' END
                )
            )
            INTO work_order_view_grants
            FROM pg_class c
            CROSS JOIN LATERAL aclexplode(c.relacl) AS acl
            WHERE c.oid = 'public.v_work_order_detail'::regclass
              AND acl.grantee <> c.relowner;
            DROP VIEW public.v_work_order_detail;
        END IF;

        ALTER TABLE work_order ALTER COLUMN trans_id TYPE VARCHAR(255);
        ALTER TABLE work_order ALTER COLUMN src_tkt_procer TYPE VARCHAR(255);
        ALTER TABLE work_order ALTER COLUMN src_tkt_procer_dept TYPE VARCHAR(255);

        IF work_order_view_definition IS NOT NULL THEN
            EXECUTE format(
                'CREATE VIEW public.v_work_order_detail AS %s',
                work_order_view_definition
            );
            EXECUTE format(
                'ALTER VIEW public.v_work_order_detail OWNER TO %I',
                work_order_view_owner
            );
            IF work_order_view_reloptions IS NOT NULL THEN
                EXECUTE format(
                    'ALTER VIEW public.v_work_order_detail SET (%s)',
                    array_to_string(work_order_view_reloptions, ',')
                );
            END IF;
            FOREACH grant_statement IN ARRAY COALESCE(work_order_view_grants, ARRAY[]::TEXT[])
            LOOP
                EXECUTE grant_statement;
            END LOOP;
            IF work_order_view_comment IS NOT NULL THEN
                EXECUTE format(
                    'COMMENT ON VIEW public.v_work_order_detail IS %L',
                    work_order_view_comment
                );
            END IF;
        END IF;
    END IF;
END $$;

ALTER TABLE sys_vulnerability
    ALTER COLUMN product_vul_id DROP NOT NULL,
    ADD COLUMN IF NOT EXISTS handler_id INTEGER,
    ADD COLUMN IF NOT EXISTS vul_name VARCHAR(64),
    ADD COLUMN IF NOT EXISTS fix_duration_unit VARCHAR(16),
    ADD COLUMN IF NOT EXISTS disposal_rating VARCHAR(8),
    ADD COLUMN IF NOT EXISTS disposal_rating_model VARCHAR(64),
    ADD COLUMN IF NOT EXISTS disposal_priority_score DOUBLE PRECISION,
    ADD COLUMN IF NOT EXISTS log_id_lst VARCHAR(512),
    ADD COLUMN IF NOT EXISTS asset_id VARCHAR(75),
    ADD COLUMN IF NOT EXISTS asset_lcl_id VARCHAR(75),
    ADD COLUMN IF NOT EXISTS asset_name VARCHAR(100),
    ADD COLUMN IF NOT EXISTS vul_addr_type SMALLINT,
    ADD COLUMN IF NOT EXISTS unit_type VARCHAR(6),
    ADD COLUMN IF NOT EXISTS is_access SMALLINT,
    ADD COLUMN IF NOT EXISTS vul_inst_os_type VARCHAR(32),
    ADD COLUMN IF NOT EXISTS vul_inst_os_name_ver VARCHAR(32),
    ADD COLUMN IF NOT EXISTS vul_inst_os_vendor VARCHAR(32),
    ADD COLUMN IF NOT EXISTS vul_inst_os_cpe VARCHAR(128),
    ADD COLUMN IF NOT EXISTS vul_inst_dev_name_ver VARCHAR(32),
    ADD COLUMN IF NOT EXISTS vul_inst_dev_vendor VARCHAR(32),
    ADD COLUMN IF NOT EXISTS asset_owner_info VARCHAR(255),
    ADD COLUMN IF NOT EXISTS vul_prior_val NUMERIC(5,2),
    ADD COLUMN IF NOT EXISTS vul_prior_lvl SMALLINT,
    ADD COLUMN IF NOT EXISTS vul_prior_mid VARCHAR(16);
-- INTERFACES_3_4_END

-- INTERFACE_32_BEGIN
ALTER TABLE report_file_record
    ADD COLUMN IF NOT EXISTS business_order_id VARCHAR(64),
    ADD COLUMN IF NOT EXISTS data_type VARCHAR(16) NOT NULL DEFAULT 'file',
    ADD COLUMN IF NOT EXISTS protocol_file_id VARCHAR(32),
    ADD COLUMN IF NOT EXISTS report_status VARCHAR(32) NOT NULL DEFAULT 'pending',
    ADD COLUMN IF NOT EXISTS report_attempt_count INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS report_request_digest VARCHAR(64),
    ADD COLUMN IF NOT EXISTS last_error TEXT,
    ADD COLUMN IF NOT EXISTS file_response_payload JSONB,
    ADD COLUMN IF NOT EXISTS metadata_response_payload JSONB,
    ADD COLUMN IF NOT EXISTS report_lease_token VARCHAR(36),
    ADD COLUMN IF NOT EXISTS report_lease_until TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS update_time TIMESTAMP WITHOUT TIME ZONE;

-- Constraint replacement is one DO statement inside the surrounding transaction.
-- If the new unique key cannot be built, PostgreSQL restores the previous key.
DO $$
DECLARE
    current_columns TEXT;
BEGIN
    SELECT string_agg(a.attname, ',' ORDER BY u.ordinality)
    INTO current_columns
    FROM pg_constraint c
    JOIN pg_class t ON t.oid = c.conrelid
    JOIN pg_namespace n ON n.oid = t.relnamespace
    JOIN unnest(c.conkey) WITH ORDINALITY AS u(attnum, ordinality) ON TRUE
    JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = u.attnum
    WHERE n.nspname = 'public'
      AND t.relname = 'file_transfer_record'
      AND c.conname = 'uk_file_chunk'
      AND c.contype = 'u';

    IF current_columns IS DISTINCT FROM 'order_id,file_id,file_chunk_id' THEN
        IF current_columns IS NOT NULL THEN
            ALTER TABLE file_transfer_record DROP CONSTRAINT uk_file_chunk;
        END IF;
        ALTER TABLE file_transfer_record
            ADD CONSTRAINT uk_file_chunk
            UNIQUE (order_id, file_id, file_chunk_id);
    END IF;
END $$;
-- INTERFACE_32_END

-- INTERFACES_11_12_BEGIN
ALTER TABLE task
    ADD COLUMN IF NOT EXISTS ministry_upload_status VARCHAR(32) NOT NULL DEFAULT 'pending',
    ADD COLUMN IF NOT EXISTS ministry_upload_lease_token VARCHAR(36),
    ADD COLUMN IF NOT EXISTS ministry_upload_lease_until TIMESTAMP WITHOUT TIME ZONE;

UPDATE task
SET ministry_upload_status = file_data -> 'ministry_upload' ->> 'status'
WHERE ministry_upload_status = 'pending'
  AND file_data -> 'ministry_upload' ->> 'status' IN (
      'prepared',
      'file_uploading',
      'file_uploaded',
      'file_failed',
      'file_uncertain',
      'business_uploading',
      'business_failed',
      'business_uncertain',
      'completed',
      'local_failed',
      'invalid_local_state'
  );
-- INTERFACES_11_12_END

-- INTERFACES_17_22_BEGIN
ALTER TABLE sys_vulnerability
    ADD COLUMN IF NOT EXISTS protocol_remed_time VARCHAR(8);

ALTER TABLE IF EXISTS log_content_file
    ADD COLUMN IF NOT EXISTS protocol_value TEXT;

ALTER TABLE file_transfer_record
    ADD COLUMN IF NOT EXISTS content_sha256 VARCHAR(64),
    ADD COLUMN IF NOT EXISTS revision INTEGER NOT NULL DEFAULT 1,
    ADD COLUMN IF NOT EXISTS revision_history JSONB;
UPDATE file_transfer_record SET revision = 1 WHERE revision IS NULL;
ALTER TABLE file_transfer_record ALTER COLUMN revision SET DEFAULT 1;
ALTER TABLE file_transfer_record ALTER COLUMN revision SET NOT NULL;

ALTER TABLE test_data_interaction
    ADD COLUMN IF NOT EXISTS sequence VARCHAR(19),
    ADD COLUMN IF NOT EXISTS attempt_count INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS lease_until TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS lease_owner VARCHAR(64),
    ADD COLUMN IF NOT EXISTS next_retry_time TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS file_wait_deadline TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS last_error TEXT,
    ADD COLUMN IF NOT EXISTS result_data JSONB,
    ADD COLUMN IF NOT EXISTS update_time TIMESTAMP WITHOUT TIME ZONE
        DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai');
UPDATE test_data_interaction SET status = 0 WHERE status IS NULL;
UPDATE test_data_interaction SET attempt_count = 0 WHERE attempt_count IS NULL;
ALTER TABLE test_data_interaction ALTER COLUMN status SET DEFAULT 0;
ALTER TABLE test_data_interaction ALTER COLUMN status SET NOT NULL;
ALTER TABLE test_data_interaction ALTER COLUMN attempt_count SET DEFAULT 0;
ALTER TABLE test_data_interaction ALTER COLUMN attempt_count SET NOT NULL;
ALTER TABLE test_data_interaction ALTER COLUMN create_time
    SET DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai');
ALTER TABLE test_data_interaction ALTER COLUMN update_time
    SET DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai');
CREATE INDEX IF NOT EXISTS idx_tdi_sequence ON test_data_interaction(sequence);
CREATE INDEX IF NOT EXISTS idx_tdi_worker_claim
    ON test_data_interaction(status, next_retry_time, lease_until);
CREATE INDEX IF NOT EXISTS idx_tdi_file_wait_deadline
    ON test_data_interaction(file_wait_deadline);
CREATE UNIQUE INDEX IF NOT EXISTS uk_tdi_order_type
    ON test_data_interaction(order_id, tst_type);
-- INTERFACES_17_22_END

-- OUTBOUND_STATISTICS_26_27_BEGIN
ALTER TABLE sys_vul_password_dict
    ADD COLUMN IF NOT EXISTS pwd_dict_id_row VARCHAR(64);
COMMENT ON COLUMN sys_vul_password_dict.pwd_dict_id_row IS '口令字典行号';

ALTER TABLE command_statistics
    ADD COLUMN IF NOT EXISTS sequence VARCHAR(19),
    ADD COLUMN IF NOT EXISTS ctx_code SMALLINT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS status VARCHAR(32) NOT NULL DEFAULT 'received',
    ADD COLUMN IF NOT EXISTS status_code INTEGER,
    ADD COLUMN IF NOT EXISTS status_text TEXT,
    ADD COLUMN IF NOT EXISTS request_payload JSONB,
    ADD COLUMN IF NOT EXISTS response_payload JSONB,
    ADD COLUMN IF NOT EXISTS snapshot_payload JSONB,
    ADD COLUMN IF NOT EXISTS stage_evidence JSONB,
    ADD COLUMN IF NOT EXISTS attempt_count INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS attempt_token VARCHAR(96),
    ADD COLUMN IF NOT EXISTS current_stage VARCHAR(64),
    ADD COLUMN IF NOT EXISTS stage_started_at TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS lease_until TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS report_time TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS update_time TIMESTAMP WITHOUT TIME ZONE;
ALTER TABLE command_statistics ALTER COLUMN update_time
    SET DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai');

ALTER TABLE tas_statistics
    ADD COLUMN IF NOT EXISTS sequence VARCHAR(19),
    ADD COLUMN IF NOT EXISTS ctx_code SMALLINT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS status VARCHAR(32) NOT NULL DEFAULT 'received',
    ADD COLUMN IF NOT EXISTS status_code INTEGER,
    ADD COLUMN IF NOT EXISTS status_text TEXT,
    ADD COLUMN IF NOT EXISTS request_payload JSONB,
    ADD COLUMN IF NOT EXISTS response_payload JSONB,
    ADD COLUMN IF NOT EXISTS snapshot_payload JSONB,
    ADD COLUMN IF NOT EXISTS stage_evidence JSONB,
    ADD COLUMN IF NOT EXISTS attempt_count INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS attempt_token VARCHAR(96),
    ADD COLUMN IF NOT EXISTS current_stage VARCHAR(64),
    ADD COLUMN IF NOT EXISTS stage_started_at TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS lease_until TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS report_time TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS update_time TIMESTAMP WITHOUT TIME ZONE
        DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai');

ALTER TABLE sys_vul_statistics
    ADD COLUMN IF NOT EXISTS sequence VARCHAR(19),
    ADD COLUMN IF NOT EXISTS file_id VARCHAR(64),
    ADD COLUMN IF NOT EXISTS file_hash VARCHAR(64),
    ADD COLUMN IF NOT EXISTS file_payload BYTEA,
    ADD COLUMN IF NOT EXISTS ctx_code SMALLINT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS status VARCHAR(32) NOT NULL DEFAULT 'received',
    ADD COLUMN IF NOT EXISTS status_code INTEGER,
    ADD COLUMN IF NOT EXISTS status_text TEXT,
    ADD COLUMN IF NOT EXISTS request_payload JSONB,
    ADD COLUMN IF NOT EXISTS response_payload JSONB,
    ADD COLUMN IF NOT EXISTS snapshot_payload JSONB,
    ADD COLUMN IF NOT EXISTS stage_evidence JSONB,
    ADD COLUMN IF NOT EXISTS attempt_count INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS attempt_token VARCHAR(96),
    ADD COLUMN IF NOT EXISTS current_stage VARCHAR(64),
    ADD COLUMN IF NOT EXISTS stage_started_at TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS lease_until TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS report_time TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS update_time TIMESTAMP WITHOUT TIME ZONE
        DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai');
-- OUTBOUND_STATISTICS_26_27_END

COMMIT;

-- ============================================================================
-- ministry_outbound_attempt_upgrade.sql
-- ============================================================================
BEGIN;

CREATE TABLE IF NOT EXISTS ministry_outbound_attempt (
    id BIGSERIAL PRIMARY KEY,
    interface_no INTEGER NOT NULL,
    idempotency_key VARCHAR(128) NOT NULL,
    business_key VARCHAR(256) NOT NULL,
    order_id VARCHAR(64) NOT NULL,
    payload_digest VARCHAR(64) NOT NULL,
    request_payload JSONB NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'draft',
    attempt_count INTEGER NOT NULL DEFAULT 0,
    attempt_token VARCHAR(96),
    lease_until TIMESTAMP WITHOUT TIME ZONE,
    sent BOOLEAN NOT NULL DEFAULT FALSE,
    retryable BOOLEAN NOT NULL DEFAULT FALSE,
    status_code INTEGER,
    status_text TEXT,
    last_error TEXT,
    response_payload JSONB,
    transport_evidence JSONB,
    reconciliation_evidence JSONB,
    next_retry_time TIMESTAMP WITHOUT TIME ZONE,
    report_time TIMESTAMP WITHOUT TIME ZONE,
    create_time TIMESTAMP WITHOUT TIME ZONE NOT NULL
        DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai'),
    update_time TIMESTAMP WITHOUT TIME ZONE NOT NULL
        DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai'),
    CONSTRAINT uk_ministry_outbound_attempt_interface_key
        UNIQUE (interface_no, idempotency_key)
);

CREATE INDEX IF NOT EXISTS ix_ministry_outbound_attempt_interface
    ON ministry_outbound_attempt(interface_no);
CREATE INDEX IF NOT EXISTS ix_ministry_outbound_attempt_status_retry
    ON ministry_outbound_attempt(status, next_retry_time);
CREATE INDEX IF NOT EXISTS ix_ministry_outbound_attempt_order_id
    ON ministry_outbound_attempt(order_id);
CREATE INDEX IF NOT EXISTS ix_ministry_outbound_attempt_scan_callback_retry
    ON ministry_outbound_attempt(status, next_retry_time, lease_until, id)
    WHERE interface_no = 14 AND status IN ('draft', 'failed', 'reporting');

CREATE TABLE IF NOT EXISTS ministry_outbound_attempt_item (
    id BIGSERIAL PRIMARY KEY,
    attempt_id BIGINT NOT NULL
        REFERENCES ministry_outbound_attempt(id) ON DELETE CASCADE,
    resource_type VARCHAR(64) NOT NULL,
    resource_id VARCHAR(128) NOT NULL,
    resource_digest VARCHAR(64),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    create_time TIMESTAMP WITHOUT TIME ZONE NOT NULL
        DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai'),
    CONSTRAINT uk_ministry_outbound_attempt_item
        UNIQUE (attempt_id, resource_type, resource_id)
);

CREATE INDEX IF NOT EXISTS ix_ministry_outbound_attempt_item_attempt
    ON ministry_outbound_attempt_item(attempt_id);
CREATE UNIQUE INDEX IF NOT EXISTS uk_ministry_outbound_active_resource
    ON ministry_outbound_attempt_item(resource_type, resource_id)
    WHERE active;

-- 接口23完成后设备可继续注销或重新注册，升级时释放旧版本遗留的终态锁。
UPDATE ministry_outbound_attempt_item AS item
SET active = FALSE
FROM ministry_outbound_attempt AS attempt
WHERE item.attempt_id = attempt.id
  AND item.resource_type = 'security_device'
  AND item.active
  AND attempt.interface_no = 23
  AND attempt.status = 'completed';

COMMENT ON TABLE ministry_outbound_attempt IS
    '接口14/16/23/28/29/30/31共用出站状态机';
COMMENT ON COLUMN ministry_outbound_attempt.lease_until IS
    '网络阶段租约截止时间（北京时间无时区）';
COMMENT ON COLUMN ministry_outbound_attempt.request_payload IS
    '网络发送前冻结的三级业务报文';
COMMENT ON COLUMN ministry_outbound_attempt.transport_evidence IS
    '外层报文、原始响应和网络判定证据';
COMMENT ON TABLE ministry_outbound_attempt_item IS
    '批量出站attempt关联的业务对象冻结清单';

COMMIT;

-- ============================================================================
-- vul_full_review_upgrade.sql
-- ============================================================================
-- VUL 全量审查增量升级脚本。
ALTER TABLE task
    ADD COLUMN IF NOT EXISTS executed_count INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS next_run_at TIMESTAMP,
    ADD COLUMN IF NOT EXISTS scheduler_claim_token VARCHAR(64),
    ADD COLUMN IF NOT EXISTS scheduler_claim_until TIMESTAMP,
    ADD COLUMN IF NOT EXISTS scheduler_claim_occurrence_at TIMESTAMP,
    ADD COLUMN IF NOT EXISTS vul_sync_status VARCHAR(16) NOT NULL DEFAULT 'pending',
    ADD COLUMN IF NOT EXISTS vul_sync_attempt_count INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS vul_sync_lease_token VARCHAR(64),
    ADD COLUMN IF NOT EXISTS vul_sync_lease_until TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS vul_sync_next_retry_time TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS vul_sync_last_error TEXT;

COMMENT ON COLUMN task.executed_count IS '周期任务已执行轮次';
COMMENT ON COLUMN task.next_run_at IS '周期任务下次计划执行时间';
COMMENT ON COLUMN task.scheduler_claim_token IS '当前调度轮次持久租约令牌';
COMMENT ON COLUMN task.scheduler_claim_until IS '当前调度轮次租约截止时间（北京时间无时区）';
COMMENT ON COLUMN task.scheduler_claim_occurrence_at IS '当前调度租约绑定的轮次时间（北京时间无时区）';
COMMENT ON COLUMN task.vul_sync_status IS '接口102同步状态：pending/running/completed/failed';
COMMENT ON COLUMN task.vul_sync_attempt_count IS '接口102同步尝试次数';
COMMENT ON COLUMN task.vul_sync_lease_token IS '接口102单飞租约令牌';
COMMENT ON COLUMN task.vul_sync_lease_until IS '接口102租约截止时间（北京时间无时区）';
COMMENT ON COLUMN task.vul_sync_next_retry_time IS '接口102下次重试时间（北京时间无时区）';
COMMENT ON COLUMN task.vul_sync_last_error IS '接口102最近失败原因';

CREATE INDEX IF NOT EXISTS idx_task_vul_sync_recovery
    ON task(vul_sync_status, vul_sync_next_retry_time, vul_sync_lease_until)
    WHERE order_sub_type = '102';

ALTER TABLE detection_task
    ADD COLUMN IF NOT EXISTS next_run_at TIMESTAMP,
    ADD COLUMN IF NOT EXISTS scheduler_claim_token VARCHAR(64),
    ADD COLUMN IF NOT EXISTS scheduler_claim_until TIMESTAMP,
    ADD COLUMN IF NOT EXISTS scheduler_claim_occurrence_at TIMESTAMP;

COMMENT ON COLUMN detection_task.next_run_at IS '周期任务下次计划执行时间';
COMMENT ON COLUMN detection_task.scheduler_claim_token IS '当前调度轮次持久租约令牌';
COMMENT ON COLUMN detection_task.scheduler_claim_until IS '当前调度轮次租约截止时间（北京时间无时区）';
COMMENT ON COLUMN detection_task.scheduler_claim_occurrence_at IS '当前调度租约绑定的轮次时间（北京时间无时区）';

-- 升级前的租约没有轮次身份，不能安全续租；应用启动恢复会重新认领当前轮次。
UPDATE task
SET scheduler_claim_token = NULL,
    scheduler_claim_until = NULL
WHERE scheduler_claim_token IS NOT NULL
  AND scheduler_claim_occurrence_at IS NULL;

UPDATE detection_task
SET scheduler_claim_token = NULL,
    scheduler_claim_until = NULL
WHERE scheduler_claim_token IS NOT NULL
  AND scheduler_claim_occurrence_at IS NULL;

ALTER TABLE ministry_outbound_attempt
    DROP CONSTRAINT IF EXISTS ministry_outbound_attempt_order_id_key;

CREATE INDEX IF NOT EXISTS ix_ministry_outbound_attempt_order_id
    ON ministry_outbound_attempt(order_id);

-- 保留每组最早 ID 的原序号；其余重复记录按原序号和 ID 排序，确定性追加到该任务最大序号之后。
WITH ranked AS (
    SELECT
        id,
        task_id,
        execution_no,
        ROW_NUMBER() OVER (
            PARTITION BY task_id, execution_no
            ORDER BY id
        ) AS duplicate_rank,
        MAX(execution_no) OVER (PARTITION BY task_id) AS max_execution_no
    FROM detection_task_execution
),
duplicates AS (
    SELECT
        id,
        max_execution_no + ROW_NUMBER() OVER (
            PARTITION BY task_id
            ORDER BY execution_no, id
        ) AS new_execution_no
    FROM ranked
    WHERE duplicate_rank > 1
)
UPDATE detection_task_execution AS execution
SET execution_no = duplicates.new_execution_no
FROM duplicates
WHERE execution.id = duplicates.id;

-- 同一检测任务的执行序号必须唯一；任务行锁负责正常并发串行化，唯一索引兜底拒绝旁路写入。
CREATE UNIQUE INDEX IF NOT EXISTS uk_detection_task_execution_task_no
    ON detection_task_execution(task_id, execution_no);

-- 同一部侧指令仅保留最早字典；关联迁移到保留记录后再删除重复字典。
CREATE TEMP TABLE IF NOT EXISTS deduplicated_password_dict_files (
    file_id BIGINT PRIMARY KEY
);
TRUNCATE deduplicated_password_dict_files;

INSERT INTO deduplicated_password_dict_files(file_id)
SELECT DISTINCT dictionary.file_id
FROM weak_password_dict AS dictionary
JOIN (
    SELECT id, MIN(id) OVER (PARTITION BY ministry_order_id) AS keep_id
    FROM weak_password_dict
    WHERE ministry_order_id IS NOT NULL
) AS duplicate ON duplicate.id = dictionary.id
WHERE duplicate.id <> duplicate.keep_id AND dictionary.file_id IS NOT NULL
ON CONFLICT (file_id) DO NOTHING;

WITH duplicate_ministry_password_dicts AS (
    SELECT id, MIN(id) OVER (PARTITION BY ministry_order_id) AS keep_id
    FROM weak_password_dict
    WHERE ministry_order_id IS NOT NULL
), duplicate_links AS (
    SELECT duplicate.id, duplicate.keep_id
    FROM duplicate_ministry_password_dicts AS duplicate
    WHERE duplicate.id <> duplicate.keep_id
)
DELETE FROM task_password_dict AS link
USING duplicate_links AS duplicate
WHERE link.pw_dict_id = duplicate.id
  AND EXISTS (
      SELECT 1 FROM task_password_dict AS kept
      WHERE kept.task_id = link.task_id AND kept.pw_dict_id = duplicate.keep_id
  );

WITH duplicate_ministry_password_dicts AS (
    SELECT id, MIN(id) OVER (PARTITION BY ministry_order_id) AS keep_id
    FROM weak_password_dict
    WHERE ministry_order_id IS NOT NULL
), duplicate_links AS (
    SELECT id, keep_id FROM duplicate_ministry_password_dicts WHERE id <> keep_id
)
UPDATE task_password_dict AS link
SET pw_dict_id = duplicate.keep_id
FROM duplicate_links AS duplicate
WHERE link.pw_dict_id = duplicate.id;

WITH duplicate_ministry_password_dicts AS (
    SELECT id, MIN(id) OVER (PARTITION BY ministry_order_id) AS keep_id
    FROM weak_password_dict
    WHERE ministry_order_id IS NOT NULL
), duplicate_links AS (
    SELECT id, keep_id FROM duplicate_ministry_password_dicts WHERE id <> keep_id
)
DELETE FROM detection_task_pwd_dict AS link
USING duplicate_links AS duplicate
WHERE link.pwd_dict_id = duplicate.id
  AND EXISTS (
      SELECT 1 FROM detection_task_pwd_dict AS kept
      WHERE kept.task_id = link.task_id AND kept.pwd_dict_id = duplicate.keep_id
  );

WITH duplicate_ministry_password_dicts AS (
    SELECT id, MIN(id) OVER (PARTITION BY ministry_order_id) AS keep_id
    FROM weak_password_dict
    WHERE ministry_order_id IS NOT NULL
), duplicate_links AS (
    SELECT id, keep_id FROM duplicate_ministry_password_dicts WHERE id <> keep_id
)
UPDATE detection_task_pwd_dict AS link
SET pwd_dict_id = duplicate.keep_id
FROM duplicate_links AS duplicate
WHERE link.pwd_dict_id = duplicate.id;

WITH duplicate_ministry_password_dicts AS (
    SELECT id, MIN(id) OVER (PARTITION BY ministry_order_id) AS keep_id
    FROM weak_password_dict
    WHERE ministry_order_id IS NOT NULL
)
DELETE FROM weak_password_dict AS dictionary
USING duplicate_ministry_password_dicts AS duplicate
WHERE dictionary.id = duplicate.id AND duplicate.id <> duplicate.keep_id;

DELETE FROM password_dict_file AS file
USING deduplicated_password_dict_files AS candidate
WHERE file.id = candidate.file_id
  AND NOT EXISTS (
      SELECT 1 FROM weak_password_dict AS dictionary
      WHERE dictionary.file_id = file.id
  );

DROP TABLE deduplicated_password_dict_files;

CREATE UNIQUE INDEX IF NOT EXISTS uk_weak_password_dict_ministry_order
    ON weak_password_dict(ministry_order_id)
    WHERE ministry_order_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS remote_scan_execution (
    id BIGSERIAL PRIMARY KEY,
    task_source VARCHAR(16) NOT NULL,
    task_id BIGINT NOT NULL,
    execution_no INTEGER NOT NULL,
    tool_id BIGINT NOT NULL,
    remote_task_id VARCHAR(255),
    phase VARCHAR(16) NOT NULL DEFAULT 'created',
    remote_status SMALLINT,
    report_data JSONB,
    last_error TEXT,
    create_time TIMESTAMP WITHOUT TIME ZONE NOT NULL
        DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai'),
    update_time TIMESTAMP WITHOUT TIME ZONE NOT NULL
        DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai'),
    CONSTRAINT uk_remote_scan_execution_identity
        UNIQUE (task_source, task_id, execution_no, tool_id)
);

CREATE INDEX IF NOT EXISTS idx_remote_scan_execution_task
    ON remote_scan_execution(task_source, task_id);

-- creating 意图必须先于远端调用落库，此时远端任务 ID 尚不可知。
ALTER TABLE IF EXISTS remote_scan_execution
    ALTER COLUMN remote_task_id DROP NOT NULL;

-- 普通资产与预警资产使用独立 ID 空间，同一数值可同时关联同一任务。
ALTER TABLE detection_task_asset
    DROP CONSTRAINT IF EXISTS uk_dta;
ALTER TABLE detection_task_asset
    ADD CONSTRAINT uk_dta UNIQUE (task_id, asset_type, asset_id);

-- ============================================================================
-- vpt_single_in_use_upgrade.sql
-- ============================================================================
BEGIN;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM vpt_model WHERE status = 1) > 1 THEN
        RAISE EXCEPTION 'vpt_model contains more than one in-use model; clean data before this upgrade';
    END IF;
END $$;

CREATE UNIQUE INDEX IF NOT EXISTS uq_vpt_model_single_in_use
    ON vpt_model (status)
    WHERE status = 1;

COMMIT;

-- ============================================================================
-- outbound_statistics_26_27_indexes.sql
-- ============================================================================
-- 接口 26/27 大表索引运维脚本。
-- 运行说明：必须使用自动提交会话逐条执行，不能在事务块中执行。
-- 执行前先检查 sequence 重复值和当前长事务，失败时保留现有索引并处理原因后重跑。
-- CREATE INDEX CONCURRENTLY 失败可能留下 invalid 索引，需先在 pg_index 检查并删除 invalid 索引。

SET lock_timeout = '5s';
SET statement_timeout = '30min';

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_tas_statistics_status
    ON tas_statistics(status);

CREATE UNIQUE INDEX CONCURRENTLY IF NOT EXISTS uq_tas_statistics_sequence
    ON tas_statistics(sequence) WHERE sequence IS NOT NULL;

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_sys_vul_statistics_status
    ON sys_vul_statistics(status);

CREATE UNIQUE INDEX CONCURRENTLY IF NOT EXISTS uq_sys_vul_statistics_sequence
    ON sys_vul_statistics(sequence) WHERE sequence IS NOT NULL;

-- transfer_time 是协议数字字符串；索引表达式必须与接口27的CASE过滤完全一致。
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_sys_vulnerability_statistics_epoch_period
    ON sys_vulnerability(
        (
            CASE
                WHEN transfer_time ~ '^[0-9]+$'
                THEN transfer_time::BIGINT
                ELSE NULL
            END
        ),
        id
    )
    WHERE (
        CASE
            WHEN transfer_time ~ '^[0-9]+$'
            THEN transfer_time::BIGINT
            ELSE NULL
        END
    ) IS NOT NULL;

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_ledger_log_statistics_period
    ON ledger_log(time_stamp, log_id) WHERE is_deleted = FALSE;

RESET statement_timeout;
RESET lock_timeout;

-- ============================================================================
-- priority_tabs_enum_options_upgrade.sql
-- ============================================================================
\set ON_ERROR_STOP on

-- 三个高优先级 Tab 的枚举数据升级：
-- 下级平台日志上报、测试数据交互、业务统计上报。
-- 本脚本只维护目标码值，不删除其他页面可能使用的历史扩展选项。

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

INSERT INTO priority_tabs_enum_expected (
    category_code,
    category_name,
    category_description,
    option_code,
    option_name,
    option_description,
    sort_order
)
VALUES
    ('platform_log_type', '平台日志类型', '工信部接口31 logType', '1000', '平台自定义系统日志', '', 1),
    ('platform_log_type', '平台日志类型', '工信部接口31 logType', '1010', '漏管平台维护日志', '', 2),
    ('platform_log_type', '平台日志类型', '工信部接口31 logType', '1020', '系统漏洞排查/弱口令扫描日志', '', 3),
    ('platform_log_type', '平台日志类型', '工信部接口31 logType', '1030', '系统漏洞利用日志', '', 4),
    ('platform_log_type', '平台日志类型', '工信部接口31 logType', '1040', '系统漏洞修复日志', '', 5),
    ('platform_log_type', '平台日志类型', '工信部接口31 logType', '1050', '漏洞安全验证日志', '', 6),
    ('platform_log_type', '平台日志类型', '工信部接口31 logType', '1060', '产品漏洞预警日志', '', 7),
    ('platform_log_type', '平台日志类型', '工信部接口31 logType', '1070', '产品漏洞验证日志', '', 8),
    ('platform_log_type', '平台日志类型', '工信部接口31 logType', '1080', '网络渗透测试日志', '', 9),
    ('platform_log_type', '平台日志类型', '工信部接口31 logType', '1090', '产品漏洞挖掘日志', '', 10),

    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '1', '下发排查任务（系统漏洞排查、弱口令扫描、产品漏洞预警）', '', 1),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '2', '获取任务进度', '', 2),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '3', '暂停/停止排查任务', '', 3),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '4', '恢复排查任务', '', 4),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '5', '获取任务结果（含人工排查）', '', 5),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '6', '利用取证成功（系统漏洞利用）', '', 6),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '7', '指派修复工单', '', 7),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '8', '修复完成上报（系统漏洞修复）', '', 8),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '9', '下发验证任务（漏洞安全验证）', '', 9),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '10', '获取验证任务结果', '', 10),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '11', '任务下发（产品漏洞挖掘/验证/分类）', '', 11),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '12', '验证处置完毕（产品漏洞验证、产品漏洞分类）', '', 12),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '13', '任务输入（网络渗透测试、产品漏洞挖掘、POC 开发验证）', '', 13),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '14', '状态上报', '', 14),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '15', '结果输出', '', 15),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '101', '登录（漏管平台维护）', '', 16),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '102', '登出', '', 17),
    ('audit_action', '日志执行动作', '协议附录A.25 opCode', '201', '时钟事件（漏管平台运行）', '', 18),

    ('platform_log_level', '平台日志等级', '工信部接口31 logLvl', '1', '监测告警', '', 1),
    ('platform_log_level', '平台日志等级', '工信部接口31 logLvl', '2', '运行事件', '', 2),
    ('platform_log_level', '平台日志等级', '工信部接口31 logLvl', '3', '漏洞管理', '', 3),
    ('platform_log_level', '平台日志等级', '工信部接口31 logLvl', '255', '其他/未知', '', 4),

    ('platform_log_result', '平台日志执行结果', '工信部接口31 opRslt', '0', '成功', '', 1),
    ('platform_log_result', '平台日志执行结果', '工信部接口31 opRslt', '1', '失败', '', 2),

    ('tst_type', '测试类型', '工信部接口17至22 tstType', '1', '预警资产数据下发', '', 1),
    ('tst_type', '测试类型', '工信部接口17至22 tstType', '2', 'VPT 系统漏洞定级数据下发', '', 2),
    ('tst_type', '测试类型', '工信部接口17至22 tstType', '3', '漏管台账日志查询请求', '', 3),
    ('tst_type', '测试类型', '工信部接口17至22 tstType', '4', 'VPT 文件下发', '', 4),
    ('tst_type', '测试类型', '工信部接口17至22 tstType', '5', '系统漏洞查询', '', 5),
    ('tst_type', '测试类型', '工信部接口17至22 tstType', '6', '系统漏洞组合查询', '', 6),

    ('test_data_status', '测试数据处理状态', '测试数据交互持久任务状态', '0', '待处理', '', 1),
    ('test_data_status', '测试数据处理状态', '测试数据交互持久任务状态', '1', '已完成', '', 2),
    ('test_data_status', '测试数据处理状态', '测试数据交互持久任务状态', '2', '失败', '', 3),
    ('test_data_status', '测试数据处理状态', '测试数据交互持久任务状态', '3', '处理中', '', 4),

    ('sys_vuln_status', '系统漏洞状态', '协议附录A.8 vulInfoStat', '0', '潜在预警', '', 1),
    ('sys_vuln_status', '系统漏洞状态', '协议附录A.8 vulInfoStat', '1', '初始发现', '', 2),
    ('sys_vuln_status', '系统漏洞状态', '协议附录A.8 vulInfoStat', '2', '已验证有效', '', 3),
    ('sys_vuln_status', '系统漏洞状态', '协议附录A.8 vulInfoStat', '3', '已验证误报', '', 4),
    ('sys_vuln_status', '系统漏洞状态', '协议附录A.8 vulInfoStat', '5', '已修复', '', 5),
    ('sys_vuln_status', '系统漏洞状态', '协议附录A.8 vulInfoStat', '6', '核验修复中', '', 6),
    ('sys_vuln_status', '系统漏洞状态', '协议附录A.8 vulInfoStat', '7', '核验未修复', '', 7),
    ('sys_vuln_status', '系统漏洞状态', '协议附录A.8 vulInfoStat', '8', '验证失败', '', 8),
    ('sys_vuln_status', '系统漏洞状态', '协议附录A.8 vulInfoStat', '9', '修复失败', '', 9),
    ('sys_vuln_status', '系统漏洞状态', '协议附录A.8 vulInfoStat', '10', '核验失败', '', 10),

    ('product_vuln_level', '产品漏洞脆弱性级别', '协议附录A.7 vulLevel', '5', '极高', '', 1),
    ('product_vuln_level', '产品漏洞脆弱性级别', '协议附录A.7 vulLevel', '4', '高', '', 2),
    ('product_vuln_level', '产品漏洞脆弱性级别', '协议附录A.7 vulLevel', '3', '中', '', 3),
    ('product_vuln_level', '产品漏洞脆弱性级别', '协议附录A.7 vulLevel', '2', '低', '', 4),
    ('product_vuln_level', '产品漏洞脆弱性级别', '协议附录A.7 vulLevel', '1', '提示', '', 5),
    ('product_vuln_level', '产品漏洞脆弱性级别', '协议附录A.7 vulLevel', '0', '无漏洞', '', 6),

    ('unscreened_reason', '未排查原因', '协议附录A.22 exRsn', '0', '业务连续性（升级中、保障中等）', '', 1),
    ('unscreened_reason', '未排查原因', '协议附录A.22 exRsn', '1', '资产白名单', '', 2),
    ('unscreened_reason', '未排查原因', '协议附录A.22 exRsn', '2', '未上线', '', 3),
    ('unscreened_reason', '未排查原因', '协议附录A.22 exRsn', '3', '网络波动', '', 4),
    ('unscreened_reason', '未排查原因', '协议附录A.22 exRsn', '4', '防护设备隔离', '', 5),
    ('unscreened_reason', '未排查原因', '协议附录A.22 exRsn', '5', '权限不足', '', 6),
    ('unscreened_reason', '未排查原因', '协议附录A.22 exRsn', '6', '扫描资源不足', '', 7),
    ('unscreened_reason', '未排查原因', '协议附录A.22 exRsn', '99', '其他', '', 8),

    ('business_statistics_interface', '业务统计上报类型', '业务统计上报页面接口编号', '25', '指令统计表上报', '', 1),
    ('business_statistics_interface', '业务统计上报类型', '业务统计上报页面接口编号', '26', '台账统计表上报', '', 2);

DO $$
DECLARE
    category_count INTEGER;
    option_count INTEGER;
BEGIN
    SELECT COUNT(DISTINCT category_code), COUNT(*)
    INTO category_count, option_count
    FROM priority_tabs_enum_expected;

    IF category_count <> 10 OR option_count <> 70 THEN
        RAISE EXCEPTION
            'invalid priority tab enum manifest: categories=%, options=%',
            category_count,
            option_count;
    END IF;
END $$;

LOCK TABLE public.enum_category, public.enum_option IN SHARE ROW EXCLUSIVE MODE;

-- 兼容历史初始化脚本显式写入 id、但没有同步序列的数据库。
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
            PERFORM setval(sequence_name::REGCLASS, maximum_id, TRUE);
        END IF;
    END LOOP;
END $$;

INSERT INTO public.enum_category (code, name, description)
SELECT DISTINCT category_code, category_name, category_description
FROM priority_tabs_enum_expected
ON CONFLICT (code) DO UPDATE
SET name = EXCLUDED.name,
    description = EXCLUDED.description;

INSERT INTO public.enum_option (category_id, code, name, description, sort_order)
SELECT
    category.id,
    expected.option_code,
    expected.option_name,
    expected.option_description,
    expected.sort_order
FROM priority_tabs_enum_expected AS expected
JOIN public.enum_category AS category
  ON category.code = expected.category_code
ON CONFLICT (category_id, code) DO UPDATE
SET name = EXCLUDED.name,
    description = EXCLUDED.description,
    sort_order = EXCLUDED.sort_order;

DO $$
DECLARE
    mismatch_count INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO mismatch_count
    FROM priority_tabs_enum_expected AS expected
    LEFT JOIN public.enum_category AS category
      ON category.code = expected.category_code
    LEFT JOIN public.enum_option AS option
      ON option.category_id = category.id
     AND option.code = expected.option_code
    WHERE category.id IS NULL
       OR option.id IS NULL
       OR category.name IS DISTINCT FROM expected.category_name
       OR category.description IS DISTINCT FROM expected.category_description
       OR option.name IS DISTINCT FROM expected.option_name
       OR option.description IS DISTINCT FROM expected.option_description
       OR option.sort_order IS DISTINCT FROM expected.sort_order;

    IF mismatch_count <> 0 THEN
        RAISE EXCEPTION
            'priority tab enum verification failed: % mismatched rows',
            mismatch_count;
    END IF;
END $$;

SELECT
    category_code,
    MIN(category_name) AS category_name,
    COUNT(*) AS target_option_count
FROM priority_tabs_enum_expected
GROUP BY category_code
ORDER BY category_code;

COMMIT;
```

## 3. 更新环境配置

修改服务器当前实际加载的环境配置文件，只更新或补充下面的键。不要用本地开发配置整体覆盖测试或生产配置，也不要把真实密钥保存到发布包。

```dotenv
# 当前环境
APP_ENV=<dev或production，保持目标环境原值>
TEST_MODE=false

# 数据库：使用目标环境现有值
DB_HOST=<数据库地址>
DB_PORT=5432
DB_USER=<数据库用户>
DB_PASSWORD=<通过密钥管理或部署平台注入>
DB_NAME=<数据库名>

# Redis：使用目标环境现有值
REDIS_URL=<目标环境Redis连接串>

# 登录认证：保持现有值；缺失时应用会拒绝启动
JWT_SECRET_KEY=<通过密钥管理或部署平台注入>
PORTAL_SECRET=<通过密钥管理或部署平台注入>

# 本平台协议密钥
SM2_PRIVATE_KEY=<本平台SM2私钥，通过密钥管理或部署平台注入>
MINISTRY_SM2_PUBLIC_KEY=<部侧接收公钥>
# 仅在本环境确实持有集团私钥时填写，否则留空
SM2_GROUP_PRIVATE_KEY=

# 部侧地址
UPSTREAM_BASE_URL=<部侧基础地址>
UPSTREAM_ORDER_URL=/provinceAPI/provisionOrderMiit
UPSTREAM_FILE_URL=/provinceAPI/fileMiit
UPSTREAM_DEVICE_URL=/provinceAPI/deviceManagementMiit
UPSTREAM_STAT_URL=/provinceAPI/businessStatistics

# 文件必须落在代码发布目录之外的持久化位置
UPLOAD_DIR=<持久化文件目录的绝对路径>
UPLOAD_MAX_FILES=100
UPLOAD_MAX_FILE_BYTES=104857600
UPLOAD_MAX_TOTAL_BYTES=1073741824
UPLOAD_MULTIPART_OVERHEAD_BYTES=1048576
UPLOAD_STREAM_CHUNK_BYTES=1048576
```

`MINISTRY_SM2_PUBLIC_KEY` 必须来自部侧密钥渠道，为 128 位十六进制公钥（如果带 `04` 前缀则为 130 位）。同时保留目标环境原有的 SSO、CORS、平台编码、数据库连接池、Redis 和扫描器配置，不要删除未列出的已有配置项。

## 4. 准备文件存储

在服务器上创建 `UPLOAD_DIR` 对应目录，并授予后端运行账号创建、读写、移动和删除权限。该目录不能在更新代码时被清空；多实例部署时必须使用共享存储。

代码包内的 `backend/app/integrations/ministry_conn/uploads` 目录也必须对后端运行账号可写，升级时保留其中已有文件。

## 5. 部署代码并启动

1. 使用目标环境现有发布流程替换后端 Python 代码和前端静态资源，不要求改用本地 `uv`。
2. 确认上一步配置文件和持久化目录没有被代码包覆盖。
3. 启动后端；确认常规服务和测试数据后台 worker 均启动成功。
4. 检查启动日志，不得出现字段缺失、配置缺失、密钥格式错误或目录权限错误。

## 6. 冒烟验证

将 `<服务地址>` 替换为目标环境地址；业务接口使用正常登录令牌访问。

```powershell
Invoke-RestMethod "<服务地址>/health"
Invoke-RestMethod "<服务地址>/api/enum-options" -Headers @{ Authorization = "Bearer <登录令牌>" }

# 在后端部署目录、目标环境 Python 中检查部侧地址、密钥和存储目录
python -c "from app.integrations.ministry_conn.client2 import preflight_strict_transport; preflight_strict_transport(); print('ministry outbound preflight passed')"
```

必须确认：

- `/health` 返回 `status=ok`。
- `/api/enum-options` 返回三个 Tab 使用的 10 类枚举及选项。
- “下级平台日志上报”“测试数据交互”“业务统计上报”均能查询列表。
- 日志详情及下载、测试数据详情操作、统计上报各验证一次。
- 应用日志无 5xx、后台任务持续失败或重复上报。

验证失败时停止继续操作，保留应用日志和数据库备份，先回滚应用版本。不要直接删除新增字段、表或枚举；需要恢复数据库时使用第 1 步生成的备份，在独立维护窗口执行。
