-- Reverting to Strict Logic based on User Requirement:
-- "Only can the provider withdraw the money ... after all the milestones of that particular project are completed"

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
  --  a) Transactions from currently COMPLETED projects
  --  b) Transactions where project_id is NULL (Project was deleted, so we allow withdrawal to avoid locking funds)
  select coalesce(sum(t.amount), 0) into v_earnings
  from public.transactions t
  left join public.projects p on t.project_id = p.id
  where t.user_id = auth.uid()
  and t.type = 'milestone_payout'
  and (
    p.status = 'completed'  -- Strict Rule: Project must be completed
    or
    t.project_id is null    -- Exception: Project deleted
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
