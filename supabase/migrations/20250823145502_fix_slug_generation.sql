-- Replace gen_random_bytes usage with gen_random_uuid for slug generation
-- to avoid missing function errors in some environments.

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_org_id uuid := gen_random_uuid();
  v_slug text := 'org_' || substring(replace(gen_random_uuid()::text, '-', ''), 1, 8);
  v_name text := coalesce(split_part(new.email, '@', 1), 'My Organization');
begin
  raise notice 'handle_new_user: creating bootstrap for %', new.id;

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


