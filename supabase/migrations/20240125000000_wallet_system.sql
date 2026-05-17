-- Create Wallets Table
create table public.wallets (
  user_id uuid not null references auth.users(id) on delete cascade primary key,
  balance int4 not null default 0,
  created_at timestamptz default now()
);

-- Enable RLS for Wallets
alter table public.wallets enable row level security;

-- Create Policy: Users can view their own wallet
create policy "Users can view their own wallet"
  on public.wallets for select
  using ( auth.uid() = user_id );

-- Create Transactions Table
create table public.transactions (
  id uuid not null default gen_random_uuid() primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id),
  milestone_id uuid references public.milestones(id),
  amount int4 not null,
  type text not null check (type in ('deposit', 'withdrawal', 'milestone_payout')),
  created_at timestamptz default now()
);

-- Enable RLS for Transactions
alter table public.transactions enable row level security;

-- Create Policy: Users can view their own transactions
create policy "Users can view their own transactions"
  on public.transactions for select
  using ( auth.uid() = user_id );
