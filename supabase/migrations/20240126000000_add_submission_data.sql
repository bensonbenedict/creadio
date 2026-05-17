-- Add submission_data column to milestones table
alter table public.milestones
add column submission_data text;
