-- Function to calculate how much a user can withdraw
-- Logic: (Sum of earnings from COMPLETED projects) - (Sum of previous withdrawals)
create or replace function get_withdrawable_balance()
returns int4
language plpgsql
security definer
as $$
declare
  v_earnings int4;
  v_withdrawals int4;
begin
  -- 1. Calculate Earnings from COMPLETED projects only
  select coalesce(sum(t.amount), 0) into v_earnings
  from public.transactions t
  join public.projects p on t.project_id = p.id
  where t.user_id = auth.uid()
  and t.type = 'milestone_payout'
  and p.status = 'completed';

  -- 2. Calculate Total Withdrawals processed so far
  select coalesce(sum(amount), 0) into v_withdrawals
  from public.transactions
  where user_id = auth.uid()
  and type = 'withdrawal';

  -- 3. Return the difference (Available to withdraw)
  -- Ensure we don't return negative values (though logically shouldn't happen if checks work)
  return greatest(0, v_earnings - v_withdrawals);
end;
$$;


-- Function to request a withdrawal
create or replace function request_withdrawal(amount_input int4)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_withdrawable int4;
  v_current_balance int4;
begin
  -- 1. Get current withdrawable limits
  v_withdrawable := get_withdrawable_balance();

  -- 2. Validation
  if amount_input <= 0 then
    raise exception 'Withdrawal amount must be greater than zero';
  end if;

  if amount_input > v_withdrawable then
    raise exception 'Insufficient withdrawable funds. Available: %', v_withdrawable;
  end if;

  -- 3. Get current total wallet balance to ensure they actually have the funds
  -- (Sanity check: Total Balance should rarely be less than Withdrawable, but good to check)
  select balance into v_current_balance
  from public.wallets
  where user_id = auth.uid();

  if v_current_balance < amount_input then
     raise exception 'Insufficient wallet balance.';
  end if;

  -- 4. Execute Withdrawal
  -- Deduct from Wallet
  update public.wallets
  set balance = balance - amount_input
  where user_id = auth.uid();

  -- Record Transaction
  insert into public.transactions (user_id, amount, type)
  values (auth.uid(), amount_input, 'withdrawal');

end;
$$;
