-- Auth bootstrap regenerated with CLI timestamp

create extension if not exists pgcrypto;

-- Profiles mirror for auth.users
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  name text,
  avatar_url text,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists profiles_self_select on public.profiles;
create policy profiles_self_select on public.profiles
  for select to authenticated
  using (id = auth.uid());

drop policy if exists profiles_self_update on public.profiles;
create policy profiles_self_update on public.profiles
  for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

-- On new auth user: create profile, org, owner membership, and default boards
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_org_id uuid := gen_random_uuid();
  v_slug text := 'org_' || left(encode(gen_random_bytes(8), 'hex'), 8);
  v_name text := coalesce(split_part(new.email, '@', 1), 'My Organization');
begin
  insert into public.profiles (id, email)
  values (new.id, new.email)
  on conflict (id) do nothing;

  insert into public.organizations (id, name, slug)
  values (v_org_id, v_name, v_slug);

  insert into public.organization_members (organization_id, user_id, role)
  values (v_org_id, new.id, 'owner');

  insert into public.boards (organization_id, name, type, is_public) values
    (v_org_id, 'Feedback', 'feedback', true),
    (v_org_id, 'Bugs', 'bug', true),
    (v_org_id, 'Feature Requests', 'feature_request', true);

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Membership-based RLS (auth.uid())
drop policy if exists orgs_select_by_membership on public.organizations;
create policy orgs_select_by_membership on public.organizations
  for select to authenticated
  using (
    id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  );

drop policy if exists org_members_select_by_membership on public.organization_members;
create policy org_members_select_by_membership on public.organization_members
  for select to authenticated
  using (
    organization_id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  );

drop policy if exists boards_select_by_membership on public.boards;
create policy boards_select_by_membership on public.boards
  for select to authenticated
  using (
    organization_id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  );

drop policy if exists posts_select_by_membership on public.posts;
create policy posts_select_by_membership on public.posts
  for select to authenticated
  using (
    organization_id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  );

drop policy if exists posts_insert_by_membership on public.posts;
create policy posts_insert_by_membership on public.posts
  for insert to authenticated
  with check (
    organization_id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  );

drop policy if exists posts_update_by_membership on public.posts;
create policy posts_update_by_membership on public.posts
  for update to authenticated
  using (
    organization_id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  )
  with check (
    organization_id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  );

drop policy if exists comments_select_by_membership on public.comments;
create policy comments_select_by_membership on public.comments
  for select to authenticated
  using (
    organization_id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  );

drop policy if exists comments_insert_by_membership on public.comments;
create policy comments_insert_by_membership on public.comments
  for insert to authenticated
  with check (
    organization_id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  );

drop policy if exists votes_select_by_membership on public.votes;
create policy votes_select_by_membership on public.votes
  for select to authenticated
  using (
    organization_id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  );

drop policy if exists votes_insert_by_membership on public.votes;
create policy votes_insert_by_membership on public.votes
  for insert to authenticated
  with check (
    organization_id in (
      select organization_id from public.organization_members om
      where om.user_id = auth.uid()
    )
  );

