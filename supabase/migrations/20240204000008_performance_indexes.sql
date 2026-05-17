-- Add indexes to improve Wallet and General App performance

-- Transactions: Critical for Wallet Screen history
CREATE INDEX IF NOT EXISTS idx_transactions_user_id 
ON public.transactions(user_id);

CREATE INDEX IF NOT EXISTS idx_transactions_created_at 
ON public.transactions(created_at);

CREATE INDEX IF NOT EXISTS idx_transactions_project_id 
ON public.transactions(project_id);


-- Projects: Critical for "My Projects" list and RLS checks
CREATE INDEX IF NOT EXISTS idx_projects_creator_id 
ON public.projects(creator_id);

CREATE INDEX IF NOT EXISTS idx_projects_assigned_provider_id 
ON public.projects(assigned_provider_id);

CREATE INDEX IF NOT EXISTS idx_projects_status 
ON public.projects(status);


-- Milestones: Critical for Project Details and Wallet joins
CREATE INDEX IF NOT EXISTS idx_milestones_project_id 
ON public.milestones(project_id);

-- Notifications: Critical for Notification Screen
CREATE INDEX IF NOT EXISTS idx_notifications_user_id 
ON public.notifications(user_id);

CREATE INDEX IF NOT EXISTS idx_notifications_created_at 
ON public.notifications(created_at);
