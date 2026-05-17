-- RPC to fetch user chats AND unread count in one request
-- Updated to include last_message and last_message_at

-- DROP FIRST because return type signature changed
DROP FUNCTION IF EXISTS public.get_user_chats_with_unread();

CREATE OR REPLACE FUNCTION public.get_user_chats_with_unread()
RETURNS TABLE (
  id uuid,
  title text,
  description text,
  budget numeric,
  status text,
  creator_id uuid,
  assigned_provider_id uuid,
  created_at timestamp with time zone,
  unread_count bigint,
  other_user jsonb,
  last_message text,
  last_message_at timestamp with time zone
) 
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  current_user_id uuid;
BEGIN
  current_user_id := auth.uid();

  RETURN QUERY
  SELECT 
    p.id,
    p.title,
    p.description,
    p.budget::numeric,
    p.status,
    p.creator_id,
    p.assigned_provider_id,
    p.created_at,
    (
      SELECT count(*)::bigint
      FROM public.messages m
      WHERE m.project_id = p.id
      AND m.sender_id != current_user_id
      AND m.is_read = false
    ) as unread_count,
    -- Fetch the "other user" profile as JSON
    (
      SELECT row_to_json(prof) FROM (
        SELECT prof.id, prof.name, prof.avatar_url, prof.role 
        FROM public.profiles prof
        WHERE prof.id = (
          CASE 
            WHEN p.creator_id = current_user_id THEN p.assigned_provider_id 
            ELSE p.creator_id 
          END
        )
      ) prof
    )::jsonb as other_user,
    -- Fetch last message content
    (
      SELECT content 
      FROM public.messages m 
      WHERE m.project_id = p.id 
      ORDER BY m.created_at DESC 
      LIMIT 1
    ) as last_message,
    -- Fetch last message timestamp
    (
      SELECT m.created_at 
      FROM public.messages m 
      WHERE m.project_id = p.id 
      ORDER BY m.created_at DESC 
      LIMIT 1
    ) as last_message_at
  FROM public.projects p
  WHERE (p.creator_id = current_user_id OR p.assigned_provider_id = current_user_id)
  AND p.status != 'open'
  -- Order by most recent message, then unread count
  ORDER BY last_message_at DESC NULLS LAST, unread_count DESC, p.created_at DESC;
END;
$$;
