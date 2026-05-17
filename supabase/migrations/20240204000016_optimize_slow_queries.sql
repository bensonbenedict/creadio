-- Optimize Slow Queries reported in Supabase Dashboard

-- 1. Optimization for `get_unread_conv_count` RPC
-- This query filters by `project_id`, `is_read`, and `sender_id`.
-- A composite index allows Postgres to satisfy the count query significantly faster (Index Scan).
CREATE INDEX IF NOT EXISTS idx_messages_unread_filtering
ON public.messages(project_id, is_read, sender_id);

-- 2. Optimization for Notifications Realtime/Filtering
-- Realtime often filters by `user_id` (already indexed) and sometimes `is_read` status.
CREATE INDEX IF NOT EXISTS idx_notifications_is_read
ON public.notifications(read);

-- 3. Optimization for Projects RLS in Realtime
-- Realtime watches `projects`. RLS checks `creator_id` and `assigned_provider_id` (already indexed).
-- Ensure `id` lookup is fast (PK handles this).
-- No additional index needed for projects currently as vital columns are indexed.
