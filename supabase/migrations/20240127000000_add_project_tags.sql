-- Add platform and project_type columns to projects table
alter table public.projects 
add column platform text,
add column project_type text;
