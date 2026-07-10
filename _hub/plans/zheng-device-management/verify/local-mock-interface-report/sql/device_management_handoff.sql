-- zheng-device-management production DDL handoff.
-- Apply this file only for the device-management feature. It is additive and
-- fails fast when existing data or constraints need manual operator handling.

BEGIN;

CREATE TABLE IF NOT EXISTS ministry_message_audit (
    id SERIAL PRIMARY KEY,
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
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS order_id VARCHAR(64);
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS endpoint VARCHAR(128);
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS request_id VARCHAR(128);
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS route_type INTEGER;
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS route_sub_type INTEGER;
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS outer_body JSONB;
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS headers JSONB;
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS inner_message JSONB;
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS response_body JSONB;
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS status VARCHAR(32);
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS error_code VARCHAR(64);
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS error_text TEXT;
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS replay_count INTEGER;
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS created_at TIMESTAMP;
ALTER TABLE ministry_message_audit ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP;

UPDATE ministry_message_audit SET endpoint = '/api/ministry/receive' WHERE endpoint IS NULL;
UPDATE ministry_message_audit SET status = 'received' WHERE status IS NULL;
UPDATE ministry_message_audit SET replay_count = 0 WHERE replay_count IS NULL;
UPDATE ministry_message_audit SET created_at = CURRENT_TIMESTAMP WHERE created_at IS NULL;
UPDATE ministry_message_audit SET updated_at = CURRENT_TIMESTAMP WHERE updated_at IS NULL;

ALTER TABLE ministry_message_audit ALTER COLUMN endpoint SET DEFAULT '/api/ministry/receive';
ALTER TABLE ministry_message_audit ALTER COLUMN endpoint SET NOT NULL;
ALTER TABLE ministry_message_audit ALTER COLUMN status SET DEFAULT 'received';
ALTER TABLE ministry_message_audit ALTER COLUMN status SET NOT NULL;
ALTER TABLE ministry_message_audit ALTER COLUMN replay_count SET DEFAULT 0;
ALTER TABLE ministry_message_audit ALTER COLUMN replay_count SET NOT NULL;
ALTER TABLE ministry_message_audit ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE ministry_message_audit ALTER COLUMN updated_at SET DEFAULT CURRENT_TIMESTAMP;

CREATE INDEX IF NOT EXISTS idx_mma_order_id ON ministry_message_audit(order_id);
CREATE INDEX IF NOT EXISTS idx_mma_route ON ministry_message_audit(route_type, route_sub_type);
CREATE INDEX IF NOT EXISTS idx_mma_status ON ministry_message_audit(status);

DO $$
DECLARE
    current_columns TEXT;
    duplicate_count INTEGER;
BEGIN
    SELECT string_agg(a.attname, ',' ORDER BY u.ordinality)
    INTO current_columns
    FROM pg_constraint c
    JOIN pg_class t ON t.oid = c.conrelid
    JOIN pg_namespace n ON n.oid = t.relnamespace
    JOIN unnest(c.conkey) WITH ORDINALITY AS u(attnum, ordinality) ON TRUE
    JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = u.attnum
    WHERE n.nspname = 'public'
      AND t.relname = 'ministry_message_audit'
      AND c.conname = 'uk_mma_order'
      AND c.contype = 'u';

    IF current_columns IS NULL THEN
        SELECT count(*)
        INTO duplicate_count
        FROM (
            SELECT order_id
            FROM ministry_message_audit
            WHERE order_id IS NOT NULL
            GROUP BY order_id
            HAVING count(*) > 1
        ) duplicated;

        IF duplicate_count > 0 THEN
            RAISE EXCEPTION 'ministry_message_audit.uk_mma_order cannot be added because duplicate order_id rows exist: %', duplicate_count;
        END IF;

        ALTER TABLE ministry_message_audit ADD CONSTRAINT uk_mma_order UNIQUE (order_id);
    ELSIF current_columns IS DISTINCT FROM 'order_id' THEN
        RAISE EXCEPTION 'ministry_message_audit.uk_mma_order uses columns %, expected order_id; manual operator handling required', current_columns;
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS file_transfer_record (
    id SERIAL PRIMARY KEY,
    file_id VARCHAR(64) NOT NULL,
    order_id VARCHAR(64) NOT NULL,
    file_name VARCHAR(512) NOT NULL,
    svc_type INTEGER,
    data_type VARCHAR(16),
    object_id VARCHAR(1024),
    reserved VARCHAR(256),
    file_total_chunk INTEGER,
    file_chunk_id INTEGER,
    file_size BIGINT,
    file_path VARCHAR(512),
    encrypt_key TEXT,
    encrypt_nonce VARCHAR(256),
    encrypt_auth_tag VARCHAR(256),
    transfer_status SMALLINT DEFAULT 0,
    unpack_status VARCHAR(32),
    unpack_message TEXT,
    received_chunks JSONB,
    direction SMALLINT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS file_id VARCHAR(64);
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS order_id VARCHAR(64);
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS file_name VARCHAR(512);
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS svc_type INTEGER;
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS data_type VARCHAR(16);
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS object_id VARCHAR(1024);
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS reserved VARCHAR(256);
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS file_total_chunk INTEGER;
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS file_chunk_id INTEGER;
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS file_size BIGINT;
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS file_path VARCHAR(512);
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS encrypt_key TEXT;
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS encrypt_nonce VARCHAR(256);
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS encrypt_auth_tag VARCHAR(256);
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS transfer_status SMALLINT DEFAULT 0;
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS unpack_status VARCHAR(32);
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS unpack_message TEXT;
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS received_chunks JSONB;
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS direction SMALLINT DEFAULT 0;
ALTER TABLE file_transfer_record ADD COLUMN IF NOT EXISTS create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

DO $$
DECLARE
    received_chunks_type TEXT;
BEGIN
    SELECT udt_name
    INTO received_chunks_type
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'file_transfer_record'
      AND column_name = 'received_chunks';

    IF received_chunks_type IS DISTINCT FROM 'jsonb' THEN
        ALTER TABLE file_transfer_record
        ALTER COLUMN received_chunks TYPE JSONB
        USING received_chunks::JSONB;
    END IF;
END $$;

ALTER TABLE file_transfer_record ALTER COLUMN object_id TYPE VARCHAR(1024);

DO $$
DECLARE
    null_identity_count INTEGER;
BEGIN
    SELECT count(*)
    INTO null_identity_count
    FROM file_transfer_record
    WHERE file_id IS NULL OR order_id IS NULL OR file_name IS NULL;

    IF null_identity_count > 0 THEN
        RAISE EXCEPTION 'file_transfer_record identity columns cannot be made not null because invalid rows exist: %', null_identity_count;
    END IF;

    ALTER TABLE file_transfer_record ALTER COLUMN file_id SET NOT NULL;
    ALTER TABLE file_transfer_record ALTER COLUMN order_id SET NOT NULL;
    ALTER TABLE file_transfer_record ALTER COLUMN file_name SET NOT NULL;
END $$;

CREATE INDEX IF NOT EXISTS idx_ftr_order_id ON file_transfer_record(order_id);
CREATE INDEX IF NOT EXISTS idx_ftr_file_id ON file_transfer_record(file_id);
CREATE INDEX IF NOT EXISTS idx_ftr_status ON file_transfer_record(transfer_status);

DO $$
DECLARE
    current_columns TEXT;
    duplicate_count INTEGER;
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

    IF current_columns IS NULL THEN
        SELECT count(*)
        INTO duplicate_count
        FROM (
            SELECT order_id, file_id, file_chunk_id
            FROM file_transfer_record
            WHERE order_id IS NOT NULL
              AND file_id IS NOT NULL
              AND file_chunk_id IS NOT NULL
            GROUP BY order_id, file_id, file_chunk_id
            HAVING count(*) > 1
        ) duplicated;

        IF duplicate_count > 0 THEN
            RAISE EXCEPTION 'file_transfer_record.uk_file_chunk cannot be added because duplicate chunk rows exist: %', duplicate_count;
        END IF;

        ALTER TABLE file_transfer_record ADD CONSTRAINT uk_file_chunk UNIQUE (order_id, file_id, file_chunk_id);
    ELSIF current_columns IS DISTINCT FROM 'order_id,file_id,file_chunk_id' THEN
        RAISE EXCEPTION 'file_transfer_record.uk_file_chunk uses columns %, expected order_id,file_id,file_chunk_id; manual operator handling required', current_columns;
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS public.key_value_store (
    id SERIAL PRIMARY KEY,
    key VARCHAR(255) NOT NULL,
    value VARCHAR NOT NULL,
    category VARCHAR(64),
    create_time TIMESTAMP,
    update_time TIMESTAMP
);

ALTER TABLE public.key_value_store ADD COLUMN IF NOT EXISTS key VARCHAR(255);
ALTER TABLE public.key_value_store ADD COLUMN IF NOT EXISTS value VARCHAR;
ALTER TABLE public.key_value_store ADD COLUMN IF NOT EXISTS category VARCHAR(64);
ALTER TABLE public.key_value_store ADD COLUMN IF NOT EXISTS create_time TIMESTAMP;
ALTER TABLE public.key_value_store ADD COLUMN IF NOT EXISTS update_time TIMESTAMP;

DO $$
DECLARE
    current_columns TEXT;
    duplicate_count INTEGER;
    null_key_count INTEGER;
    null_value_count INTEGER;
BEGIN
    SELECT count(*) INTO null_key_count FROM public.key_value_store WHERE key IS NULL;
    SELECT count(*) INTO null_value_count FROM public.key_value_store WHERE value IS NULL;

    IF null_key_count > 0 THEN
        RAISE EXCEPTION 'key_value_store.key cannot be made not null because null key rows exist: %', null_key_count;
    END IF;
    IF null_value_count > 0 THEN
        RAISE EXCEPTION 'key_value_store.value cannot be made not null because null value rows exist: %', null_value_count;
    END IF;

    ALTER TABLE public.key_value_store ALTER COLUMN key SET NOT NULL;
    ALTER TABLE public.key_value_store ALTER COLUMN value SET NOT NULL;

    SELECT string_agg(a.attname, ',' ORDER BY u.ordinality)
    INTO current_columns
    FROM pg_constraint c
    JOIN pg_class t ON t.oid = c.conrelid
    JOIN pg_namespace n ON n.oid = t.relnamespace
    JOIN unnest(c.conkey) WITH ORDINALITY AS u(attnum, ordinality) ON TRUE
    JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = u.attnum
    WHERE n.nspname = 'public'
      AND t.relname = 'key_value_store'
      AND c.conname = 'uk_key_value_store_key'
      AND c.contype = 'u';

    IF current_columns IS NULL THEN
        SELECT count(*)
        INTO duplicate_count
        FROM (
            SELECT key
            FROM public.key_value_store
            GROUP BY key
            HAVING count(*) > 1
        ) duplicated;

        IF duplicate_count > 0 THEN
            RAISE EXCEPTION 'key_value_store.uk_key_value_store_key cannot be added because duplicate key rows exist: %', duplicate_count;
        END IF;

        ALTER TABLE public.key_value_store ADD CONSTRAINT uk_key_value_store_key UNIQUE (key);
    ELSIF current_columns IS DISTINCT FROM 'key' THEN
        RAISE EXCEPTION 'key_value_store.uk_key_value_store_key uses columns %, expected key; manual operator handling required', current_columns;
    END IF;
END $$;

COMMIT;
