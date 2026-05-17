-- Create a new storage bucket for milestone proofs
insert into storage.buckets (id, name, public)
values ('milestone_proofs', 'milestone_proofs', true)
on conflict (id) do nothing;

-- Set up RLS for the bucket
-- Allow authenticated users to upload files
create policy "Allow authenticated uploads"
on storage.objects for insert
to authenticated
with check ( bucket_id = 'milestone_proofs' );

-- Allow public access to view files (since we set public = true)
create policy "Allow public view"
on storage.objects for select
to public
using ( bucket_id = 'milestone_proofs' );
