-- Cash Flow: Tailor (customers' measurements, orders and delivery days).
--
-- Run after 0024. Only creates things, so it is safe on the live project and
-- safe to run twice. Nothing that exists is changed.
--
--   * tailor_settings: one per account. Its id must be the account's id, so
--     two devices setting it up write the same row. The shop for the top of
--     a receipt, its footer, and whether it measures in inches or cm.
--   * tailor_customers: the customer (a row of people, migration 0010, whose
--     id is also this row's id), their number, man, woman or child for the
--     pictures, an optional identity card number and a note. Two devices may
--     give one number while offline: both rows stay, and the app marks the
--     later one and gives it the next number when asked.
--   * tailor_garments: what is made here, its usual price and the styles
--     offered (a list as text the app reads); tailor_fields: what is measured
--     for it and which picture shows where. A row of the starting list has a
--     code and takes its id from the account and that code, so two devices
--     that set up one account offline write the same rows. One no longer
--     used is hidden, never deleted, so old measurements keep their names.
--   * tailor_sets: one customer's measurements for one garment on one day,
--     taken on the body or from a garment, with the style and a note.
--     tailor_values: each measurement of a set, in the set's own unit; its
--     id is made from its set and its field. A set is never written over: a
--     new one is added.
--   * tailor_orders: the customer, a number (treated as a customer's), the
--     day it was taken, a trial day if any, the delivery day, urgent, a
--     discount, and when it was cancelled.
--   * tailor_items: the garments of an order: how many, the price of each,
--     the set it is made to (perhaps another customer's), the style, the
--     cloth, and how far it is. photo is a file on the device that took it.
--   * tailor_payments: money received on an order. One payment that covers
--     several orders, oldest first, writes one row per order with the same
--     receipt_id. entry_id is the Cash In line it also wrote in a cash book,
--     when the person asked for one.
--   * Members read; owners and editors write, as with entries, and every row
--     must name a person, garment, set or order of its own account. Rows are
--     only soft-deleted (deleted_at), so deletions sync.
--   * An app older than this migration never asks for these tables. A newer
--     app run against a project without them keeps their rows on the device
--     and uploads them once this has been run.

-- The id of a part of something: uuid v5 (url namespace) of
-- 'cashflow:tailor:<id>:<part>', as the app makes it, where part is
-- 'garment:<code>' or 'field:<code>' for an account and 'value:<field>' for
-- a set. digest is from pgcrypto (0001).
create or replace function public.tailor_part_id(p_id uuid, p_part text)
returns uuid language sql immutable set search_path = '' as $$
  select encode(set_byte(set_byte(h, 6, (get_byte(h, 6) & 15) | 80), 8, (get_byte(h, 8) & 63) | 128), 'hex')::uuid
  from (
    select substring(
      extensions.digest(
        decode('6ba7b8119dad11d180b400c04fd430c8', 'hex')
          || convert_to('cashflow:tailor:' || p_id::text || ':' || p_part, 'UTF8'),
        'sha1'
      ) from 1 for 16
    ) as h
  ) s
$$;

create table if not exists public.tailor_settings (
  id              uuid primary key check (id = account_id),
  account_id      uuid not null references public.accounts (id) on delete cascade,
  name            text not null default '',
  address         text not null default '',
  phone           text not null default '',
  footer          text not null default '',
  unit            text not null default 'inch' check (unit in ('inch', 'cm')),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.tailor_customers (
  id              uuid primary key check (id = person_id),
  account_id      uuid not null references public.accounts (id) on delete cascade,
  person_id       uuid not null,
  number          integer not null check (number >= 1),
  figure          text not null default 'man' check (figure in ('man', 'woman', 'child')),
  card            text not null default '',
  note            text not null default '',
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.tailor_garments (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  code            text not null default '',
  name            text not null,
  price           numeric(16, 2) not null default 0 check (price >= 0),
  styles          text not null default '[]',
  sort_order      integer not null default 0,
  hidden          smallint not null default 0 check (hidden in (0, 1)),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  -- A version 5 id is one of the starting list: only its own account's.
  check (substr(id::text, 15, 1) <> '5' or id = public.tailor_part_id(account_id, 'garment:' || code))
);

create table if not exists public.tailor_fields (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  garment_id      uuid not null,
  code            text not null default '',
  name            text not null,
  picture         text not null default '',
  sort_order      integer not null default 0,
  hidden          smallint not null default 0 check (hidden in (0, 1)),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  check (substr(id::text, 15, 1) <> '5' or id = public.tailor_part_id(account_id, 'field:' || code))
);

create table if not exists public.tailor_sets (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  person_id       uuid not null,
  garment_id      uuid not null,
  day             date not null,
  unit            text not null default 'inch' check (unit in ('inch', 'cm')),
  taken_from      text not null default 'body' check (taken_from in ('body', 'garment')),
  style           text not null default '[]',
  note            text not null default '',
  created_by      text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.tailor_values (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  set_id          uuid not null,
  field_id        uuid not null,
  value           numeric(8, 3) not null check (value > 0),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  check (id = public.tailor_part_id(set_id, 'value:' || field_id))
);

create table if not exists public.tailor_orders (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  person_id       uuid not null,
  number          integer not null check (number >= 1),
  taken_on        date not null,
  trial_on        date,
  delivery_on     date not null,
  urgent          smallint not null default 0 check (urgent in (0, 1)),
  discount        numeric(16, 2) not null default 0 check (discount >= 0),
  note            text not null default '',
  cancelled_at    timestamptz,
  created_by      text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.tailor_items (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  order_id        uuid not null,
  garment_id      uuid not null,
  name            text not null,
  quantity        integer not null check (quantity >= 1),
  price           numeric(16, 2) not null default 0 check (price >= 0),
  set_id          uuid,
  style           text not null default '[]',
  note            text not null default '',
  cloth_from      text not null default 'customer' check (cloth_from in ('customer', 'shop')),
  cloth_amount    text not null default '',
  colour          text not null default '',
  photo           text,
  state           text not null default 'taken' check (state in ('taken', 'cutting', 'stitching', 'ready', 'delivered')),
  delivered_at    timestamptz,
  sort_order      integer not null default 0,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.tailor_payments (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  order_id        uuid not null,
  receipt_id      uuid not null,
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

create index if not exists tailor_sets_person on public.tailor_sets (person_id);
create index if not exists tailor_values_set on public.tailor_values (set_id);
create index if not exists tailor_items_order on public.tailor_items (order_id);
create index if not exists tailor_payments_order on public.tailor_payments (order_id);

-- A row names a garment, field, set or order of its own account.
create or replace function public.tailor_garment_in_account(p_garment uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.tailor_garments x where x.id = p_garment and x.account_id = p_account)
$$;

revoke execute on function public.tailor_garment_in_account(uuid, uuid) from public, anon;
grant execute on function public.tailor_garment_in_account(uuid, uuid) to authenticated;

create or replace function public.tailor_field_in_account(p_field uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.tailor_fields x where x.id = p_field and x.account_id = p_account)
$$;

revoke execute on function public.tailor_field_in_account(uuid, uuid) from public, anon;
grant execute on function public.tailor_field_in_account(uuid, uuid) to authenticated;

create or replace function public.tailor_set_in_account(p_set uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.tailor_sets x where x.id = p_set and x.account_id = p_account)
$$;

revoke execute on function public.tailor_set_in_account(uuid, uuid) from public, anon;
grant execute on function public.tailor_set_in_account(uuid, uuid) to authenticated;

create or replace function public.tailor_order_in_account(p_order uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.tailor_orders x where x.id = p_order and x.account_id = p_account)
$$;

revoke execute on function public.tailor_order_in_account(uuid, uuid) from public, anon;
grant execute on function public.tailor_order_in_account(uuid, uuid) to authenticated;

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
      ('tailor_settings', 'true'),
      ('tailor_customers', 'public.person_in_account(person_id, account_id)'),
      ('tailor_garments', 'true'),
      ('tailor_fields', 'public.tailor_garment_in_account(garment_id, account_id)'),
      ('tailor_sets', 'public.person_in_account(person_id, account_id) and public.tailor_garment_in_account(garment_id, account_id)'),
      ('tailor_values', 'public.tailor_set_in_account(set_id, account_id) and public.tailor_field_in_account(field_id, account_id)'),
      ('tailor_orders', 'public.person_in_account(person_id, account_id)'),
      ('tailor_items', 'public.tailor_order_in_account(order_id, account_id) and public.tailor_garment_in_account(garment_id, account_id) '
                       'and (set_id is null or public.tailor_set_in_account(set_id, account_id))'),
      ('tailor_payments', 'public.tailor_order_in_account(order_id, account_id)')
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
