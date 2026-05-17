-- Consolidate multiple permissive UPDATE policies on projects table

-- Drop all known existing UPDATE policies to remove redundancy
DROP POLICY IF EXISTS "Users can update their own projects" ON public.projects;
DROP POLICY IF EXISTS "Creators can update own projects" ON public.projects;

-- Re-create with optimized auth.uid() call
CREATE POLICY "Users can update their own projects" 
ON public.projects 
FOR UPDATE 
USING ( (select auth.uid()) = creator_id );
