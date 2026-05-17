-- RPC to count number of unread CONVERSATIONS (unique projects)
-- Fixed to ONLY count projects where the user is a participant (Creator or Provider)

CREATE OR REPLACE FUNCTION public.get_unread_conv_count()
RETURNS integer
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT count(DISTINCT m.project_id)::int
  FROM public.messages m
  JOIN public.projects p ON m.project_id = p.id
  WHERE m.sender_id != auth.uid()
  AND m.is_read = false
  -- CRITICAL FIX: Only count if user is deeply involved in the project
  AND (p.creator_id = auth.uid() OR p.assigned_provider_id = auth.uid());
$$;
