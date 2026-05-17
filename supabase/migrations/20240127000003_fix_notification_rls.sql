-- Allow authenticated users to insert notifications (so they can notify others)
create policy "Users can insert notifications" on notifications
  for insert with check (auth.role() = 'authenticated');
