-- Cash Flow: categories and a monthly limit for a cash book.
--
-- Run after 0030. Only creates things, so it is safe on the live project and
-- safe to run twice. Nothing that exists is changed.
--
--   * cash_categories: a book's list: name, a word for its picture and its
--     place in the list. The starter list has ids made from the account and
--     the name, so two members who start at the same time write the same
--     rows. A category that was removed is marked deleted, and its entries
--     count as having none.
--   * cash_entry_categories: the category of an entry. Its id is made from
--     the entry (cash_entry_category_id), so an entry has one row on every
--     device, the later change wins, and no other account can take that id
--     first. The entry itself and its history are never written for it. When
--     an entry is deleted the row stays, so an entry that is brought back has
--     its category again.
--   * cash_limits: what a person means to spend in a month in that book; 0 is
--     no limit. Its id is made from the account (cash_limit_id), one row for
--     each.
--   * Members read; owners and editors write, as with entries, and an entry
--     and its category must be of the row's own account. Rows are only
--     soft-deleted (deleted_at), so deletions sync.
--   * An app older than this migration never asks for these tables. A newer
--     app run against a project without them keeps their rows on the device
--     and uploads them once this has been run.

-- As the app makes them; grocery_uuid (0021) is a uuid v5 of a name.
create or replace function public.cash_entry_category_id(p_entry uuid)
returns uuid language sql immutable set search_path = '' as $$
  select public.grocery_uuid('cashflow:cash:entry:' || p_entry::text || ':category')
$$;

create or replace function public.cash_limit_id(p_account uuid)
returns uuid language sql immutable set search_path = '' as $$
  select public.grocery_uuid('cashflow:cash:' || p_account::text || ':limit')
$$;

create table if not exists public.cash_categories (
  id          uuid primary key,
  account_id  uuid not null references public.accounts (id) on delete cascade,
  name        text not null,
  icon        text not null default '',
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  deleted_at  timestamptz
);

create table if not exists public.cash_entry_categories (
  id           uuid primary key,
  account_id   uuid not null references public.accounts (id) on delete cascade,
  entry_id     uuid not null,
  category_id  uuid not null,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  deleted_at   timestamptz,
  check (id = public.cash_entry_category_id(entry_id))
);

create table if not exists public.cash_limits (
  id          uuid primary key,
  account_id  uuid not null unique references public.accounts (id) on delete cascade,
  monthly     numeric(16, 2) not null default 0 check (monthly >= 0),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  deleted_at  timestamptz,
  check (id = public.cash_limit_id(account_id))
);

-- The same for every table: a sync index, the updated_at stamp, the
-- policies of entries (members read; owners and editors add and change)
-- and live updates.
do $$
declare
  t text;
begin
  foreach t in array array['cash_categories', 'cash_entry_categories', 'cash_limits'] loop
    execute format('create index if not exists %I on public.%I (updated_at, id)', t || '_sync', t);
    execute format('create index if not exists %I on public.%I (account_id)', t || '_account', t);

    execute format('drop trigger if exists %I on public.%I', t || '_touch', t);
    execute format(
      'create trigger %I before insert or update on public.%I for each row execute function public.touch_updated_at()',
      t || '_touch', t);

    execute format('alter table public.%I enable row level security', t);

    execute format('drop policy if exists "members read" on public.%I', t);
    execute format(
      'create policy "members read" on public.%I for select using (public.account_role(account_id) is not null)', t);

    execute format('drop policy if exists "editors add" on public.%I', t);
    execute format(
      'create policy "editors add" on public.%I for insert with check (public.account_role(account_id) in (''owner'', ''editor''))',
      t);

    execute format('drop policy if exists "editors change" on public.%I', t);
    execute format(
      'create policy "editors change" on public.%I for update using (public.account_role(account_id) in (''owner'', ''editor'')) '
      'with check (public.account_role(account_id) in (''owner'', ''editor''))', t);
    -- No delete policy: rows are soft-deleted so the change syncs.

    if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
      begin
        execute format('alter publication supabase_realtime add table public.%I', t);
      exception when duplicate_object then null;
      end;
    end if;
  end loop;
end $$;

-- A row names an entry and a category of its own account.
create or replace function public.cash_entry_in_account(p_entry uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.entries e where e.id = p_entry and e.account_id = p_account)
$$;

create or replace function public.cash_category_in_account(p_category uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.cash_categories c where c.id = p_category and c.account_id = p_account)
$$;

revoke execute on function public.cash_entry_in_account(uuid, uuid) from public, anon;
revoke execute on function public.cash_category_in_account(uuid, uuid) from public, anon;
grant execute on function public.cash_entry_in_account(uuid, uuid) to authenticated;
grant execute on function public.cash_category_in_account(uuid, uuid) to authenticated;

drop policy if exists "editors add" on public.cash_entry_categories;
create policy "editors add" on public.cash_entry_categories
  for insert with check (
    public.account_role(account_id) in ('owner', 'editor')
    and public.cash_entry_in_account(entry_id, account_id)
    and public.cash_category_in_account(category_id, account_id)
  );

drop policy if exists "editors change" on public.cash_entry_categories;
create policy "editors change" on public.cash_entry_categories
  for update using (public.account_role(account_id) in ('owner', 'editor'))
  with check (
    public.account_role(account_id) in ('owner', 'editor')
    and public.cash_entry_in_account(entry_id, account_id)
    and public.cash_category_in_account(category_id, account_id)
  );
