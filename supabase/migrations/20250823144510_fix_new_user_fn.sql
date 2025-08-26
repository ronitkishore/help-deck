-- Ensure new-user bootstrap can write despite RLS by owning function with a role that bypasses RLS
-- and add minimal diagnostics for troubleshooting.

-- Make sure the function exists before altering
do $$ begin
  perform 1 from pg_proc where proname = 'handle_new_user' and pg_catalog.pg_function_is_visible(oid);
  if found then
    execute 'alter function public.handle_new_user() owner to postgres';
  end if;
end $$;

-- Optional: lightweight notice to logs on user creation (can be removed later)
-- This replaces the function body to add a NOTICE without changing logic
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_org_id uuid := gen_random_uuid();
  v_slug text := 'org_' || left(encode(gen_random_bytes(8), 'hex'), 8);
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


