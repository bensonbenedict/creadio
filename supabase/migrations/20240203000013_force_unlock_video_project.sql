-- FORCE UNLOCK SCRIPT
-- The project "video editing for instagram" is holding $300 in "Active" status.
-- This creates a "debt" against the new $500 earnings.
-- We force-complete it to release the full balance.

DO $$
BEGIN
    UPDATE public.projects
    SET status = 'completed'
    WHERE lower(title) like '%video%editing%instagram%'; 
    
    RAISE NOTICE 'Force completed video editing project.';
END;
$$;
