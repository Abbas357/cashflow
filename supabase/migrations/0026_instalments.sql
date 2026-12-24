-- Cash Flow: Instalment Plans (goods or money on instalments).
--
-- Run after 0025. Only creates things, so it is safe on the live project and
-- safe to run twice. Nothing that exists is changed.
--
--   * instalment_settings: one per account. Its id must be the account's id,
--     so two devices setting it up write the same row. Who gives the papers:
--     name, address, phone, footer, and an identity card number that only the
--     agreement prints.
--   * instalment_plans: the other person (a row of people, migration 0010),
--     what I do (collect or pay), the thing and its serial number, a cash
--     price if known, the instalment price, the advance, how often, how many
--     days before I am reminded of one I pay, and the day it was stopped.
--     Whether it is finished is worked out from its payments, not stored.
--   * instalment_people: the other person of a plan and up to two guarantors,
--     with the identity card number and address asked for this plan. Its id is
--     made from the plan and the place, so two devices write the same rows.
--   * instalment_changes: what was changed on a plan and when: its days moved,
--     its terms edited, stopped, started again.
--   * instalment_dues: the days and amounts. Each change that touches them
--     writes a whole new list with its change_id, and the list of the latest
--     change counts, so two devices that both move the days never leave two
--     lists added together. The lists before it stay to be read.
--   * instalment_payments: money received or paid, the advance, a discount, a
--     late charge typed by hand, or money given back. A payment names no
--     instalment: which ones it paid is worked out, oldest first, so payments
--     from two devices both count. Rows of one act share a receipt_id.
--     entry_id is the line it also wrote in a cash book, when asked for.
--   * Members read; owners and editors write, as with entries, and every row
--     must name a person, plan or change of its own account. Rows are only
--     soft-deleted (deleted_at), so deletions sync.
--   * An app older than this migration never asks for these tables. A newer
--     app run against a project without them keeps their rows on the device
--     and uploads them once this has been run.

create table if not exists public.instalment_settings (
  id              uuid primary key check (id = account_id),
  account_id      uuid not null references public.accounts (id) on delete cascade,
  name            text not null default '',
  address         text not null default '',
  phone           text not null default '',
  footer          text not null default '',
  card            text not null default '',
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.instalment_plans (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  person_id       uuid not null,
  side            text not null default 'collect' check (side in ('collect', 'pay')),
  item            text not null default '',
  serial          text not null default '',
  cash_price      numeric(16, 2) check (cash_price > 0),
  price           numeric(16, 2) not null check (price > 0),
  advance         numeric(16, 2) not null default 0 check (advance >= 0),
  start_on        date not null,
  every           text not null default 'month' check (every in ('month', 'week', 'fortnight')),
  remind_days     integer not null default 1 check (remind_days >= 0),
  note            text not null default '',
  stopped_on      date,
  created_by      text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.instalment_people (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  plan_id         uuid not null,
  person_id       uuid not null,
  role            text not null default 'other' check (role in ('other', 'guarantor')),
  card            text not null default '',
  address         text not null default '',
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.instalment_changes (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  plan_id         uuid not null,
  day             date not null,
  kind            text not null default 'edited' check (kind in ('moved', 'edited', 'stopped', 'resumed')),
  what            text not null default '',
  note            text not null default '',
  created_by      text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.instalment_dues (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  plan_id         uuid not null,
  change_id       uuid,
  day             date not null,
  amount          numeric(16, 2) not null check (amount > 0),
  sort_order      integer not null default 0,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.instalment_payments (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  plan_id         uuid not null,
  receipt_id      uuid not null,
  kind            text not null default 'payment' check (kind in ('payment', 'advance', 'discount', 'charge', 'back')),
  amount          numeric(16, 2) not null check (amount > 0),
  occurred_at     timestamptz not null,
  method          text not null default 'cash',
  note            text not null default '',
  entry_id        uuid,
  created_by      text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create index if not exists instalment_plans_person on public.instalment_plans (person_id);
create index if not exists instalment_people_plan on public.instalment_people (plan_id);
create index if not exists instalment_changes_plan on public.instalment_changes (plan_id);
create index if not exists instalment_dues_plan on public.instalment_dues (plan_id);
create index if not exists instalment_payments_plan on public.instalment_payments (plan_id);

-- A row names a plan or a change of its own account.
create or replace function public.instalment_plan_in_account(p_plan uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.instalment_plans x where x.id = p_plan and x.account_id = p_account)
$$;

revoke execute on function public.instalment_plan_in_account(uuid, uuid) from public, anon;
grant execute on function public.instalment_plan_in_account(uuid, uuid) to authenticated;

create or replace function public.instalment_change_in_account(p_change uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.instalment_changes x where x.id = p_change and x.account_id = p_account)
$$;

revoke execute on function public.instalment_change_in_account(uuid, uuid) from public, anon;
grant execute on function public.instalment_change_in_account(uuid, uuid) to authenticated;

-- The same for every table: a sync index, the updated_at stamp, live updates
-- and the policies of entries (members read; owners and editors add and
-- change), where own is what the row must name (person_in_account is from
-- 0010). No delete policy: rows are soft-deleted so the change syncs.
do $$
declare
  t text;
  own text;
begin
  for t, own in
    select * from (values
      ('instalment_settings', 'true'),
      ('instalment_plans', 'public.person_in_account(person_id, account_id)'),
      ('instalment_people', 'public.instalment_plan_in_account(plan_id, account_id) and public.person_in_account(person_id, account_id)'),
      ('instalment_changes', 'public.instalment_plan_in_account(plan_id, account_id)'),
      ('instalment_dues', 'public.instalment_plan_in_account(plan_id, account_id) '
                          'and (change_id is null or public.instalment_change_in_account(change_id, account_id))'),
      ('instalment_payments', 'public.instalment_plan_in_account(plan_id, account_id)')
    ) as v (t, own)
  loop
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
      'create policy "editors add" on public.%I for insert with check ('
      'public.account_role(account_id) in (''owner'', ''editor'') and %s)', t, own);

    execute format('drop policy if exists "editors change" on public.%I', t);
    execute format(
      'create policy "editors change" on public.%I for update using (public.account_role(account_id) in (''owner'', ''editor'')) '
      'with check (public.account_role(account_id) in (''owner'', ''editor'') and %s)', t, own);

    if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
      begin
        execute format('alter publication supabase_realtime add table public.%I', t);
      exception when duplicate_object then null;
      end;
    end if;
  end loop;
end $$;
