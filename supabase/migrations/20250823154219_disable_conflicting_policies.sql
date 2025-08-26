-- Disable membership-based RLS policies that conflict with JWT-based ones
-- This prevents infinite recursion in policy evaluation

-- Drop membership-based policies on organizations
drop policy if exists orgs_select_by_membership on public.organizations;

-- Drop membership-based policies on organization_members  
drop policy if exists org_members_select_by_membership on public.organization_members;

-- Drop membership-based policies on boards
drop policy if exists boards_select_by_membership on public.boards;

-- Drop membership-based policies on posts
drop policy if exists posts_select_by_membership on public.posts;
drop policy if exists posts_insert_by_membership on public.posts;
drop policy if exists posts_update_by_membership on public.posts;

-- Drop membership-based policies on comments
drop policy if exists comments_select_by_membership on public.comments;
drop policy if exists comments_insert_by_membership on public.comments;

-- Drop membership-based policies on votes
drop policy if exists votes_select_by_membership on public.votes;
drop policy if exists votes_insert_by_membership on public.votes;

-- Note: We'll rely on JWT-based policies and server-side RPC functions for member access
