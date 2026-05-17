-- Allow updating messages (for marking as read)
create policy "Users can update messages for their projects"
  on public.messages for update
  using (
    exists (
      select 1 from public.projects
      where id = messages.project_id
      and (creator_id = auth.uid() or assigned_provider_id = auth.uid())
    )
  );
