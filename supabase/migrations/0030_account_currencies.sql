-- Cash Flow: a currency for an account.
--
-- Run after 0029. Only creates things, so it is safe on the live project and
-- safe to run twice. Nothing that exists is changed.
--
--   * account_currencies holds one row per account that was given a currency
--     of its own: the three letters of its code and the symbol shown beside
--     its amounts. An account with no row, or with one marked deleted, shows
--     the currency of the device it is read on, as every account does today.
--   * No amount is stored here and none is converted: there is no exchange
--     rate anywhere.
--   * The currency belongs to the account like its name: members read it and
--     only the owner writes it.
--   * The id is made from the account's (account_currency_id), so two devices
--     setting it offline write the same row and no other account can take
--     that id first.
--   * An app older than this migration never asks for this table. A newer
--     app run against a project without it keeps its rows on the device and
--     uploads them once this has been run.

-- As the app makes it; grocery_uuid (0021) is a uuid v5 of a name.
create or replace function public.account_currency_id(p_account uuid)
returns uuid language sql immutable set search_path = '' as $$
  select public.grocery_uuid('cashflow:currency:' || p_account::text)
$$;

create table if not exists public.account_currencies (
  id         uuid primary key,
  account_id uuid not null unique references public.accounts (id) on delete cascade,
  code       text not null check (code ~ '^[A-Z]{3}$'),
  symbol     text not null check (char_length(symbol) between 1 and 16),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  check (id = public.account_currency_id(account_id))
);

create index if not exists account_currencies_sync on public.account_currencies (updated_at, id);

drop trigger if exists account_currencies_touch on public.account_currencies;
create trigger account_currencies_touch
  before insert or update on public.account_currencies
  for each row execute function public.touch_updated_at();

-- The row stays with its account; its code and symbol may change.
create or replace function public.keep_account_currency()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.account_id := old.account_id;
  new.created_at := old.created_at;
  return new;
end $$;

drop trigger if exists account_currencies_keep on public.account_currencies;
create trigger account_currencies_keep
  before update on public.account_currencies
  for each row execute function public.keep_account_currency();

alter table public.account_currencies enable row level security;

drop policy if exists "members read account currencies" on public.account_currencies;
create policy "members read account currencies" on public.account_currencies
  for select using (public.account_role(account_id) is not null);

drop policy if exists "owner sets the account currency" on public.account_currencies;
create policy "owner sets the account currency" on public.account_currencies
  for insert with check (public.account_role(account_id) = 'owner');

drop policy if exists "owner changes the account currency" on public.account_currencies;
create policy "owner changes the account currency" on public.account_currencies
  for update using (public.account_role(account_id) = 'owner');
-- No delete policy: rows are soft-deleted (deleted_at) so the change syncs.

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    begin
      alter publication supabase_realtime add table public.account_currencies;
    exception when duplicate_object then null;
    end;
  end if;
end $$;
