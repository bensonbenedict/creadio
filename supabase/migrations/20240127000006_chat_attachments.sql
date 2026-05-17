-- Add attachments column to messages
alter table messages add column attachments jsonb[] default '{}';

-- Create storage bucket for chat attachments
insert into storage.buckets (id, name, public)
values ('chat_attachments', 'chat_attachments', true)
on conflict (id) do NOTHING;

-- Storage Policies
create policy "Authenticated users can upload chat attachments"
on storage.objects for insert
with check (
  bucket_id = 'chat_attachments' 
  and auth.role() = 'authenticated'
);

create policy "Anyone can view chat attachments"
on storage.objects for select
using ( bucket_id = 'chat_attachments' );
