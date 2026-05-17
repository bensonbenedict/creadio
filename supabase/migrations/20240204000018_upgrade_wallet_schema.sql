-- Upgrade Wallet Schema (Safe Migration)
-- 1. Add primary key ID column to Wallets tables
ALTER TABLE public.wallets 
ADD COLUMN IF NOT EXISTS id uuid DEFAULT gen_random_uuid();

-- 2. Drop old primary key constraint (user_id) safely
do $$
begin
  if exists (select 1 from pg_constraint where conname = 'wallets_pkey') then
    alter table public.wallets drop constraint wallets_pkey;
  end if;
end $$;

-- 3. Set new ID as Primary Key
ALTER TABLE public.wallets 
ADD PRIMARY KEY (id);

-- 4. Ensure user_id remains unique (1-to-1 relationship for now)
ALTER TABLE public.wallets 
ADD CONSTRAINT wallets_user_id_key UNIQUE (user_id);


-- 5. Add wallet_id to Transactions
ALTER TABLE public.transactions 
ADD COLUMN IF NOT EXISTS wallet_id uuid REFERENCES public.wallets(id);

-- 6. Backfill wallet_id using user_id relationship
-- This links existing transactions to the user's wallet
UPDATE public.transactions t
SET wallet_id = w.id
FROM public.wallets w
WHERE t.user_id = w.user_id
AND t.wallet_id IS NULL;

-- 7. Enforce NOT NULL on wallet_id after backfill
ALTER TABLE public.transactions 
ALTER COLUMN wallet_id SET NOT NULL;


-- 8. Add Comments explaining the changes
COMMENT ON COLUMN public.wallets.id IS 'Unique identifier for the wallet, separate from user_id to allow future multi-wallet support.';
COMMENT ON COLUMN public.transactions.wallet_id IS 'Direct link to the specific wallet involved in the transaction.';
