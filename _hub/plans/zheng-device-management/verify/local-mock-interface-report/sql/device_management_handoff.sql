-- zheng-device-management 当前 feature 的 PostgreSQL 增量变更。

BEGIN;

ALTER TABLE public.file_transfer_record
    ALTER COLUMN object_id TYPE VARCHAR(1024);

ALTER TABLE public.key_value_store
    ADD CONSTRAINT uk_key_value_store_key UNIQUE (key);

COMMIT;
