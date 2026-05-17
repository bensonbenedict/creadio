-- Enable Realtime for Wallets and Transactions
begin;
  -- Check if publication exists (default in Supabase), otherwise create it
  -- usually 'supabase_realtime' exists.
  
  -- Add tables to the publication
  alter publication supabase_realtime add table public.wallets;
  alter publication supabase_realtime add table public.transactions;
commit;
