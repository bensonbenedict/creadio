-- Allow public read access to profiles so reviews can show reviewer names
-- Check if policy exists or create new one. safely.
drop policy if exists "Profiles are viewable by everyone" on profiles;
create policy "Profiles are viewable by everyone" on profiles
  for select using (true);
