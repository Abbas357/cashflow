-- Cash Flow: the how-to videos on YouTube, one for each account type and one
-- for the whole app ('cashflow').
--
-- Everyone can read them, signed in or not. They are changed only from the
-- Supabase dashboard: Table Editor, how_to_videos, the url of a row.
--
-- The addresses below are placeholders. A YouTube video has an id of exactly
-- 11 characters, so they open nothing until they are replaced.

create table if not exists public.how_to_videos (
  code       text primary key check (code ~ '^[a-z]{2,20}$'),   -- the account type, or cashflow
  title      text not null check (length(title) between 1 and 100),
  url        text not null check (url like 'https://%'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists how_to_videos_touch on public.how_to_videos;
create trigger how_to_videos_touch before insert or update on public.how_to_videos
  for each row execute function public.touch_updated_at();

alter table public.how_to_videos enable row level security;
revoke all on public.how_to_videos from public, anon, authenticated;
grant select on public.how_to_videos to anon, authenticated;

drop policy if exists "everyone reads" on public.how_to_videos;
create policy "everyone reads" on public.how_to_videos for select using (true);

-- Running this again keeps the addresses that were put in since.
insert into public.how_to_videos (code, title, url) values
  ('cashflow', 'Cash Flow', 'https://www.youtube.com/watch?v=REPLACE-ME-cashflow'),
  ('expense', 'Expense Tracker', 'https://www.youtube.com/watch?v=REPLACE-ME-expense'),
  ('debt', 'Debt Tracker', 'https://www.youtube.com/watch?v=REPLACE-ME-debt'),
  ('savings', 'Savings Goal', 'https://www.youtube.com/watch?v=REPLACE-ME-savings'),
  ('committee', 'Committee', 'https://www.youtube.com/watch?v=REPLACE-ME-committee'),
  ('bills', 'Bills and Subscriptions', 'https://www.youtube.com/watch?v=REPLACE-ME-bills'),
  ('group', 'Group Expenses', 'https://www.youtube.com/watch?v=REPLACE-ME-group'),
  ('grocery', 'Grocery and Ration', 'https://www.youtube.com/watch?v=REPLACE-ME-grocery'),
  ('todo', 'Financial To-do', 'https://www.youtube.com/watch?v=REPLACE-ME-todo'),
  ('shop', 'Shop', 'https://www.youtube.com/watch?v=REPLACE-ME-shop'),
  ('rent', 'Rent and Tenants', 'https://www.youtube.com/watch?v=REPLACE-ME-rent'),
  ('fees', 'Fee Collection', 'https://www.youtube.com/watch?v=REPLACE-ME-fees'),
  ('staff', 'Staff and Salary', 'https://www.youtube.com/watch?v=REPLACE-ME-staff'),
  ('project', 'Project', 'https://www.youtube.com/watch?v=REPLACE-ME-project'),
  ('invoices', 'Invoices', 'https://www.youtube.com/watch?v=REPLACE-ME-invoices'),
  ('bookings', 'Bookings and Rentals', 'https://www.youtube.com/watch?v=REPLACE-ME-bookings'),
  ('clinic', 'Clinic', 'https://www.youtube.com/watch?v=REPLACE-ME-clinic'),
  ('bus', 'Bus Fare', 'https://www.youtube.com/watch?v=REPLACE-ME-bus'),
  ('tailor', 'Tailor', 'https://www.youtube.com/watch?v=REPLACE-ME-tailor'),
  ('instalments', 'Instalment Plans', 'https://www.youtube.com/watch?v=REPLACE-ME-instalments')
on conflict (code) do nothing;
