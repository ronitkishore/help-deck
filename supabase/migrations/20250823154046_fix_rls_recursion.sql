-- Fix RLS recursion by creating a security definer function for membership lookup
-- This bypasses RLS policies that cause infinite loops

create or replace function public.get_user_org(user_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  org_id uuid;
begin
  select organization_id into org_id
  from public.organization_members
  where organization_members.user_id = get_user_org.user_id
  limit 1;
  
  return org_id;
end;
$$;

-- Grant execute to authenticated users
grant execute on function public.get_user_org(uuid) to authenticated;
