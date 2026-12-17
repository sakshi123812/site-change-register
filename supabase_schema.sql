-- ============================================================
-- Site Change Register  ·  Supabase setup (run once)
-- Automation & R&D teams + activity log
-- Supabase -> SQL Editor -> New query -> paste ALL -> Run
-- (Safe to run again on an existing database.)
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
-- Activity log: one row per action. Nobody can edit or delete rows.
create table if not exists activity (
  id bigserial primary key,
  k text unique not null,             -- id created in the browser (prevents duplicates)
  at timestamptz not null default now(),
  user_email text,
  user_name text,
  team text,                          -- team of the person who did it
  action text,                        -- Created / Edited / Status / Deleted
  detail text,
  rec_id bigint,
  rec_no text,
  rec_title text,
  rec_team text                       -- team the record belongs to
);
alter table changes  enable row level security;
alter table settings enable row level security;
alter table activity enable row level security;

-- 2. Who is signed in ------------------------------------------
-- Team comes from app_metadata.team ('automation' or 'rnd'). It is set
-- by the administrator (section 5) and cannot be changed by the user.
create or replace function my_team() returns text
language sql stable as $$
  select case when auth.jwt() -> 'app_metadata' ->> 'team' = 'automation'
              then 'automation' else 'rnd' end
$$;
create or replace function my_role() returns text
language sql stable as $$
  select coalesce(auth.jwt() -> 'app_metadata' ->> 'role', 'engineer')
$$;

-- 3. Visibility rules ------------------------------------------
--   Automation: sees ALL records (Automation + R&D)
--   R&D:        sees only R&D records
--   Everyone:   can add / edit / delete only records of their own team
drop policy if exists "open changes"  on changes;
drop policy if exists "open settings" on settings;
drop policy if exists "team changes"  on changes;
drop policy if exists "team settings" on settings;
drop policy if exists "changes read"   on changes;
drop policy if exists "changes insert" on changes;
drop policy if exists "changes update" on changes;
drop policy if exists "changes delete" on changes;

create policy "changes read" on changes for select to authenticated
  using (my_team() = 'automation' or data->>'team' = my_team());
create policy "changes insert" on changes for insert to authenticated
  with check (data->>'team' = my_team());
create policy "changes update" on changes for update to authenticated
  using (data->>'team' = my_team()) with check (data->>'team' = my_team());
create policy "changes delete" on changes for delete to authenticated
  using (data->>'team' = my_team());

create policy "team settings" on settings for all to authenticated
  using (true) with check (true);

drop policy if exists "activity read"   on activity;
drop policy if exists "activity insert" on activity;
create policy "activity read" on activity for select to authenticated
  using (my_team() = 'automation' or rec_team = my_team());
create policy "activity insert" on activity for insert to authenticated
  with check (true);
-- no update / delete policy on activity = the log cannot be changed

-- The database writes the real name, e-mail and team into every
-- activity row, so nobody can log an action under another name.
create or replace function stamp_activity() returns trigger
language plpgsql as $$
begin
  new.user_email := auth.jwt() ->> 'email';
  new.user_name  := coalesce(auth.jwt() -> 'user_metadata' ->> 'name', split_part(auth.jwt() ->> 'email','@',1));
  new.team       := my_team();
  new.at         := now();
  new.rec_team   := my_team();   -- people can only change records of their own team
  return new;
end $$;
drop trigger if exists activity_stamp on activity;
create trigger activity_stamp before insert on activity
for each row execute function stamp_activity();

-- 4. Rules on change records -----------------------------------
--   * only an approver can set Approved / Verified / Rejected
--   * a Verified record can only be changed or deleted by an approver
--   * the team and the "added by" name of a record cannot be changed
create or replace function enforce_change_rules() returns trigger
language plpgsql as $$
declare r text := my_role();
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
  if old.data->>'team' is distinct from new.data->>'team'
     or old.data->>'cby' is distinct from new.data->>'cby' then
    raise exception 'Team and "added by" cannot be changed';
  end if;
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

-- 5. Users --------------------------------------------------------
-- Create each person in: Authentication -> Users -> Add user -> Create new user
-- (tick "Auto Confirm User"). Then run ONE line per person below.
-- team = 'automation' or 'rnd'   ·   role = 'approver' or 'engineer'
--
-- Automation engineer:
-- update auth.users set
--   raw_app_meta_data  = coalesce(raw_app_meta_data,'{}'::jsonb)  || '{"team":"automation","role":"engineer"}'::jsonb,
--   raw_user_meta_data = coalesce(raw_user_meta_data,'{}'::jsonb) || '{"name":"Aakash Sonwane"}'::jsonb
-- where email = 'aakash@yourcompany.com';
--
-- R&D engineer:
-- update auth.users set
--   raw_app_meta_data  = coalesce(raw_app_meta_data,'{}'::jsonb)  || '{"team":"rnd","role":"engineer"}'::jsonb,
--   raw_user_meta_data = coalesce(raw_user_meta_data,'{}'::jsonb) || '{"name":"Sakshi Sanap"}'::jsonb
-- where email = 'sakshi@yourcompany.com';
--
-- Approver (use the team the approver belongs to):
-- update auth.users set
--   raw_app_meta_data  = coalesce(raw_app_meta_data,'{}'::jsonb)  || '{"team":"automation","role":"approver"}'::jsonb,
--   raw_user_meta_data = coalesce(raw_user_meta_data,'{}'::jsonb) || '{"name":"Sagar Shinde"}'::jsonb
-- where email = 'sagar@yourcompany.com';
--
-- A user changed here must sign out and sign in again to get the new team.
--
-- Old records without a team are treated as R&D (visible to both teams):
-- update changes set data = data || '{"team":"rnd"}'::jsonb where data->>'team' is null;
--
-- IMPORTANT: Authentication -> Sign In / Providers -> Email ->
-- turn OFF "Allow new users to sign up", so only people you add can log in.
