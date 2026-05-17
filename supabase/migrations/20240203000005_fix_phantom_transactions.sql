-- Fixing "Phantom" Project Issues
-- If a project was deleted BEFORE we fixed the "ON DELETE SET NULL" constraint,
-- the transaction might still hold a project_id that doesn't exist in the projects table.
-- These transactions are effectively "orphaned" and should be withdrawable.

create or replace function get_withdrawable_balance()
returns int4
language plpgsql
security definer
as $$
declare
  v_earnings int4;
  v_withdrawals int4;
begin
  -- 1. Calculate Earnings
  -- VALID SOURCES:
  --  a) Completed Projects
  --  b) Explicitly Deleted Projects (project_id is NULL)
  --  c) Phantom Projects (project_id exists but join fails -> p.id is NULL)
  select coalesce(sum(t.amount), 0) into v_earnings
  from public.transactions t
  left join public.projects p on t.project_id = p.id
  where t.user_id = auth.uid()
  and t.type = 'milestone_payout'
  and (
    p.status = 'completed'        -- Normal Case
    or
    t.project_id is null          -- Explicitly Deleted
    or
    p.id is null                  -- Phantom / Orphaned (Project deleted previously)
  );

  -- 2. Calculate Total Withdrawals processed so far
  select coalesce(sum(amount), 0) into v_withdrawals
  from public.transactions
  where user_id = auth.uid()
  and type = 'withdrawal';

  -- 3. Return the difference (Available to withdraw)
  return greatest(0, v_earnings - v_withdrawals);
end;
$$;
