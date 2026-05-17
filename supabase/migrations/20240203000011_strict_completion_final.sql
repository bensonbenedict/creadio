-- STRICT & ROBUST VERSION (Final)
-- Reverts "Implicit Completion" (User Requirement: Must be fully completed).
-- Keeps Robustness (Case-insensitivity, whitespace handling).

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
        -- STRICT RULE: Project Must Be Marked 'Completed'
        lower(trim(both from coalesce(p.status, ''))) = 'completed'
        
        -- Exception: Project was deleted (Don't lock funds forever if data is gone)
        or t.project_id is null
        or p.id is null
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
