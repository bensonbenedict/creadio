create table reviews (
  id uuid default gen_random_uuid() primary key,
  project_id uuid references projects(id) on delete cascade not null,
  reviewer_id uuid references auth.users not null,
  reviewee_id uuid references auth.users not null,
  rating int not null check (rating >= 1 and rating <= 5),
  comment text,
  created_at timestamp with time zone default now()
);

-- RLS
alter table reviews enable row level security;

create policy "Reviews are viewable by everyone" on reviews
  for select using (true);

create policy "Users can insert their own reviews" on reviews
  for insert with check (auth.uid() = reviewer_id);

-- Add constraint to prevent multiple reviews for same project by same user
alter table reviews add constraint unique_project_review unique (project_id, reviewer_id);
