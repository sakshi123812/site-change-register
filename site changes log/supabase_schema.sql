-- Run this in Supabase: SQL Editor -> New query -> paste -> Run
-- (Needed only when the page is connected to Supabase for shared data.)

create table if not exists changes (
  id bigint primary key,
  data jsonb not null,
  updated_at timestamptz default now()
);

create table if not exists settings (
  key text primary key,
  value jsonb not null
);

alter table changes  enable row level security;
alter table settings enable row level security;

-- OPEN access for testing only. Replace with login-based rules before real use.
create policy "open changes"  on changes  for all using (true) with check (true);
create policy "open settings" on settings for all using (true) with check (true);
