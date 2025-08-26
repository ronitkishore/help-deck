-- Add RLS policies for server actions that use auth.uid() directly
-- These work alongside JWT-based policies for different access patterns

-- Boards: allow members to insert boards for their orgs
create policy boards_insert_by_user on public.boards
  for insert to authenticated
  with check (
    organization_id in (
      select get_user_org(auth.uid())
    )
  );

-- Boards: allow members to update boards in their orgs  
create policy boards_update_by_user on public.boards
  for update to authenticated
  using (
    organization_id in (
      select get_user_org(auth.uid())
    )
  )
  with check (
    organization_id in (
      select get_user_org(auth.uid())
    )
  );

-- Boards: allow members to delete boards in their orgs
create policy boards_delete_by_user on public.boards
  for delete to authenticated
  using (
    organization_id in (
      select get_user_org(auth.uid())
    )
  );

-- Posts: allow members to insert posts in their orgs
create policy posts_insert_by_user on public.posts
  for insert to authenticated
  with check (
    organization_id in (
      select get_user_org(auth.uid())
    )
  );

-- Posts: allow members to update posts in their orgs
create policy posts_update_by_user on public.posts
  for update to authenticated
  using (
    organization_id in (
      select get_user_org(auth.uid())
    )
  )
  with check (
    organization_id in (
      select get_user_org(auth.uid())
    )
  );

-- Posts: allow members to delete posts in their orgs
create policy posts_delete_by_user on public.posts
  for delete to authenticated
  using (
    organization_id in (
      select get_user_org(auth.uid())
    )
  );
