-- Fix Dashboard Issue: "RLS Disabled in Public" for milestones table

-- 1. Enable RLS
ALTER TABLE public.milestones ENABLE ROW LEVEL SECURITY;

-- 2. Policies

-- Allow everyone to view milestones (since projects are generally viewable)
CREATE POLICY "Milestones are viewable by everyone" 
ON public.milestones FOR SELECT 
USING (true);

-- Allow Project Creators to insert milestones for their own projects
CREATE POLICY "Creators can insert milestones" 
ON public.milestones FOR INSERT 
WITH CHECK (
  auth.uid() = (
    SELECT creator_id FROM public.projects WHERE id = project_id
  )
);

-- Allow Project Creators to update milestones
CREATE POLICY "Creators can update their milestones" 
ON public.milestones FOR UPDATE 
USING (
  auth.uid() = (
    SELECT creator_id FROM public.projects WHERE id = project_id
  )
);

-- Allow Project Creators to delete milestones
CREATE POLICY "Creators can delete their milestones" 
ON public.milestones FOR DELETE 
USING (
  auth.uid() = (
    SELECT creator_id FROM public.projects WHERE id = project_id
  )
);
