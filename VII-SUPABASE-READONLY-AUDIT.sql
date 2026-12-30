-- VII READ-ONLY SUPABASE AUDIT
-- Run in Supabase SQL Editor using the project owner role.
-- This script only reads metadata. It does not alter tables, data, policies, functions or storage.

-- 1) Which VII schema families exist?
select n.nspname as schema_name, c.relname as object_name,
       case c.relkind when 'r' then 'table' when 'v' then 'view'
         when 'm' then 'materialized view' when 'p' then 'partitioned table'
         else c.relkind::text end as object_type
from pg_class c join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public'
  and (c.relname like 'vii_next_%' or c.relname like 'vii3_%'
       or c.relname in ('users','trainer_profiles','trainer_applications'))
order by c.relname;

-- 2) Required table columns and types (use this to catch frontend/schema mismatches).
select table_name, ordinal_position, column_name, data_type, is_nullable, column_default
from information_schema.columns
where table_schema='public'
  and (table_name like 'vii_next_%' or table_name like 'vii3_%'
       or table_name in ('users','trainer_profiles','trainer_applications'))
order by table_name, ordinal_position;

-- 3) RLS enabled/forced state for VII tables.
select n.nspname as schema_name, c.relname as table_name,
       c.relrowsecurity as rls_enabled, c.relforcerowsecurity as rls_forced
from pg_class c join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relkind in ('r','p')
  and (c.relname like 'vii_next_%' or c.relname like 'vii3_%'
       or c.relname in ('users','trainer_profiles','trainer_applications'))
order by c.relname;

-- 4) Existing RLS policies (include commands and expressions).
select schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
from pg_policies
where schemaname in ('public','storage')
  and (tablename like 'vii_next_%' or tablename like 'vii3_%'
       or tablename in ('users','trainer_profiles','trainer_applications','objects'))
order by schemaname, tablename, policyname;

-- 5) Relevant VII functions and signatures.
select n.nspname as schema_name, p.proname as function_name,
       pg_get_function_identity_arguments(p.oid) as arguments,
       pg_get_function_result(p.oid) as return_type,
       p.prosecdef as security_definer,
       p.proconfig as function_settings
from pg_proc p join pg_namespace n on n.oid=p.pronamespace
where n.nspname='public'
  and (p.proname like 'vii_next_%' or p.proname like 'vii3_%'
       or p.proname in ('vii_current_legacy_user_id'))
order by p.proname, arguments;

-- 6) Triggers attached to VII/identity tables.
select event_object_table as table_name, trigger_name, event_manipulation,
       action_timing, action_orientation, action_statement
from information_schema.triggers
where trigger_schema='public'
  and (event_object_table like 'vii_next_%' or event_object_table like 'vii3_%'
       or event_object_table in ('users','trainer_profiles','trainer_applications'))
order by event_object_table, trigger_name;

-- 7) Storage buckets and relevant storage policies.
select id, name, public, file_size_limit, allowed_mime_types
from storage.buckets
order by name;

select policyname, roles, cmd, qual, with_check
from pg_policies
where schemaname='storage' and tablename='objects'
order by policyname;

-- 8) Sequences used for permanent VII identities.
select sequence_schema, sequence_name, data_type, start_value, minimum_value,
       maximum_value, increment, cycle_option
from information_schema.sequences
where sequence_schema='public'
  and (sequence_name like 'vii_next_%' or sequence_name like 'vii3_%')
order by sequence_name;
