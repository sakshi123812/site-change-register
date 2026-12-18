-- Run this once in Supabase -> SQL Editor to remove the approval rules
-- from a database that was set up with the old supabase_schema.sql.

-- 4. Rules on change records -----------------------------------
--   * no approval step: everyone in a team can set any status
--   * the team and the "added by" name of a record cannot be changed
--   (team access itself is enforced by the row-level security above)
create or replace function enforce_change_rules() returns trigger
language plpgsql as $$
begin
  if tg_op = 'UPDATE' then
    if old.data->>'team' is distinct from new.data->>'team'
       or old.data->>'cby' is distinct from new.data->>'cby' then
      raise exception 'Team and "added by" cannot be changed';
    end if;
  end if;
  if tg_op = 'DELETE' then return old; end if;
  return new;
end $$;

drop trigger if exists changes_rules on changes;
create trigger changes_rules before insert or update or delete on changes
for each row execute function enforce_change_rules();

