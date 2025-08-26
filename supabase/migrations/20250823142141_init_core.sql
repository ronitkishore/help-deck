-- Helpdeck initial schema (MVP core)
-- Regenerated with Supabase CLI timestamp

-- Extensions
create extension if not exists pgcrypto;
create extension if not exists pg_trgm;

-- Organizations
create table if not exists public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text unique,
  widget_site_key text unique,
  widget_jwt_secret text,
  created_at timestamptz not null default now()
);

-- Members (linked to auth.users via user_id)
create table if not exists public.organization_members (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','admin','developer','moderator','viewer')),
  created_at timestamptz not null default now(),
  unique (organization_id, user_id)
);

-- Boards
create table if not exists public.boards (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  name text not null,
  type text not null check (type in ('feedback','bug','feature_request','qna')),
  is_public boolean not null default true,
  created_at timestamptz not null default now()
);

-- External users (end users from host app)
create table if not exists public.external_users (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  external_user_id text not null,
  email text,
  name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  unique (organization_id, external_user_id)
);

-- Posts
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  board_id uuid not null references public.boards(id) on delete cascade,
  author_member_id uuid references public.organization_members(id) on delete set null,
  author_external_user_id uuid references public.external_users(id) on delete set null,
  title text not null,
  description text,
  type text not null default 'feedback',
  status text not null default 'open',
  priority int,
  is_private boolean not null default false,
  merged_into_post_id uuid references public.posts(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Comments
create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  post_id uuid not null references public.posts(id) on delete cascade,
  author_member_id uuid references public.organization_members(id) on delete set null,
  author_external_user_id uuid references public.external_users(id) on delete set null,
  body text not null,
  is_internal boolean not null default false,
  created_at timestamptz not null default now()
);

-- Votes
create table if not exists public.votes (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  post_id uuid not null references public.posts(id) on delete cascade,
  voter_member_id uuid references public.organization_members(id) on delete set null,
  voter_external_user_id uuid references public.external_users(id) on delete set null,
  created_at timestamptz not null default now(),
  unique (post_id, voter_member_id),
  unique (post_id, voter_external_user_id)
);

-- Tags
create table if not exists public.tags (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now(),
  unique (organization_id, name)
);

-- Post tags (m2m)
create table if not exists public.post_tags (
  post_id uuid not null references public.posts(id) on delete cascade,
  tag_id uuid not null references public.tags(id) on delete cascade,
  primary key (post_id, tag_id)
);

-- Indexes for search/filter performance
create index if not exists idx_posts_org_board_status on public.posts (organization_id, board_id, status);
create index if not exists idx_posts_org_created on public.posts (organization_id, created_at desc);
create index if not exists idx_posts_title_trgm on public.posts using gin (title gin_trgm_ops);
create index if not exists idx_posts_desc_trgm on public.posts using gin (description gin_trgm_ops);

-- RLS: enable and basic policies
alter table public.organizations enable row level security;
alter table public.organization_members enable row level security;
alter table public.boards enable row level security;
alter table public.external_users enable row level security;
alter table public.posts enable row level security;
alter table public.comments enable row level security;
alter table public.votes enable row level security;
alter table public.tags enable row level security;
alter table public.post_tags enable row level security;

-- Organizations policies (JWT org_id claims)
drop policy if exists orgs_select_members on public.organizations;
create policy orgs_select_members on public.organizations
  for select to authenticated
  using (id = ((auth.jwt() ->> 'org_id')::uuid));

drop policy if exists orgs_modify_members on public.organizations;
create policy orgs_modify_members on public.organizations
  for update to authenticated
  using (id = ((auth.jwt() ->> 'org_id')::uuid))
  with check (id = ((auth.jwt() ->> 'org_id')::uuid));

-- Organization members
drop policy if exists org_members_select on public.organization_members;
create policy org_members_select on public.organization_members
  for select to authenticated
  using (organization_id = ((auth.jwt() ->> 'org_id')::uuid));

-- Boards
drop policy if exists boards_select_public on public.boards;
create policy boards_select_public on public.boards
  for select to anon
  using (is_public = true);

drop policy if exists boards_select_members on public.boards;
create policy boards_select_members on public.boards
  for select to authenticated
  using (organization_id = ((auth.jwt() ->> 'org_id')::uuid));

-- Posts
drop policy if exists posts_select_public on public.posts;
create policy posts_select_public on public.posts
  for select to anon
  using (
    exists (
      select 1 from public.boards b
      where b.id = posts.board_id and b.is_public = true
    )
  );

drop policy if exists posts_select_members on public.posts;
create policy posts_select_members on public.posts
  for select to authenticated
  using (organization_id = ((auth.jwt() ->> 'org_id')::uuid));

-- Mutations
drop policy if exists posts_insert_members on public.posts;
create policy posts_insert_members on public.posts
  for insert to authenticated
  with check (organization_id = ((auth.jwt() ->> 'org_id')::uuid));

drop policy if exists posts_update_members on public.posts;
create policy posts_update_members on public.posts
  for update to authenticated
  using (organization_id = ((auth.jwt() ->> 'org_id')::uuid))
  with check (organization_id = ((auth.jwt() ->> 'org_id')::uuid));

-- Comments
drop policy if exists comments_select_public on public.comments;
create policy comments_select_public on public.comments
  for select to anon
  using (
    exists (
      select 1 from public.posts p
      join public.boards b on b.id = p.board_id
      where p.id = comments.post_id and b.is_public = true
    )
  );

drop policy if exists comments_select_members on public.comments;
create policy comments_select_members on public.comments
  for select to authenticated
  using (organization_id = ((auth.jwt() ->> 'org_id')::uuid));

drop policy if exists comments_insert_members on public.comments;
create policy comments_insert_members on public.comments
  for insert to authenticated
  with check (organization_id = ((auth.jwt() ->> 'org_id')::uuid));

-- Votes
drop policy if exists votes_select_public on public.votes;
create policy votes_select_public on public.votes
  for select to anon
  using (
    exists (
      select 1 from public.posts p
      join public.boards b on b.id = p.board_id
      where p.id = votes.post_id and b.is_public = true
    )
  );

drop policy if exists votes_select_members on public.votes;
create policy votes_select_members on public.votes
  for select to authenticated
  using (organization_id = ((auth.jwt() ->> 'org_id')::uuid));

drop policy if exists votes_insert_members on public.votes;
create policy votes_insert_members on public.votes
  for insert to authenticated
  with check (organization_id = ((auth.jwt() ->> 'org_id')::uuid));
-- See 20250823_000001_init_core.sql for full schema content.

