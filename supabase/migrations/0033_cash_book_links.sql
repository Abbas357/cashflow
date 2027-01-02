-- Cash Flow: which cash book line a payment wrote.
--
-- Run after 0032. Only creates things, so it is safe on the live project and
-- safe to run twice. Nothing that exists is changed.
--
--   * A payment can also be written as a line in a cash book. Most types keep
--     the line's id in the payment itself (entry_id). The payments of Rent and
--     Tenants and of Fee Collection, the costs of a unit and of a clinic and
--     the payments to a clinic's doctors have no such column, and a table that
--     exists gets no new one. cash_book_links holds theirs.
--   * account_id is the account of the payment, source the payment's table and
--     source_id its row (for fees the receipt, whose rows are one line).
--     entry_id is the line, which is in a cash book: another account, maybe
--     one that not every member of this one may see.
--   * Members read; owners and editors write, as with entries. Rows are only
--     soft-deleted (deleted_at), so a payment that is taken back syncs.
--   * An app older than this migration never asks for this table, so a payment
--     taken back there leaves its line in the cash book. A newer app run
--     against a project without it keeps its rows on the device and uploads
--     them once this has been run.

create table if not exists public.cash_book_links (
  id          uuid primary key,
  account_id  uuid not null references public.accounts (id) on delete cascade,
  source      text not null check (char_length(source) between 1 and 60),
  source_id   uuid not null,
  entry_id    uuid not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  deleted_at  timestamptz
);

create index if not exists cash_book_links_sync on public.cash_book_links (updated_at, id);
create index if not exists cash_book_links_account on public.cash_book_links (account_id);

drop trigger if exists cash_book_links_touch on public.cash_book_links;
create trigger cash_book_links_touch
  before insert or update on public.cash_book_links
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
-- No delete policy: rows are soft-deleted (deleted_at) so the change syncs.

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    begin
      alter publication supabase_realtime add table public.cash_book_links;
    exception when duplicate_object then null;
    end;
  end if;
end $$;
