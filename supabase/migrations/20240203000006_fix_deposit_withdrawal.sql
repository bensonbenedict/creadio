-- Fixed: Include 'deposit' transactions in withdrawable balance.
-- Previously we only counted 'milestone_payout'. 
-- Deposits (direct credits) should always be withdrawable and not subject to project completion rules.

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
  -- We sum up positive transactions that are eligible for withdrawal.
  select coalesce(sum(t.amount), 0) into v_earnings
  from public.transactions t
  left join public.projects p on t.project_id = p.id
  where t.user_id = auth.uid()
  and (
    -- Case A: Milestone Payouts (Subject to Rules)
    (
      t.type = 'milestone_payout'
      and (
        p.status = 'completed'        -- Project Completed
        or t.project_id is null       -- Project Deleted (explicit null)
        or p.id is null               -- Phantom Project (orphaned ref)
      )
    )
    OR
    -- Case B: Direct Deposits (Always Withdrawable)
    t.type = 'deposit'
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
