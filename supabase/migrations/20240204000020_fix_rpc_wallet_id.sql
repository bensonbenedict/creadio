-- Fix RPCs for wallet_id constraint
-- Both approve_milestone and request_withdrawal need to insert the wallet_id 
-- into the transactions table now that it is a required NOT NULL column.

-- 1. Fix approve_milestone
create or replace function approve_milestone(milestone_id_input uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_amount int;
  v_project_id uuid;
  v_provider_id uuid;
  v_current_status text;
  v_project_creator_id uuid;
  v_wallet_id uuid;
begin
  -- 1. Get milestone details
  select amount, project_id, status into v_amount, v_project_id, v_current_status
  from public.milestones
  where id = milestone_id_input;

  if not found then
    raise exception 'Milestone not found';
  end if;

  if v_current_status = 'approved' then
    return; -- Already approved, do nothing
  end if;

  -- 2. Get project details to verify owner and get provider
  select creator_id, assigned_provider_id into v_project_creator_id, v_provider_id
  from public.projects
  where id = v_project_id;

  -- 3. Security Check: Ensure the caller is the project creator
  if auth.uid() <> v_project_creator_id then
    raise exception 'Only the project creator can approve milestones';
  end if;

  if v_provider_id is null then
    raise exception 'No provider assigned to this project';
  end if;

  -- 4. Update Provider Wallet (Explicit Logic) and get wallet ID
  -- Ensure wallet row exists
  if exists (select 1 from public.wallets where user_id = v_provider_id) then
    -- Update existing
    update public.wallets
    set balance = balance + v_amount
    where user_id = v_provider_id
    returning id into v_wallet_id;
  else
    -- Create new
    insert into public.wallets (user_id, balance)
    values (v_provider_id, v_amount)
    returning id into v_wallet_id;
  end if;

  -- 5. Record Transaction
  insert into public.transactions (user_id, project_id, milestone_id, amount, type, wallet_id)
  values (v_provider_id, v_project_id, milestone_id_input, v_amount, 'milestone_payout', v_wallet_id);

  -- 6. Update Milestone Status
  update public.milestones
  set status = 'approved'
  where id = milestone_id_input;

end;
$$;


-- 2. Fix request_withdrawal
create or replace function request_withdrawal(amount_input int4)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_withdrawable int4;
  v_current_balance int4;
  v_wallet_id uuid;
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
  select balance into v_current_balance
  from public.wallets
  where user_id = auth.uid();

  if v_current_balance < amount_input then
     raise exception 'Insufficient wallet balance.';
  end if;

  -- 4. Execute Withdrawal
  -- Deduct from Wallet and get wallet ID
  update public.wallets
  set balance = balance - amount_input
  where user_id = auth.uid()
  returning id into v_wallet_id;

  -- Record Transaction
  insert into public.transactions (user_id, amount, type, wallet_id)
  values (auth.uid(), amount_input, 'withdrawal', v_wallet_id);

end;
$$;
