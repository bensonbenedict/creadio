-- Allow project creators to update their own projects
-- (Ensures they can set assigned_provider_id and change status)
drop policy if exists "Users can update their own projects" on projects;
create policy "Users can update their own projects" on projects
  for update using (auth.uid() = creator_id);

-- Allow project creators to update applications (to accept/reject)
-- This checks if the current user is the creator of the parent project
drop policy if exists "Project creators can update applications" on applications;
create policy "Project creators can update applications" on applications
  for update using (
    exists (
      select 1 from projects
      where projects.id = applications.project_id
      and projects.creator_id = auth.uid()
    )
  );

-- Allow project creators to view applications for their projects
drop policy if exists "Project creators can view applications" on applications;
create policy "Project creators can view applications" on applications
  for select using (
    exists (
      select 1 from projects
      where projects.id = applications.project_id
      and projects.creator_id = auth.uid()
    )
  );
