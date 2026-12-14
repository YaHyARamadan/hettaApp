-- =============================================================================
-- Hetta sandbox seed
-- =============================================================================
-- Test data for a SANDBOX copy of the database. Never run this on production:
-- it creates accounts with a password that is published in the docs.
--
-- Run it once, after every file in supabase/migrations, as the database owner
-- (the Supabase SQL editor, or `supabase db push --include-seed`). Running it
-- again is safe: accounts that already exist are left alone.
--
-- Every account below signs in with the password:  Hetta-Test-2026
-- =============================================================================

do $$
declare
  test_password constant text := 'Hetta-Test-2026';
  smash_burger constant uuid := '5b0e7c2a-1f43-4d8e-9a61-3c2f8b7d0a11';
  account record;
  uid uuid;
begin
  -- Guard: refuse to seed a database that already has real customers.
  if exists (
    select 1 from auth.users u where u.email not like '%@hetta.test'
  ) then
    raise exception
      'seed.sql is for an empty sandbox: this database already has non-test accounts';
  end if;

  for account in
    select * from (values
      ('admin@hetta.test',    'Sandbox Admin',    '+201000000001', 'admin'),
      ('manager@hetta.test',  'Sandbox Manager',  '+201000000002', 'manager'),
      ('support@hetta.test',  'Sandbox Support',  '+201000000003', 'support'),
      ('rider@hetta.test',    'Sandbox Rider',    '+201000000004', 'rider'),
      ('merchant@hetta.test', 'Sandbox Merchant', '+201000000005', 'merchant'),
      ('customer@hetta.test', 'Sandbox Customer', '+201000000006', 'customer')
    ) as t(email, full_name, phone, role)
  loop
    if not exists (select 1 from auth.users u where u.email = account.email) then
      perform public.create_account(
        account.email, test_password, account.full_name, account.phone, account.role
      );
    end if;
  end loop;

  -- The owner admin (super admin): the only account that can change roles.
  update public.profiles p set is_super_admin = true
  from auth.users u
  where u.id = p.id and u.email = 'admin@hetta.test'
    and not exists (select 1 from public.profiles s where s.is_super_admin);

  -- The merchant owns the "Smash Burger Station" restaurant (migration 0038).
  select u.id into uid from auth.users u where u.email = 'merchant@hetta.test';
  insert into public.store_members (store_id, user_id, role)
  values (smash_burger, uid, 'owner')
  on conflict do nothing;

  -- The customer has a default address in Alexandria.
  select u.id into uid from auth.users u where u.email = 'customer@hetta.test';
  if not exists (select 1 from public.addresses a where a.user_id = uid) then
    insert into public.addresses (user_id, type, label, street, city, is_default, lat, lng)
    values (uid, 'home', 'Home', '14 Port Said St, Sporting', 'Alexandria', true,
            31.2156, 29.9553);
  end if;

  -- The sandbox never sends push notifications: keep the Edge Function URL empty,
  -- so the notifications trigger never calls anything outside this project.
  update public.app_settings set push_url = null;
end;
$$;

-- One pending order from the customer, so the rider and merchant have work
-- to try right away. Placed through the real place_order RPC, as the customer.
do $$
declare
  customer uuid;
  home uuid;
begin
  select u.id into customer from auth.users u where u.email = 'customer@hetta.test';
  if exists (select 1 from public.orders o where o.user_id = customer) then
    return;
  end if;
  select a.id into home from public.addresses a where a.user_id = customer limit 1;

  perform set_config('request.jwt.claim.sub', customer::text, true);
  perform public.place_order(
    '[{"product_id": "sbs-classic", "quantity": 2}]'::jsonb, home, 'cash', null
  );
  perform set_config('request.jwt.claim.sub', '', true);
end;
$$;
