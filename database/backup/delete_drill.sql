\set ON_ERROR_STOP on
BEGIN;
DO $$
BEGIN
    IF current_database()<>'multi_branch_retail_restore_drill'
       OR inet_server_addr() IS DISTINCT FROM '127.0.0.1'::inet
       OR inet_server_port() IS DISTINCT FROM 55441
       OR (SELECT system_identifier::text FROM pg_control_system()) <>
          (SELECT description FROM pg_shdescription
           WHERE objoid=(SELECT oid FROM pg_database WHERE datname=current_database())
             AND classoid='pg_database'::regclass)
       OR NOT EXISTS (
           SELECT FROM pg_shdescription
           WHERE objoid=(SELECT oid FROM pg_database WHERE datname=current_database())
             AND classoid='pg_database'::regclass AND description IS NOT NULL
       )
    THEN RAISE EXCEPTION 'Deletion drill database was not explicitly marked for this cluster'; END IF;
END $$;
SELECT count(*) AS audit_rows_before FROM public."NHAT_KY_HE_THONG";
DELETE FROM public."NHAT_KY_HE_THONG"
WHERE "MaNhatKy"=(SELECT min("MaNhatKy") FROM public."NHAT_KY_HE_THONG")
RETURNING "MaNhatKy" AS deleted_audit_id \gset
\echo deleted_audit_id :deleted_audit_id
SELECT count(*) AS audit_rows_after FROM public."NHAT_KY_HE_THONG";
COMMIT;
