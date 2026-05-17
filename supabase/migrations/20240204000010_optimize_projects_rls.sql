-- Optimize RLS policy for Projects to prevent re-evaluation of auth.uid() on every row

-- Drop the old policy
DROP POLICY IF EXISTS "Users can update their own projects" ON public.projects;

-- Re-create with optimized auth.uid() call
CREATE POLICY "Users can update their own projects" 
ON public.projects 
FOR UPDATE 
USING ( (select auth.uid()) = creator_id );
