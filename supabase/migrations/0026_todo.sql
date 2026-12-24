-- Cash Flow: Financial To-do (things to buy, collect or pay, with a reminder).
--
-- Run after 0025. Only creates things, so it is safe on the live project and
-- safe to run twice. Nothing that exists is changed.
--
--   * todo_items: one thing to do: what it is (buy, collect, pay or other),
--     its title, what it should cost, who it is collected from or paid to (a
--     row of people, migration 0010), the day and the time ('17:30'), if it
--     is important, a note, how often it repeats, and the day and time its
--     repeats are counted from (so the 31st comes back after a short month,
--     and putting one off moves only that one), which of those days this one
--     stands for (repeat_on), if it reminds and how many days before. finished_on and finished_by say when it was done and by
--     whom; dropped_on that it will not be done. after_id is the finished
--     one it follows, when a repeat made it. Its id is then made from that
--     one, so two devices that finish one thing while offline make the next
--     one once.
--   * todo_steps: a short list inside one, each step with an amount if any
--     and its own tick. When steps have amounts, their total is the amount.
--     A step copied into the next one (after_id) has a made id too.
--   * todo_payments: money collected or paid for one: the parts, and what
--     finished it, whose id is made from the thing itself. entry_id is the
--     line it also wrote in a cash book, when the person asked for one.
--   * Members read; owners and editors write, as with entries, and every row
--     must name a person or a thing to do of its own account. Rows are only
--     soft-deleted (deleted_at), so deletions sync.
--   * An app older than this migration never asks for these tables. A newer
--     app run against a project without them keeps their rows on the device
--     and uploads them once this has been run.

-- The id of something made from another thing: uuid v5 (url namespace) of
-- 'cashflow:todo:<account>:<part>', as the app makes it, where part is
-- 'next:<item>', 'step:<item>:<step>' or 'finish:<item>'. digest is from
-- pgcrypto (0001).
create or replace function public.todo_part_id(p_account uuid, p_part text)
returns uuid language sql immutable set search_path = '' as $$
  select encode(set_byte(set_byte(h, 6, (get_byte(h, 6) & 15) | 80), 8, (get_byte(h, 8) & 63) | 128), 'hex')::uuid
  from (
    select substring(
      extensions.digest(
        decode('6ba7b8119dad11d180b400c04fd430c8', 'hex')
          || convert_to('cashflow:todo:' || p_account::text || ':' || p_part, 'UTF8'),
        'sha1'
      ) from 1 for 16
    ) as h
  ) s
$$;

create table if not exists public.todo_items (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  kind            text not null check (kind in ('buy', 'collect', 'pay', 'other')),
  title           text not null,
  amount          numeric(16, 2) check (amount is null or amount > 0),
  person_id       uuid,
  due_on          date,
  due_time        text check (due_time is null or due_time ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  important       smallint not null default 0 check (important in (0, 1)),
  note            text not null default '',
  repeats         text not null default 'never' check (repeats in ('never', 'day', 'week', 'month', 'year')),
  repeat_from     date,
  repeat_on       date,
  repeat_time     text check (repeat_time is null or repeat_time ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  remind          smallint not null default 1 check (remind in (0, 1)),
  remind_before   smallint not null default 0 check (remind_before between 0 and 365),
  finished_on     date,
  finished_by     text,
  dropped_on      date,
  after_id        uuid,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  -- A version 5 id is a made one: only its own account's.
  check (substr(id::text, 15, 1) <> '5' or (after_id is not null and id = public.todo_part_id(account_id, 'next:' || after_id)))
);

create table if not exists public.todo_steps (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  item_id         uuid not null,
  title           text not null,
  amount          numeric(16, 2) check (amount is null or amount > 0),
  sort_order      integer not null default 0,
  done            smallint not null default 0 check (done in (0, 1)),
  after_id        uuid,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  check (substr(id::text, 15, 1) <> '5'
    or (after_id is not null and id = public.todo_part_id(account_id, 'step:' || item_id || ':' || after_id)))
);

create table if not exists public.todo_payments (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  item_id         uuid not null,
  amount          numeric(16, 2) not null check (amount > 0),
  day             date not null,
  entry_id        uuid,
  created_by      text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  check (substr(id::text, 15, 1) <> '5' or id = public.todo_part_id(account_id, 'finish:' || item_id))
);

create index if not exists todo_steps_item on public.todo_steps (item_id);
create index if not exists todo_payments_item on public.todo_payments (item_id);

-- A step and a payment name a thing to do of their own account.
create or replace function public.todo_item_in_account(p_item uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.todo_items x where x.id = p_item and x.account_id = p_account)
$$;

revoke execute on function public.todo_item_in_account(uuid, uuid) from public, anon;
grant execute on function public.todo_item_in_account(uuid, uuid) to authenticated;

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
      ('todo_items', '(person_id is null or public.person_in_account(person_id, account_id))'),
      ('todo_steps', 'public.todo_item_in_account(item_id, account_id)'),
      ('todo_payments', 'public.todo_item_in_account(item_id, account_id)')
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
