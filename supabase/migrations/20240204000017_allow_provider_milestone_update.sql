-- Allow Assigned Providers to update milestones (e.g. to submit work)

CREATE POLICY "Providers can update assigned milestones" 
ON public.milestones FOR UPDATE 
USING (
  (select auth.uid()) = (
    SELECT assigned_provider_id FROM public.projects WHERE id = project_id
  )
);
