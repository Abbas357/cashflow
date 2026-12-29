-- Cash Flow: crash reports, and a few counts of how the app is used.
--
-- crash_reports: one row for an error that nothing in the app caught. The kind
-- of error and the places in the code, never its text, and no id of any kind.
-- At most 500 are taken a day, and none is kept longer than 90 days.
--
-- install_counts: one row for an installation, and it goes with the row in
-- installs (0007_installs.sql) when that is deleted. Each value is from a fixed
-- list: no amount, number of entries, name, date or typed text.
--
-- Nobody can read either table through the app's API: they have no policies.
-- Read them in the Supabase dashboard's SQL editor.
--
-- Crash reports, the newest first:
--
--   select version, platform, error,
--          array_to_string((string_to_array(stack, E'\n'))[1:3], E'\n') as top,
--          count(*) as times, max(created_at) as last, min(id) as first_id
--     from public.crash_reports
--    group by 1, 2, 3, 4
--    order by last desc;
--
-- Each count as a share of the installations that sent counts:
--
--   with c as (select * from public.install_counts),
--   told as (
--     select 'version' as count, version as value from c
--     union all select 'language', language from c
--     union all select 'signed in', signed_in::text from c
--     union all select 'first entry', first_entry::text from c
--     union all select 'type opened', unnest(string_to_array(types, ',')) from c
--     union all select 'walkthrough', unnest(string_to_array(guides, ',')) from c
--     union all select 'backup saved', backup::text from c
--   )
--   select count, value, count(*) as installs,
--          round(100.0 * count(*) / nullif((select count(*) from c), 0), 1) as percent
--     from told
--    where value is not null
--    group by 1, 2
--    order by 1, 3 desc;

create table if not exists public.crash_reports (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  error      text not null,
  stack      text not null,
  version    text not null,
  build      text not null,   -- empty but on the web
  platform   text not null,
  device     text not null,   -- empty but on Android, as is os
  os         text not null
);

create index if not exists crash_reports_created on public.crash_reports (created_at);

create table if not exists public.install_counts (
  id           uuid primary key references public.installs (id) on delete cascade,
  version      text,
  language     text,
  signed_in    boolean,
  first_entry  boolean,       -- null for an installation older than the counts
  types        text,          -- expense,debt
  guides       text,          -- expense:finished,debt:skipped
  backup       boolean,
  shortcut     boolean,       -- not sent yet, as app_language
  app_language text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

alter table public.crash_reports enable row level security;
alter table public.install_counts enable row level security;
revoke all on public.crash_reports from public, anon, authenticated;
revoke all on public.install_counts from public, anon, authenticated;

-- Anon may call it, as people who never signed in report too. It can only add
-- a row, and whatever is sent is cut to size. When many arrive in the same
-- moment a few more than 500 can get in.
create or replace function public.report_crash(
  p_error text,
  p_stack text,
  p_version text,
  p_build text,
  p_platform text,
  p_device text,
  p_os text
)
returns void language plpgsql security definer set search_path = '' as $$
begin
  delete from public.crash_reports where created_at < now() - interval '90 days';
  if (select count(*) from public.crash_reports where created_at > now() - interval '1 day') >= 500 then
    return;
  end if;
  insert into public.crash_reports (error, stack, version, build, platform, device, os)
  values (
    left(coalesce(p_error, ''), 100),
    left(coalesce(p_stack, ''), 8000),
    left(coalesce(p_version, ''), 20),
    left(coalesce(p_build, ''), 40),
    left(coalesce(p_platform, ''), 16),
    left(coalesce(p_device, ''), 60),
    left(coalesce(p_os, ''), 20)
  );
end
$$;

-- What is not sent is null. The lists are here and not in the table, so that a
-- later migration changes them by creating this function again: a new account
-- type needs its code in "known", or the counts of whoever opens it are refused.
create or replace function public.report_counts(
  p_id uuid,
  p_version text default null,
  p_language text default null,
  p_signed_in boolean default null,
  p_first_entry boolean default null,
  p_types text default null,
  p_guides text default null,
  p_backup boolean default null,
  p_shortcut boolean default null,
  p_app_language text default null
)
returns void language plpgsql security definer set search_path = '' as $$
declare
  known constant text := '(expense|debt|savings|committee|bills|group|shop|rent|fees|staff|invoices|grocery'
    '|bookings|clinic|bus|tailor|instalments)';
begin
  if p_version !~ '^[0-9]{1,3}(\.[0-9]{1,3}){2}$'
    or p_language !~ '^[a-z]{2,3}$'
    or p_app_language !~ '^[a-z]{2,3}$'
    or p_types !~ ('^' || known || '(,' || known || '){0,30}$')
    or p_guides !~ ('^' || known || ':(finished|skipped)(,' || known || ':(finished|skipped)){0,30}$')
  then
    raise exception 'Not a value of the list' using errcode = 'check_violation';
  end if;

  -- So a crash report is gone after 90 days also when no new one comes in.
  delete from public.crash_reports where created_at < now() - interval '90 days';

  insert into public.install_counts
    (id, version, language, signed_in, first_entry, types, guides, backup, shortcut, app_language)
  values
    (p_id, p_version, p_language, p_signed_in, p_first_entry, p_types, p_guides, p_backup, p_shortcut, p_app_language)
  on conflict (id) do update
    set version = excluded.version,
        language = excluded.language,
        signed_in = excluded.signed_in,
        first_entry = excluded.first_entry,
        types = excluded.types,
        guides = excluded.guides,
        backup = excluded.backup,
        shortcut = excluded.shortcut,
        app_language = excluded.app_language,
        updated_at = now();
end
$$;

revoke execute on function public.report_crash(text, text, text, text, text, text, text) from public;
grant execute on function public.report_crash(text, text, text, text, text, text, text) to anon, authenticated;
revoke execute on function
  public.report_counts(uuid, text, text, boolean, boolean, text, text, boolean, boolean, text) from public;
grant execute on function
  public.report_counts(uuid, text, text, boolean, boolean, text, text, boolean, boolean, text) to anon, authenticated;
