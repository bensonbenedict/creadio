-- Secure Milestone Approval Function (Explicit Logic)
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

  -- 4. Update Provider Wallet (Explicit Logic)
  -- Ensure wallet row exists
  if exists (select 1 from public.wallets where user_id = v_provider_id) then
    -- Update existing
    update public.wallets
    set balance = balance + v_amount
    where user_id = v_provider_id;
  else
    -- Create new
    insert into public.wallets (user_id, balance)
    values (v_provider_id, v_amount);
  end if;

  -- 5. Record Transaction
  insert into public.transactions (user_id, project_id, milestone_id, amount, type)
  values (v_provider_id, v_project_id, milestone_id_input, v_amount, 'milestone_payout');

  -- 6. Update Milestone Status
  update public.milestones
  set status = 'approved'
  where id = milestone_id_input;

end;
$$;
