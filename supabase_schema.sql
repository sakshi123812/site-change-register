-- ============================================================
-- Site Change Register  ·  Supabase setup (run once)
-- Supabase -> SQL Editor -> New query -> paste ALL -> Run
-- ============================================================

-- 1. Tables ---------------------------------------------------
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

-- 2. Only SIGNED-IN users can read or write ---------------------
drop policy if exists "open changes"  on changes;
drop policy if exists "open settings" on settings;
drop policy if exists "team changes"  on changes;
drop policy if exists "team settings" on settings;
create policy "team changes"  on changes  for all to authenticated using (true) with check (true);
create policy "team settings" on settings for all to authenticated using (true) with check (true);

-- 3. Rules enforced by the database itself ----------------------
--    * only an approver can set Approved / Verified / Rejected
--    * a Verified record can only be changed or deleted by an approver
create or replace function enforce_change_rules() returns trigger
language plpgsql as $$
declare r text := coalesce(auth.jwt() -> 'app_metadata' ->> 'role', 'engineer');
begin
  if tg_op = 'DELETE' then
    if old.data->>'sta' = 'Verified' and r <> 'approver' then
      raise exception 'Only an approver can delete a Verified record';
    end if;
    return old;
  end if;
  if tg_op = 'INSERT' then
    if new.data->>'sta' in ('Approved','Verified','Rejected') and r <> 'approver' then
      raise exception 'Only an approver can set %', new.data->>'sta';
    end if;
    return new;
  end if;
  -- UPDATE
  if old.data->>'sta' = 'Verified' and r <> 'approver' then
    raise exception 'Verified records are locked';
  end if;
  if old.data->>'sta' is distinct from new.data->>'sta'
     and new.data->>'sta' in ('Approved','Verified','Rejected') and r <> 'approver' then
    raise exception 'Only an approver can set %', new.data->>'sta';
  end if;
  return new;
end $$;

drop trigger if exists changes_rules on changes;
create trigger changes_rules before insert or update or delete on changes
for each row execute function enforce_change_rules();

-- 4. Users --------------------------------------------------------
-- Create each person in: Authentication -> Users -> Add user -> Create new user
-- (tick "Auto Confirm User"). Then run the lines below, one per person.
--
-- Approver (e.g. your manager):
-- update auth.users set
--   raw_app_meta_data  = coalesce(raw_app_meta_data,'{}'::jsonb)  || '{"role":"approver"}'::jsonb,
--   raw_user_meta_data = coalesce(raw_user_meta_data,'{}'::jsonb) || '{"name":"Sagar Shinde"}'::jsonb
-- where email = 'sagar@yourcompany.com';
--
-- Engineer (name only):
-- update auth.users set
--   raw_user_meta_data = coalesce(raw_user_meta_data,'{}'::jsonb) || '{"name":"Sakshi Sanap"}'::jsonb
-- where email = 'sakshi@yourcompany.com';
--
-- IMPORTANT: Authentication -> Sign In / Providers -> Email ->
-- turn OFF "Allow new users to sign up", so only people you add can log in.
