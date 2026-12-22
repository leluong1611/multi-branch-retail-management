\set ON_ERROR_STOP on
BEGIN READ ONLY;
SET LOCAL TIME ZONE 'UTC';
SET LOCAL datestyle = 'ISO, YMD';
SELECT format(
    'SELECT %L,count(*),md5(coalesce(string_agg(to_jsonb(t)::text,E''\n'' ORDER BY to_jsonb(t)::text COLLATE "C"),'''')) FROM %I.%I t',
    n.nspname || '.' || c.relname,n.nspname,c.relname)
FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname IN ('public','retail_security','retail_migration') AND c.relkind='r'
ORDER BY n.nspname,c.relname \gexec
SELECT n.nspname,c.relname,c.relkind::text,pg_get_userbyid(c.relowner),coalesce(c.relacl::text,''),
       CASE WHEN c.relkind='v' THEN pg_get_viewdef(c.oid) WHEN c.relkind='i' THEN pg_get_indexdef(c.oid) END
FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname IN ('public','retail_security','retail_migration','retail_api')
ORDER BY 1,2;
SELECT n.nspname,c.relname,k.conname,k.convalidated,pg_get_constraintdef(k.oid)
FROM pg_constraint k JOIN pg_class c ON c.oid=k.conrelid JOIN pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname IN ('public','retail_security','retail_migration') ORDER BY 1,2,3;
SELECT n.nspname,c.relname,t.tgname,t.tgenabled,pg_get_triggerdef(t.oid)
FROM pg_trigger t JOIN pg_class c ON c.oid=t.tgrelid JOIN pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname='public' AND NOT t.tgisinternal ORDER BY 1,2,3;
SELECT n.nspname,p.proname,pg_get_function_identity_arguments(p.oid),p.prokind,p.prosecdef,
       pg_get_userbyid(p.proowner),coalesce(p.proacl::text,''),md5(pg_get_functiondef(p.oid))
FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
WHERE n.nspname IN ('public','retail_api','retail_security') ORDER BY 1,2,3;
SELECT format('SELECT %L,last_value,is_called FROM %I.%I',n.nspname||'.'||c.relname,n.nspname,c.relname)
FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname='public' AND c.relkind='S' ORDER BY c.relname \gexec
ROLLBACK;
