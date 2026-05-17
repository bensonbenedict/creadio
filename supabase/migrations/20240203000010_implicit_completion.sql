-- ULTIMATELY ROBUST VERSION
-- Handles:
-- 1. Explicit 'completed' status.
-- 2. Deleted content.
-- 3. "Implicitly Completed" projects (All milestones approved).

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
  select coalesce(sum(t.amount), 0) into v_earnings
  from public.transactions t
  left join public.projects p on t.project_id = p.id
  where t.user_id = auth.uid()
  and (
    -- Case A: Milestone Payouts
    (
      t.type = 'milestone_payout'
      and (
        -- 1. Explicitly Completed
        lower(trim(both from coalesce(p.status, ''))) = 'completed'
        
        -- 2. Explicitly Deleted
        or t.project_id is null
        or p.id is null
        
        -- 3. Implicitly Completed (All milestones approved)
        -- This covers cases where the creator forgot to mark the project as 'completed'
        -- but has approved and paid for all the work.
        or not exists (
            select 1 from public.milestones m
            where m.project_id = p.id
            and m.status != 'approved'
        )
      )
    )
    OR
    -- Case B: Direct Deposits (Always allowed)
    t.type = 'deposit'
  );

  -- 2. Calculate Total Withdrawals
  select coalesce(sum(amount), 0) into v_withdrawals
  from public.transactions
  where user_id = auth.uid()
  and type = 'withdrawal';

  -- 3. Return available
  return greatest(0, v_earnings - v_withdrawals);
end;
$$;
