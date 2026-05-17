-- Create messages table
create table public.messages (
  id uuid default gen_random_uuid() primary key,
  project_id uuid references public.projects(id) on delete cascade not null,
  sender_id uuid references auth.users(id) on delete cascade not null,
  content text not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.messages enable row level security;

-- Policies
create policy "Users can view messages for their projects"
  on public.messages for select
  using (
    exists (
      select 1 from public.projects
      where id = messages.project_id
      and (creator_id = auth.uid() or assigned_provider_id = auth.uid())
    )
  );

create policy "Users can insert messages into their projects"
  on public.messages for insert
  with check (
    exists (
      select 1 from public.projects
      where id = project_id
      and (creator_id = auth.uid() or assigned_provider_id = auth.uid())
    )
  );

-- Enable Realtime
alter publication supabase_realtime add table public.messages;
