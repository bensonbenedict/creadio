-- Consolidate multiple permissive UPDATE policies on applications table

-- Drop all known existing UPDATE policies to remove redundancy
DROP POLICY IF EXISTS "Creators can update application status" ON public.applications;
DROP POLICY IF EXISTS "Project creators can update applications" ON public.applications;

-- Create a single, optimized UPDATE policy
-- Allow project creators to update applications (e.g. to accept/reject them)
CREATE POLICY "Project creators can update applications"
ON public.applications FOR UPDATE
USING (
  exists (
    select 1 from public.projects
    where projects.id = applications.project_id
    and projects.creator_id = (select auth.uid())
  )
);
