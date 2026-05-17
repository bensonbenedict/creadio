-- Consolidate multiple permissive SELECT policies on profiles table

-- Drop all known existing SELECT policies to remove redundancy
DROP POLICY IF EXISTS "Profiles are viewable by everyone" ON public.profiles;
DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON public.profiles;

-- Create a single, optimized SELECT policy
-- Allow everyone to view profiles (public data)
CREATE POLICY "Profiles are viewable by everyone"
ON public.profiles FOR SELECT
USING (true);
