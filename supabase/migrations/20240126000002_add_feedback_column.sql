-- Add feedback column to milestones table
alter table public.milestones
add column feedback text;
