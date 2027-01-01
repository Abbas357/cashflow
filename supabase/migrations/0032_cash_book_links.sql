-- Cash Flow: "Also record in a cash book" for rent, fees and the costs of a clinic.
--
-- Run after 0031. Only creates things, so it is safe on the live project and
-- safe to run twice. Nothing that exists is changed.
--
--   * cash_book_links: which line of a cash book a payment wrote, for the
--     payments whose own table has no entry_id: rent_payments, rent_costs,
--     fee_payments, clinic_costs and clinic_payouts (source). source_id is the
--     payment's row, for a fee the receipt's. account_id is the account of the
--     payment, not of the cash book.
--   * The line itself is an ordinary entry, under the policies of entries:
--     someone who cannot see the cash book sees the link and not the line.
--   * Members read; owners and editors write, as with entries. Rows are only
--     soft-deleted (deleted_at), so deletions sync.
--   * An app older than this migration never asks for this table. A newer app
--     run against a project without it keeps its rows on the device and uploads
--     them once this has been run.

create table if not exists public.cash_book_links (
  id          uuid primary key,
  account_id  uuid not null references public.accounts (id) on delete cascade,
  source      text not null,
  source_id   uuid not null,
  entry_id    uuid not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  deleted_at  timestamptz
);

create index if not exists cash_book_links_sync on public.cash_book_links (updated_at, id);
create index if not exists cash_book_links_account on public.cash_book_links (account_id);

drop trigger if exists cash_book_links_touch on public.cash_book_links;
create trigger cash_book_links_touch before insert or update on public.cash_book_links
  for each row execute function public.touch_updated_at();

alter table public.cash_book_links enable row level security;

drop policy if exists "members read" on public.cash_book_links;
create policy "members read" on public.cash_book_links
  for select using (public.account_role(account_id) is not null);

drop policy if exists "editors add" on public.cash_book_links;
create policy "editors add" on public.cash_book_links
  for insert with check (public.account_role(account_id) in ('owner', 'editor'));

drop policy if exists "editors change" on public.cash_book_links;
create policy "editors change" on public.cash_book_links
  for update using (public.account_role(account_id) in ('owner', 'editor'))
  with check (public.account_role(account_id) in ('owner', 'editor'));
-- No delete policy: rows are soft-deleted so the change syncs.

-- Live updates.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    begin
      alter publication supabase_realtime add table public.cash_book_links;
    exception when duplicate_object then null;
    end;
  end if;
end $$;
