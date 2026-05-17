-- 1. Enable DELETE policy for projects
create policy "Users can delete their own projects" on projects
  for delete using (auth.uid() = creator_id);

-- 2. Add CASCADE to Foreign Keys (drop and recreate)
-- Milestones
alter table milestones
  drop constraint milestones_project_id_fkey,
  add constraint milestones_project_id_fkey
    foreign key (project_id) references projects(id) on delete cascade;

-- Applications
alter table applications
  drop constraint applications_project_id_fkey,
  add constraint applications_project_id_fkey
    foreign key (project_id) references projects(id) on delete cascade;

-- Notifications (if related_id links to project, though it's loose usually. If strictly linked, cascade.)
-- Since notifications `related_id` is generic, we don't strictly cascade it via SQL usually, or we trigger it.
-- But if we want to clean up, we can query it. For now, strict FKs are milestones and applications.
