-- DATA REPAIR SCRIPT
-- The user reports that a project appears "Completed" and work is done,
-- but the database stubbornly lists it as "active", blocking withdrawal.
-- This script finds all such projects and forces them to 'completed'.

DO $$
DECLARE
  r record;
BEGIN
  FOR r IN
    -- Find projects that SHOULD be completed
    SELECT p.id, p.title
    FROM public.projects p
    WHERE p.status = 'active'
    AND EXISTS (SELECT 1 FROM public.milestones m WHERE m.project_id = p.id) -- Has milestones
    AND NOT EXISTS ( -- But NO un-approved milestones
      SELECT 1 FROM public.milestones m 
      WHERE m.project_id = p.id 
      AND m.status != 'approved'
    )
  LOOP
    -- Update them
    UPDATE public.projects
    SET status = 'completed'
    WHERE id = r.id;
    
    RAISE NOTICE 'Fixed stuck project: %', r.title;
  END LOOP;
END;
$$;
