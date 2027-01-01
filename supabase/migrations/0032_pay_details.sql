-- Cash Flow: how an account wants to be paid.
--
-- Run after 0031. Only creates things, so it is safe on the live project and
-- safe to run twice. Nothing that exists is changed.
--
--   * pay_details holds one row per account: the lines its owner wrote, such
--     as a bank account or a wallet number, and the text of the owner's own
--     payment code. Its id must be the account's id, so two devices write the
--     same row and no other account can take that id first.
--   * The app prints them on the account's papers and puts the lines into
--     messages a person sends. Nothing here is checked, passed on to a bank or
--     used to move money.
--   * qr_text is kept exactly as it was read: a payment code ends in a check
--     over every character before it.
--   * Members read it, as it is on the papers of the account. Only the owner
--     writes it: an editor who could change an account number could turn the
--     customers' payments to another account.
--   * An app older than this migration never asks for this table. A newer app
--     run against a project without it keeps its rows on the device and
--     uploads them once this has been run.

create table if not exists public.pay_details (
  id         uuid primary key check (id = account_id),
  account_id uuid not null unique references public.accounts (id) on delete cascade,
  details    text not null default '' check (char_length(details) <= 400),
  qr_text    text not null default '' check (char_length(qr_text) <= 1000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists pay_details_sync on public.pay_details (updated_at, id);

drop trigger if exists pay_details_touch on public.pay_details;
create trigger pay_details_touch
  before insert or update on public.pay_details
  for each row execute function public.touch_updated_at();

alter table public.pay_details enable row level security;

drop policy if exists "members read pay details" on public.pay_details;
create policy "members read pay details" on public.pay_details
  for select using (public.account_role(account_id) is not null);

drop policy if exists "owner sets pay details" on public.pay_details;
create policy "owner sets pay details" on public.pay_details
  for insert with check (public.account_role(account_id) = 'owner');

drop policy if exists "owner changes pay details" on public.pay_details;
create policy "owner changes pay details" on public.pay_details
  for update using (public.account_role(account_id) = 'owner')
  with check (public.account_role(account_id) = 'owner');
-- No delete policy: rows are soft-deleted (deleted_at) so the change syncs.

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    begin
      alter publication supabase_realtime add table public.pay_details;
    exception when duplicate_object then null;
    end;
  end if;
end $$;
