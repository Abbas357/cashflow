-- Cash Flow: Bus Fare (the seats of each day's trips, sold one by one).
--
-- Run after 0023. Only creates things, so it is safe on the live project and
-- safe to run twice. Nothing that exists is changed.
--
--   * bus_settings: one per account. Its id must be the account's id, so two
--     devices setting it up write the same row. The company for the top of a
--     ticket, the ticket's footer, and how many minutes before a trip leaves
--     a reservation is held until.
--   * bus_vehicles: each bus: name, plate, class, what is on board, and
--     seats, which holds how they stand (as text the app reads: the style,
--     the driver's and the door's side, and each seat's name and place).
--   * bus_photos: the small picture of a bus, at most 640 px wide, apart so
--     that a list of buses never loads it. Its id is made from the bus.
--   * bus_routes: from, to, the stops on the way, the minutes it takes and
--     the usual fare; bus_fares: the fare of a part of the way. A fare's id
--     is made from its route and its place, so two devices changing one
--     route offline write the same rows.
--   * bus_timetable: a route, a bus, a time (minutes after midnight) and the
--     weekdays it runs (one bit for each, Monday first).
--   * bus_trips: one bus on one day. It keeps its own copy of the road, the
--     fares, the bus and its seats, so a later change to any of them never
--     alters a trip already made. A trip of the timetable takes its id from
--     its timetable row and its day, so two devices adding it offline add it
--     once.
--   * bus_tickets: the passenger (a row of people, migration 0010) as given
--     for this ticket, with an optional email and identity card number, a
--     discount, a note, and when it was reserved, confirmed and cancelled.
--   * bus_ticket_seats: each seat of a ticket with its own from, to and
--     fare, and if wished its own name, identity card number and man or
--     woman. Two tickets may name one seat: two devices that sold it offline
--     both keep their ticket, and the app shows the seat as booked twice.
--   * bus_payments: money taken for a ticket, or given back.
--   * bus_costs: diesel, toll and the rest, for one trip.
--   * A day that is past is final. The app refuses to change it, below the
--     screen; the cloud does not refuse by date, because what was done
--     offline in time must still upload later.
--   * Members read; owners and editors write, as with entries, and every row
--     must name a trip, ticket, route, bus or person of its own account.
--     Rows are only soft-deleted (deleted_at), so deletions sync.
--   * An app older than this migration never asks for these tables. A newer
--     app run against a project without them keeps their rows on the device
--     and uploads them once this has been run.

-- The id of a part of something: uuid v5 (url namespace) of
-- 'cashflow:bus:<id>:<part>', as the app makes it, where part is 'photo' for
-- a bus, 'fare:<n>' for a route and the day for a timetable row. digest is
-- from pgcrypto (0001).
create or replace function public.bus_part_id(p_id uuid, p_part text)
returns uuid language sql immutable set search_path = '' as $$
  select encode(set_byte(set_byte(h, 6, (get_byte(h, 6) & 15) | 80), 8, (get_byte(h, 8) & 63) | 128), 'hex')::uuid
  from (
    select substring(
      extensions.digest(
        decode('6ba7b8119dad11d180b400c04fd430c8', 'hex')
          || convert_to('cashflow:bus:' || p_id::text || ':' || p_part, 'UTF8'),
        'sha1'
      ) from 1 for 16
    ) as h
  ) s
$$;

create table if not exists public.bus_settings (
  id              uuid primary key check (id = account_id),
  account_id      uuid not null references public.accounts (id) on delete cascade,
  name            text not null default '',
  address         text not null default '',
  phone           text not null default '',
  footer          text not null default '',
  hold_minutes    integer not null default 30 check (hold_minutes >= 0),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.bus_vehicles (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  name            text not null,
  plate           text not null default '',
  class_name      text not null default '',
  on_board        text not null default '',
  seats           text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.bus_photos (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  vehicle_id      uuid not null,
  photo           text not null check (length(photo) <= 400000),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  check (id = public.bus_part_id(vehicle_id, 'photo'))
);

create table if not exists public.bus_routes (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  from_place      text not null,
  to_place        text not null,
  stops           text not null default '[]',
  takes           integer not null default 0 check (takes >= 0),
  fare            numeric(16, 2) not null default 0 check (fare >= 0),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.bus_fares (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  route_id        uuid not null,
  from_place      text not null,
  to_place        text not null,
  fare            numeric(16, 2) not null default 0 check (fare >= 0),
  sort_order      integer not null default 0,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  check (id = public.bus_part_id(route_id, 'fare:' || sort_order))
);

create table if not exists public.bus_timetable (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  route_id        uuid not null,
  vehicle_id      uuid not null,
  leaves          integer not null check (leaves between 0 and 1439),
  weekdays        integer not null default 127 check (weekdays between 1 and 127),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.bus_trips (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  timetable_id    uuid,
  route_id        uuid,
  vehicle_id      uuid,
  day             date not null,
  leaves          integer not null check (leaves between 0 and 1439),
  from_place      text not null,
  to_place        text not null,
  stops           text not null default '[]',
  takes           integer not null default 0 check (takes >= 0),
  fare            numeric(16, 2) not null default 0 check (fare >= 0),
  fares           text not null default '[]',
  vehicle_name    text not null default '',
  plate           text not null default '',
  class_name      text not null default '',
  on_board        text not null default '',
  seats           text not null,
  driver          text not null default '',
  driver_phone    text not null default '',
  conductor       text not null default '',
  conductor_phone text not null default '',
  left_at         timestamptz,
  closed_at       timestamptz,
  cancelled_at    timestamptz,
  cash_in_id      uuid,
  cash_out_id     uuid,
  closed_in       numeric(16, 2),
  closed_out      numeric(16, 2),
  created_by      text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  -- A version 5 id is one made from a timetable row and a day: only its own.
  check (
    substr(id::text, 15, 1) <> '5'
    or coalesce(id = public.bus_part_id(timetable_id, to_char(day, 'YYYY-MM-DD')), false)
  )
);

create table if not exists public.bus_tickets (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  trip_id         uuid not null,
  person_id       uuid not null,
  name            text not null default '',
  phone           text not null default '',
  email           text not null default '',
  card            text not null default '',
  discount        numeric(16, 2) not null default 0 check (discount >= 0),
  note            text not null default '',
  hold_minutes    integer not null default 30 check (hold_minutes >= 0),
  reserved_at     timestamptz,
  confirmed_at    timestamptz,
  cancelled_at    timestamptz,
  created_by      text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.bus_ticket_seats (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  ticket_id       uuid not null,
  seat            text not null,
  from_place      text not null,
  to_place        text not null,
  fare            numeric(16, 2) not null default 0 check (fare >= 0),
  name            text not null default '',
  card            text not null default '',
  sex             text not null default '' check (sex in ('', 'man', 'woman')),
  boarded_at      timestamptz,
  sort_order      integer not null default 0,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.bus_payments (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  ticket_id       uuid not null,
  kind            text not null default 'payment' check (kind in ('payment', 'refund')),
  amount          numeric(16, 2) not null check (amount > 0),
  occurred_at     timestamptz not null,
  method          text not null default 'cash',
  note            text not null default '',
  created_by      text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create table if not exists public.bus_costs (
  id              uuid primary key,
  account_id      uuid not null references public.accounts (id) on delete cascade,
  trip_id         uuid not null,
  what            text not null default 'other',
  note            text not null default '',
  amount          numeric(16, 2) not null check (amount > 0),
  occurred_at     timestamptz not null,
  from_cash       smallint not null default 1 check (from_cash in (0, 1)),
  created_by      text not null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create index if not exists bus_tickets_trip on public.bus_tickets (trip_id);
create index if not exists bus_ticket_seats_ticket on public.bus_ticket_seats (ticket_id);
create index if not exists bus_payments_ticket on public.bus_payments (ticket_id);
create index if not exists bus_costs_trip on public.bus_costs (trip_id);

-- The same for every table: a sync index, the updated_at stamp, the
-- policies of entries (members read; owners and editors add and change)
-- and live updates.
do $$
declare
  t text;
begin
  foreach t in array array['bus_settings', 'bus_vehicles', 'bus_photos', 'bus_routes', 'bus_fares', 'bus_timetable',
                           'bus_trips', 'bus_tickets', 'bus_ticket_seats', 'bus_payments', 'bus_costs'] loop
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

-- A row names a bus, route, trip or ticket of its own account.
create or replace function public.bus_vehicle_in_account(p_vehicle uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.bus_vehicles x where x.id = p_vehicle and x.account_id = p_account)
$$;

revoke execute on function public.bus_vehicle_in_account(uuid, uuid) from public, anon;
grant execute on function public.bus_vehicle_in_account(uuid, uuid) to authenticated;

create or replace function public.bus_route_in_account(p_route uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.bus_routes x where x.id = p_route and x.account_id = p_account)
$$;

revoke execute on function public.bus_route_in_account(uuid, uuid) from public, anon;
grant execute on function public.bus_route_in_account(uuid, uuid) to authenticated;

create or replace function public.bus_trip_in_account(p_trip uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.bus_trips x where x.id = p_trip and x.account_id = p_account)
$$;

revoke execute on function public.bus_trip_in_account(uuid, uuid) from public, anon;
grant execute on function public.bus_trip_in_account(uuid, uuid) to authenticated;

create or replace function public.bus_ticket_in_account(p_ticket uuid, p_account uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.bus_tickets x where x.id = p_ticket and x.account_id = p_account)
$$;

revoke execute on function public.bus_ticket_in_account(uuid, uuid) from public, anon;
grant execute on function public.bus_ticket_in_account(uuid, uuid) to authenticated;

-- The passenger is a person of the same account (person_in_account is from
-- 0010).
do $$
declare
  t text;
  own text;
begin
  for t, own in
    select * from (values
      ('bus_photos', 'public.bus_vehicle_in_account(vehicle_id, account_id)'),
      ('bus_fares', 'public.bus_route_in_account(route_id, account_id)'),
      ('bus_timetable', 'public.bus_route_in_account(route_id, account_id) and public.bus_vehicle_in_account(vehicle_id, account_id)'),
      ('bus_tickets', 'public.bus_trip_in_account(trip_id, account_id) and public.person_in_account(person_id, account_id)'),
      ('bus_ticket_seats', 'public.bus_ticket_in_account(ticket_id, account_id)'),
      ('bus_payments', 'public.bus_ticket_in_account(ticket_id, account_id)'),
      ('bus_costs', 'public.bus_trip_in_account(trip_id, account_id)')
    ) as v (t, own)
  loop
    execute format('drop policy if exists "editors add" on public.%I', t);
    execute format(
      'create policy "editors add" on public.%I for insert with check ('
      'public.account_role(account_id) in (''owner'', ''editor'') and %s)', t, own);

    execute format('drop policy if exists "editors change" on public.%I', t);
    execute format(
      'create policy "editors change" on public.%I for update using (public.account_role(account_id) in (''owner'', ''editor'')) '
      'with check (public.account_role(account_id) in (''owner'', ''editor'') and %s)', t, own);
  end loop;
end $$;

-- A timetable trip added on two devices offline is one row. The second to
-- arrive must not undo what was done on the first (its crew, that it left or
-- was closed): a row with another created_at was made apart, so the first is
-- kept, with what only the second one did. One that was deleted is taken
-- whole. The name puts this before bus_trips_touch, which stamps the result.
create or replace function public.bus_trip_made_twice()
returns trigger language plpgsql set search_path = '' as $$
begin
  if new.created_at = old.created_at or old.deleted_at is not null then
    return new;
  end if;
  old.left_at := coalesce(old.left_at, new.left_at);
  old.cancelled_at := coalesce(old.cancelled_at, new.cancelled_at);
  if old.closed_at is null then
    old.closed_at := new.closed_at;
    old.cash_in_id := new.cash_in_id;
    old.cash_out_id := new.cash_out_id;
    old.closed_in := new.closed_in;
    old.closed_out := new.closed_out;
  end if;
  return old;
end $$;

drop trigger if exists bus_trips_made_twice on public.bus_trips;
create trigger bus_trips_made_twice before update on public.bus_trips
  for each row execute function public.bus_trip_made_twice();
