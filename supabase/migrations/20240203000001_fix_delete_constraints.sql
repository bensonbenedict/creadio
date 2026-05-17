-- Fix transactions Foreign Keys to allow Project/Milestone deletion without losing money records

-- 1. Update transactions.project_id to ON DELETE SET NULL
alter table public.transactions
  drop constraint if exists transactions_project_id_fkey,
  add constraint transactions_project_id_fkey
    foreign key (project_id) references public.projects(id) on delete set null;

-- 2. Update transactions.milestone_id to ON DELETE SET NULL
alter table public.transactions
  drop constraint if exists transactions_milestone_id_fkey,
  add constraint transactions_milestone_id_fkey
    foreign key (milestone_id) references public.milestones(id) on delete set null;

-- 3. Ensure milestones and applications cascade (just in case previous migration wasn't run)
alter table public.milestones
  drop constraint if exists milestones_project_id_fkey,
  add constraint milestones_project_id_fkey
    foreign key (project_id) references public.projects(id) on delete cascade;

alter table public.applications
  drop constraint if exists applications_project_id_fkey,
  add constraint applications_project_id_fkey
    foreign key (project_id) references public.projects(id) on delete cascade;
