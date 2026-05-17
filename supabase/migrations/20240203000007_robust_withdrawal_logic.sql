-- SUPER ROBUST VERSION
-- Handles:
-- 1. Case sensitivity (Completed vs completed)
-- 2. Whitespace (completed vs "completed ")
-- 3. Differing transaction types
-- 4. Phantom projects
-- 5. Explicitly deleted projects

create or replace function get_withdrawable_balance()
returns int4
language plpgsql
security definer
set search_path = public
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
        -- Clean check: Lowercase and Trim
        lower(trim(both from coalesce(p.status, ''))) = 'completed'
        or t.project_id is null
        or p.id is null
      )
    )
    OR
    -- Case B: Deposits (Always allowed)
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
