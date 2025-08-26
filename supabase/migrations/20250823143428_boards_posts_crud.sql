-- Boards/Posts CRUD: soft delete, updated_at triggers, and RLS for insert/update/delete

-- Soft delete columns
alter table public.boards add column if not exists deleted_at timestamptz;
alter table public.posts add column if not exists deleted_at timestamptz;

-- Update updated_at on posts
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_posts_set_updated_at on public.posts;
create trigger trg_posts_set_updated_at
before update on public.posts
for each row execute function public.set_updated_at();

-- Boards RLS for mutations (members only)
drop policy if exists boards_insert_members on public.boards;
create policy boards_insert_members on public.boards
  for insert to authenticated
  with check (
    organization_id in (
      select organization_id from public.organization_members om where om.user_id = auth.uid()
    )
  );

drop policy if exists boards_update_members on public.boards;
create policy boards_update_members on public.boards
  for update to authenticated
  using (
    organization_id in (
      select organization_id from public.organization_members om where om.user_id = auth.uid()
    )
  )
  with check (
    organization_id in (
      select organization_id from public.organization_members om where om.user_id = auth.uid()
    )
  );

drop policy if exists boards_delete_members on public.boards;
create policy boards_delete_members on public.boards
  for delete to authenticated
  using (
    organization_id in (
      select organization_id from public.organization_members om where om.user_id = auth.uid()
    )
  );

-- Posts delete (soft delete handled at API layer by setting deleted_at)
drop policy if exists posts_delete_members on public.posts;
create policy posts_delete_members on public.posts
  for delete to authenticated
  using (
    organization_id in (
      select organization_id from public.organization_members om where om.user_id = auth.uid()
    )
  );

-- Exclude soft-deleted from selects
create or replace view public.v_boards as
  select * from public.boards where deleted_at is null;

create or replace view public.v_posts as
  select * from public.posts where deleted_at is null;


