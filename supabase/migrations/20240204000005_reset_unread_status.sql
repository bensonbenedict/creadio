-- Reset all messages to READ
-- This is needed because the new 'is_read' column defaulted to false, 
-- making all historical messages show up as unread.

UPDATE public.messages
SET is_read = true;
