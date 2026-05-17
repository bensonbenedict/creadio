-- Create a foreign key relationship between applications and profiles
-- This allows us to fetch profile data (name, avatar) for the provider of an application

do $$
begin
  if not exists (
    select 1 from information_schema.table_constraints
    where constraint_name = 'applications_provider_id_profiles_fkey'
  ) then
    alter table applications
    add constraint applications_provider_id_profiles_fkey
    foreign key (provider_id)
    references public.profiles (id);
  end if;
end $$;
