-- Consolidate multiple permissive policies on applications table

-- Drop all known existing SELECT policies to remove redundancy
DROP POLICY IF EXISTS "Creators can view project applications" ON public.applications;
DROP POLICY IF EXISTS "Project creators can view applications" ON public.applications;
DROP POLICY IF EXISTS "Users can read applications" ON public.applications;
DROP POLICY IF EXISTS "Providers can view own applications" ON public.applications;
DROP POLICY IF EXISTS "Users can view relevant applications" ON public.applications;

-- Create a single, optimized SELECT policy
-- Users can view applications if:
-- 1. They are the applicant (provider_id = auth.uid())
-- 2. They are the project creator (via project_id)
CREATE POLICY "Users can view relevant applications"
ON public.applications FOR SELECT
USING (
  provider_id = (select auth.uid()) OR
  exists (
    select 1 from public.projects
    where projects.id = applications.project_id
    and projects.creator_id = (select auth.uid())
  )
);
