-- Optimize RLS policies for Milestones to prevent re-evaluation of auth.uid() on every row

-- Drop old policies
DROP POLICY IF EXISTS "Creators can insert milestones" ON public.milestones;
DROP POLICY IF EXISTS "Creators can update their milestones" ON public.milestones;
DROP POLICY IF EXISTS "Creators can delete their milestones" ON public.milestones;

-- Re-create with optimized auth.uid() call

CREATE POLICY "Creators can insert milestones" 
ON public.milestones FOR INSERT 
WITH CHECK (
  (select auth.uid()) = (
    SELECT creator_id FROM public.projects WHERE id = project_id
  )
);

CREATE POLICY "Creators can update their milestones" 
ON public.milestones FOR UPDATE 
USING (
  (select auth.uid()) = (
    SELECT creator_id FROM public.projects WHERE id = project_id
  )
);

CREATE POLICY "Creators can delete their milestones" 
ON public.milestones FOR DELETE 
USING (
  (select auth.uid()) = (
    SELECT creator_id FROM public.projects WHERE id = project_id
  )
);
