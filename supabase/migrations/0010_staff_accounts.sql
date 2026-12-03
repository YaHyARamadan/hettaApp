-- Admins open accounts for their staff (riders or other admins) from the app,
-- and see how each rider is doing.

-- Creates a confirmed email account with a role. Runs as the table owner so
-- it can write auth.users; it checks that the caller is an admin first.
create or replace function public.admin_create_staff(
  email text,
  password text,
  full_name text,
  phone text,
  new_role text default 'rider'
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := gen_random_uuid();
  clean_email text := lower(trim(admin_create_staff.email));
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if new_role not in ('admin', 'rider') then raise exception 'invalid role'; end if;
  if clean_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'invalid email'; end if;
  if length(coalesce(admin_create_staff.password, '')) < 6 then
    raise exception 'password too short';
  end if;
  if exists (select 1 from auth.users u where lower(u.email) = clean_email) then
    raise exception 'email already registered';
  end if;

  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change_token_new, email_change
  ) values (
    '00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated',
    clean_email, extensions.crypt(admin_create_staff.password, extensions.gen_salt('bf')),
    now(), '{"provider":"email","providers":["email"]}'::jsonb,
    jsonb_build_object('full_name', trim(admin_create_staff.full_name)),
    now(), now(), '', '', '', ''
  );
  insert into auth.identities (
    id, user_id, provider_id, provider, identity_data, last_sign_in_at, created_at, updated_at
  ) values (
    gen_random_uuid(), uid, uid::text, 'email',
    jsonb_build_object('sub', uid::text, 'email', clean_email, 'email_verified', true),
    now(), now(), now()
  );
  -- The sign-up trigger made the profile; fill in the rest.
  update public.profiles
  set role = new_role,
      phone = trim(coalesce(admin_create_staff.phone, '')),
      full_name = trim(admin_create_staff.full_name)
  where id = uid;
  return uid;
end;
$$;
revoke all on function public.admin_create_staff(text, text, text, text, text) from public, anon;
grant execute on function public.admin_create_staff(text, text, text, text, text) to authenticated;

-- The team with each rider's work: deliveries in progress and delivered today.
drop function if exists public.admin_team();
create or replace function public.admin_team()
returns table (
  id uuid, email text, full_name text, phone text, role text,
  active_orders int, delivered_today int
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  return query
    select p.id, u.email::text, p.full_name, p.phone, p.role,
      (select count(*)::int from public.orders o
         where o.rider_id = p.id and o.status in ('pending', 'preparing', 'onTheWay')),
      (select count(*)::int from public.orders o
         where o.rider_id = p.id and o.status = 'delivered'
           and o.delivered_at >= date_trunc('day', now()))
    from public.profiles p join auth.users u on u.id = p.id
    where p.role <> 'customer'
    order by p.role desc, p.full_name;
end;
$$;
revoke all on function public.admin_team() from public, anon;
grant execute on function public.admin_team() to authenticated;
