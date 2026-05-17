-- Secure RPC to mark messages as read
-- This bypasses complex RLS by verifying permission explicitly inside the function

CREATE OR REPLACE FUNCTION public.mark_messages_read(p_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Check if executing user is a participant
  IF EXISTS (
    SELECT 1 FROM public.projects 
    WHERE id = p_id 
    AND (creator_id = auth.uid() OR assigned_provider_id = auth.uid())
  ) THEN
    -- Update unread messages sent by others
    UPDATE public.messages
    SET is_read = true
    WHERE project_id = p_id
    AND sender_id != auth.uid()
    AND is_read = false;
  END IF;
END;
$$;
