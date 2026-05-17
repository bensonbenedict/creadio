-- Add indexes to improve Chat performance and prevent Realtime timeouts

-- Index on project_id for faster RLS checks and filtering
CREATE INDEX IF NOT EXISTS idx_messages_project_id 
ON public.messages(project_id);

-- Index on created_at for faster sorting
CREATE INDEX IF NOT EXISTS idx_messages_created_at 
ON public.messages(created_at);
