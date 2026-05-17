-- Simplifies get_withdrawable_balance to allow withdrawal of ANY milestone payout.
-- Previously we required the project to be 'completed', but if a milestone is approved, 
-- the funds are effectively released to the provider and should be withdrawable immediately.

create or replace function get_withdrawable_balance()
returns int4
language plpgsql
security definer
as $$
declare
  v_earnings int4;
  v_withdrawals int4;
begin
  -- 1. Calculate Earnings (Total lifetime earnings from milestones)
  -- We count ALL 'milestone_payout' transactions for this user.
  -- This includes payments from active projects, completed projects, and deleted projects.
  select coalesce(sum(amount), 0) into v_earnings
  from public.transactions
  where user_id = auth.uid()
  and type = 'milestone_payout';

  -- 2. Calculate Total Withdrawals processed so far
  select coalesce(sum(amount), 0) into v_withdrawals
  from public.transactions
  where user_id = auth.uid()
  and type = 'withdrawal';

  -- 3. Return the difference (Available to withdraw)
  return greatest(0, v_earnings - v_withdrawals);
end;
$$;
