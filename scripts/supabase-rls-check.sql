-- Supabase / Postgres Row Level Security check. Read-only. Paste into the Supabase SQL editor.
-- Anything returned here is worth a look before real users arrive.

-- 1. Public tables with RLS turned OFF: readable and writable with the anon key.
select c.relname as table_without_rls
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where c.relkind = 'r' and n.nspname = 'public' and not c.relrowsecurity
order by 1;

-- 2. Tables with RLS ON but no policies: nobody can read them (often a sign of a half-finished setup).
select c.relname as rls_on_but_no_policies
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where c.relkind = 'r' and n.nspname = 'public' and c.relrowsecurity
  and not exists (select 1 from pg_policies p where p.schemaname = 'public' and p.tablename = c.relname)
order by 1;

-- 3. Policies that let everyone through (using true / with check true).
--    Fine for genuinely public data, dangerous for anything per-user.
select tablename, policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname = 'public' and (qual = 'true' or with_check = 'true')
order by tablename, policyname;
