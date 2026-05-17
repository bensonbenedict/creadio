-- Add read status to messages
ALTER TABLE public.messages 
ADD COLUMN is_read boolean DEFAULT false NOT NULL;

-- Index for counting unread messages efficiently
-- We often query: count(*) where project_id = X and sender_id != Me and is_read = false
CREATE INDEX idx_messages_unread 
ON public.messages(project_id, sender_id, is_read);
