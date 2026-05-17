-- Diagnostic RPC to debug Wallet Logic (Updated with Titles)
create or replace function debug_wallet_logic()
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_report text := '';
  r record;
  v_total_earnings int4 := 0;
  v_total_withdrawals int4 := 0;
  v_status_check text;
  v_project_title text;
begin
  v_report :=E'--- WALLET DEBUG REPORT ---\n';
  v_report := v_report || 'User ID: ' || auth.uid() || E'\n\n';

  v_report := v_report || E'--- EARNINGS ANALYSIS ---\n';
  
  for r in 
    select t.id, t.amount, t.type, t.project_id, p.status as p_status, p.id as p_real_id, p.title as p_title
    from public.transactions t
    left join public.projects p on t.project_id = p.id
    where t.user_id = auth.uid()
  loop
    v_project_title := coalesce(r.p_title, 'Unknown Project');
    v_report := v_report || 'TX: $' || r.amount || ' (' || r.type || ') - ' || v_project_title || E'\n';
    
    -- Check Logic
    if r.type = 'withdrawal' then
       v_report := v_report || '   -> DEDUCTION (Withdrawal)\n';
       v_total_withdrawals := v_total_withdrawals + r.amount;
    
    elsif r.type = 'deposit' then
       v_report := v_report || '   -> INCLUDED (Direct Deposit)\n';
       v_total_earnings := v_total_earnings + r.amount;
       
    elsif r.type = 'milestone_payout' then
       v_status_check := lower(trim(both from coalesce(r.p_status, '')));
       
       if v_status_check = 'completed' then
         v_report := v_report || '   -> INCLUDED (Project Completed)\n';
         v_total_earnings := v_total_earnings + r.amount;
         
       elsif r.project_id is null then
         v_report := v_report || '   -> INCLUDED (Project explicitly deleted)\n';
         v_total_earnings := v_total_earnings + r.amount;
         
       elsif r.p_real_id is null then
         v_report := v_report || '   -> INCLUDED (Phantom Project - Orphaned)\n';
         v_total_earnings := v_total_earnings + r.amount;
         
       else 
         -- EXCLUDED CASE
         v_report := v_report || '   -> [EXCLUDED] Reason: Project Status is "' || coalesce(r.p_status, 'NULL') || '" (Normalized: "' || v_status_check || '")\n';
       end if;
       
    else
       v_report := v_report || '   -> [IGNORED] Unknown Type\n';
    end if;
    v_report := v_report || E'\n';
    
  end loop;

  v_report := v_report || E'--- SUMMARY ---\n';
  v_report := v_report || 'Total Earnings Calculated: $' || v_total_earnings || E'\n';
  v_report := v_report || 'Total Withdrawals Deducted: $' || v_total_withdrawals || E'\n';
  v_report := v_report || 'Final Withdrawable: $' || greatest(0, v_total_earnings - v_total_withdrawals);

  return v_report;
end;
$$;
