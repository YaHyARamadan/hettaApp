-- Merchants (multi-vendor), modelled on how Talabat / Glovo partner portals
-- work: a partner place becomes a store with its own team. The store's owner
-- (and staff the owner adds) manage the store profile, hours, products,
-- prices, offers and promo codes, and accept or reject incoming orders.
-- Everything is enforced here with RLS and security-definer functions; the
-- app only shows what the server allows.

-- ───────────── Stores
alter table public.partner_places
  add column if not exists description_en text not null default '',
  add column if not exists description_ar text not null default '',
  add column if not exists logo_url text not null default '',
  add column if not exists opens_at time,
  add column if not exists closes_at time,
  add column if not exists accepts_orders boolean not null default true;

alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check
  check (role in ('customer', 'admin', 'rider', 'support', 'merchant'));

create table if not exists public.store_members (
  store_id uuid not null references public.partner_places (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null default 'staff' check (role in ('owner', 'staff')),
  created_at timestamptz not null default now(),
  primary key (store_id, user_id)
);
alter table public.store_members enable row level security;

create or replace function public.is_store_member(store uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.store_members m
                 where m.store_id = is_store_member.store and m.user_id = auth.uid());
$$;
create or replace function public.is_store_owner(store uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.store_members m
                 where m.store_id = is_store_owner.store and m.user_id = auth.uid()
                   and m.role = 'owner');
$$;
grant execute on function public.is_store_member(uuid) to authenticated;
grant execute on function public.is_store_owner(uuid) to authenticated;

create policy "members see their store team" on public.store_members
  for select to authenticated using (public.is_store_member(store_id) or public.is_admin());

create policy "owners edit their store" on public.partner_places
  for update to authenticated using (public.is_store_owner(id)) with check (public.is_store_owner(id));
create policy "members see their store" on public.partner_places
  for select to authenticated using (public.is_store_member(id));

-- ───────────── Store products and offers
alter table public.products
  add column if not exists store_id uuid references public.partner_places (id) on delete cascade;
create index if not exists products_store on public.products (store_id);
create policy "store members write products" on public.products
  for all to authenticated
  using (store_id is not null and public.is_store_member(store_id))
  with check (store_id is not null and public.is_store_member(store_id));

alter table public.offers
  add column if not exists store_id uuid references public.partner_places (id) on delete cascade;
create policy "store members write offers" on public.offers
  for all to authenticated
  using (store_id is not null and public.is_store_member(store_id))
  with check (store_id is not null and public.is_store_member(store_id));
create policy "store members read their offers" on public.offers
  for select to authenticated using (store_id is not null and public.is_store_member(store_id));

-- ───────────── Promo codes: on the order or on the delivery, platform-wide or per store
alter table public.promo_codes
  add column if not exists kind text not null default 'order' check (kind in ('order', 'delivery')),
  add column if not exists store_id uuid references public.partner_places (id) on delete cascade,
  add column if not exists expires_at timestamptz,
  add column if not exists max_uses int check (max_uses > 0),
  add column if not exists used int not null default 0;
alter table public.promo_codes enable row level security;
create policy "admin manages promo codes" on public.promo_codes
  for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "owners manage store promo codes" on public.promo_codes
  for all to authenticated
  using (store_id is not null and public.is_store_owner(store_id))
  with check (store_id is not null and public.is_store_owner(store_id) and kind = 'order');

-- A usable code: active, not expired, not used up.
create or replace function public.valid_promo(code text)
returns public.promo_codes language sql stable security definer set search_path = '' as $$
  select * from public.promo_codes p
  where p.code = upper(trim(valid_promo.code)) and p.active
    and (p.expires_at is null or p.expires_at > now())
    and (p.max_uses is null or p.used < p.max_uses)
  limit 1;
$$;
revoke all on function public.valid_promo(text) from public, anon, authenticated;

-- What the cart shows: percent and where it applies.
drop function if exists public.promo_percent(text);
create function public.promo_percent(code text) returns int
language sql security definer set search_path = '' stable as $$
  select (public.valid_promo(promo_percent.code)).percent_off;
$$;
revoke all on function public.promo_percent(text) from public, anon;
grant execute on function public.promo_percent(text) to authenticated;

-- ───────────── Orders know their store
alter table public.orders
  add column if not exists store_id uuid references public.partner_places (id) on delete set null;

create or replace function public.place_order(
  items jsonb,
  address_id uuid,
  payment_method_id text,
  promo_code text default null
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  new_order_id bigint;
  item jsonb;
  p public.products;
  size_row public.product_options;
  unit_price int;
  addon_names text;
  addon_total int;
  subtotal int := 0;
  store_subtotal int := 0;
  fee int;
  discount int := 0;
  promo public.promo_codes;
  qty int;
  addr public.addresses;
  method_type text;
  cfg public.app_settings;
  member boolean;
  order_store uuid;
  stores int;
begin
  if uid is null then raise exception 'not signed in'; end if;
  if jsonb_typeof(items) <> 'array' or jsonb_array_length(items) = 0 then
    raise exception 'empty order';
  end if;
  if jsonb_array_length(items) > 50 then raise exception 'too many items'; end if;

  -- One order comes from one store (or from Hetta's own catalog).
  select count(distinct coalesce(pr.store_id::text, 'hetta')), max(pr.store_id::text)::uuid
  into stores, order_store
  from public.products pr
  where pr.id in (select x ->> 'product_id' from jsonb_array_elements(items) x);
  if stores > 1 then raise exception 'one store per order'; end if;
  if order_store is not null and not exists (
    select 1 from public.partner_places s where s.id = order_store and s.active and s.accepts_orders
  ) then
    raise exception 'store closed';
  end if;

  select * into cfg from public.app_settings limit 1;
  select coalesce(is_plus, false) into member from public.profiles where id = uid;

  select * into addr from public.addresses a
  where a.id = place_order.address_id and a.user_id = uid;
  if not found then raise exception 'unknown address'; end if;

  select type into method_type from public.payment_methods
  where id = place_order.payment_method_id and active;
  if method_type is null then raise exception 'unknown payment method'; end if;

  insert into public.orders (
    user_id, status, store_id, address_id, address_text, payment_method,
    subtotal_piasters, delivery_fee_piasters, total_piasters, eta_minutes
  ) values (
    uid, case when order_store is null then 'preparing' else 'pending' end, order_store,
    addr.id, addr.street || ', ' || addr.city, method_type, 0, 0, 0, cfg.eta_minutes
  ) returning id into new_order_id;

  for item in select * from jsonb_array_elements(items) loop
    qty := (item ->> 'quantity')::int;
    if qty is null or qty < 1 or qty > 99 then raise exception 'invalid quantity'; end if;

    select * into p from public.products where id = item ->> 'product_id';
    if not found then raise exception 'unknown product %', item ->> 'product_id'; end if;

    unit_price := p.price_piasters;
    size_row := null;
    if item ? 'size_id' and item ->> 'size_id' is not null then
      select * into size_row from public.product_options
      where id = item ->> 'size_id' and product_id = p.id and kind = 'size';
      if not found then raise exception 'unknown size'; end if;
      unit_price := unit_price + size_row.price_delta_piasters;
    end if;

    select coalesce(string_agg(o.name_en, ', '), ''), coalesce(sum(o.price_delta_piasters), 0)
    into addon_names, addon_total
    from public.product_options o
    where o.product_id = p.id and o.kind = 'addon'
      and o.id in (select jsonb_array_elements_text(coalesce(item -> 'addon_ids', '[]'::jsonb)));
    unit_price := unit_price + addon_total;

    insert into public.order_items (
      order_id, product_id, name, image_url, size_name, add_on_names, quantity, unit_price_piasters
    ) values (
      new_order_id, p.id, p.name_en, p.image_url, coalesce(size_row.name_en, ''),
      addon_names, qty, unit_price
    );
    subtotal := subtotal + unit_price * qty;
  end loop;

  fee := case when member or subtotal >= cfg.free_delivery_from_piasters then 0
              else cfg.delivery_fee_piasters end;

  if promo_code is not null then
    promo := public.valid_promo(promo_code);
    if promo.code is not null and (promo.store_id is null or promo.store_id = order_store) then
      discount := case promo.kind
        when 'delivery' then fee * promo.percent_off / 100
        else subtotal * promo.percent_off / 100 end;
      update public.promo_codes set used = used + 1 where code = promo.code;
    end if;
  end if;

  update public.orders
  set subtotal_piasters = subtotal, delivery_fee_piasters = fee,
      discount_piasters = discount, total_piasters = subtotal + fee - discount
  where id = new_order_id;

  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  values (uid, 'order', 'Order placed', 'تم استلام طلبك',
          'We are preparing order #' || new_order_id || '.',
          'بنجهز طلبك رقم #' || new_order_id || '.');
  return new_order_id;
end;
$$;

-- "Order anything" accepts a delivery promo code against the rider's fee.
drop function if exists public.accept_request_offer(bigint);
create or replace function public.accept_request_offer(offer_id bigint, promo_code text default null)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  o public.request_offers%rowtype;
  r public.custom_requests%rowtype;
  rider public.profiles%rowtype;
  addr public.addresses%rowtype;
  promo public.promo_codes;
  discount int := 0;
  new_order bigint;
begin
  select * into o from public.request_offers where id = accept_request_offer.offer_id;
  select * into r from public.custom_requests where id = o.request_id;
  if r.id is null or r.user_id <> auth.uid() or r.status <> 'open' or o.status <> 'pending' then
    raise exception 'not allowed';
  end if;
  select * into rider from public.profiles where id = o.rider_id;
  select * into addr from public.addresses where id = r.address_id;

  if promo_code is not null then
    promo := public.valid_promo(promo_code);
    if promo.code is not null and promo.kind = 'delivery' and promo.store_id is null then
      discount := o.delivery_piasters * promo.percent_off / 100;
      update public.promo_codes set used = used + 1 where code = promo.code;
    end if;
  end if;

  insert into public.orders (
    user_id, status, address_id, address_text, payment_method,
    subtotal_piasters, delivery_fee_piasters, discount_piasters, total_piasters,
    rider_id, rider_name, rider_phone, rider_image_url, pickup_lat, pickup_lng, pickup_label
  ) values (
    auth.uid(), 'preparing', r.address_id, coalesce(addr.street || ', ' || addr.city, ''), 'cash',
    o.items_piasters, o.delivery_piasters, discount,
    o.items_piasters + o.delivery_piasters - discount,
    o.rider_id, nullif(rider.full_name, ''), nullif(rider.phone, ''), nullif(rider.avatar_url, ''),
    r.pickup_lat, r.pickup_lng, r.pickup_label
  ) returning id into new_order;

  insert into public.order_items (order_id, name, quantity, unit_price_piasters)
  values (new_order, left(r.description, 200), 1, o.items_piasters);
  update public.request_offers set status = case when id = o.id then 'accepted' else 'rejected' end
  where request_id = r.id;
  update public.custom_requests set status = 'accepted', order_id = new_order where id = r.id;
  return new_order;
end;
$$;
revoke all on function public.accept_request_offer(bigint, text) from public, anon;
grant execute on function public.accept_request_offer(bigint, text) to authenticated;

-- ───────────── Store accounts
-- Shared by the admin and store owners: a confirmed email account.
create or replace function public.create_account(
  email text, password text, full_name text, phone text, new_role text
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := gen_random_uuid();
  clean_email text := lower(trim(create_account.email));
begin
  if clean_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'invalid email'; end if;
  if length(coalesce(create_account.password, '')) < 6 then raise exception 'password too short'; end if;
  if exists (select 1 from auth.users u where lower(u.email) = clean_email) then
    raise exception 'email already registered';
  end if;
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change_token_new, email_change
  ) values (
    '00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated',
    clean_email, extensions.crypt(create_account.password, extensions.gen_salt('bf')),
    now(), '{"provider":"email","providers":["email"]}'::jsonb,
    jsonb_build_object('full_name', trim(create_account.full_name)), now(), now(), '', '', '', ''
  );
  insert into auth.identities (id, user_id, provider_id, provider, identity_data, last_sign_in_at, created_at, updated_at)
  values (gen_random_uuid(), uid, uid::text, 'email',
          jsonb_build_object('sub', uid::text, 'email', clean_email, 'email_verified', true),
          now(), now(), now());
  update public.profiles
  set role = new_role, phone = trim(coalesce(create_account.phone, '')),
      full_name = trim(create_account.full_name)
  where id = uid;
  return uid;
end;
$$;
revoke all on function public.create_account(text, text, text, text, text) from public, anon, authenticated;

-- The admin opens a store owner's account for a partner place.
create or replace function public.admin_create_store_owner(
  store uuid, email text, password text, full_name text, phone text
) returns uuid language plpgsql security definer set search_path = '' as $$
declare uid uuid;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  uid := public.create_account(email, password, full_name, phone, 'merchant');
  insert into public.store_members (store_id, user_id, role) values (store, uid, 'owner');
  return uid;
end;
$$;
revoke all on function public.admin_create_store_owner(uuid, text, text, text, text) from public, anon;
grant execute on function public.admin_create_store_owner(uuid, text, text, text, text) to authenticated;

-- A store owner adds staff to their store.
create or replace function public.owner_add_staff(
  store uuid, email text, password text, full_name text, phone text
) returns uuid language plpgsql security definer set search_path = '' as $$
declare uid uuid;
begin
  if not public.is_store_owner(store) then raise exception 'not allowed'; end if;
  uid := public.create_account(email, password, full_name, phone, 'merchant');
  insert into public.store_members (store_id, user_id, role) values (store, uid, 'staff');
  return uid;
end;
$$;
revoke all on function public.owner_add_staff(uuid, text, text, text, text) from public, anon;
grant execute on function public.owner_add_staff(uuid, text, text, text, text) to authenticated;

create or replace function public.owner_remove_staff(store uuid, member uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_store_owner(store) or member = auth.uid() then raise exception 'not allowed'; end if;
  delete from public.store_members where store_id = store and user_id = member and role = 'staff';
end;
$$;
revoke all on function public.owner_remove_staff(uuid, uuid) from public, anon;
grant execute on function public.owner_remove_staff(uuid, uuid) to authenticated;

-- The stores I work at.
create or replace function public.my_stores()
returns table (id uuid, name_en text, name_ar text, member_role text)
language sql stable security definer set search_path = '' as $$
  select s.id, s.name_en, s.name_ar, m.role
  from public.store_members m join public.partner_places s on s.id = m.store_id
  where m.user_id = auth.uid()
  order by s.name_en;
$$;
grant execute on function public.my_stores() to authenticated;

create or replace function public.store_team(store uuid)
returns table (user_id uuid, email text, full_name text, phone text, member_role text)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not (public.is_store_member(store) or public.is_admin()) then raise exception 'not allowed'; end if;
  return query
    select p.id, u.email::text, p.full_name, p.phone, m.role
    from public.store_members m
    join public.profiles p on p.id = m.user_id
    join auth.users u on u.id = m.user_id
    where m.store_id = store
    order by m.role, p.full_name;
end;
$$;
revoke all on function public.store_team(uuid) from public, anon;
grant execute on function public.store_team(uuid) to authenticated;

-- Incoming orders of a store, with what to prepare.
create or replace function public.store_orders(store uuid)
returns table (id bigint, status text, created_at timestamptz, total_piasters int,
               customer_name text, items text, rider_name text)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not (public.is_store_member(store) or public.is_admin()) then raise exception 'not allowed'; end if;
  return query
    select o.id, o.status, o.created_at, o.total_piasters, coalesce(p.full_name, ''),
           coalesce((select string_agg(i.quantity || '× ' || i.name, ', ') from public.order_items i
                     where i.order_id = o.id), ''),
           coalesce(o.rider_name, '')
    from public.orders o left join public.profiles p on p.id = o.user_id
    where o.store_id = store
    order by o.created_at desc limit 200;
end;
$$;
revoke all on function public.store_orders(uuid) from public, anon;
grant execute on function public.store_orders(uuid) to authenticated;

-- The store accepts (preparing) or rejects (cancelled) a new order.
create or replace function public.store_answer_order(order_id bigint, accept boolean)
returns void language plpgsql security definer set search_path = '' as $$
declare o public.orders%rowtype;
begin
  select * into o from public.orders where id = store_answer_order.order_id;
  if o.store_id is null or not public.is_store_member(o.store_id) or o.status <> 'pending' then
    raise exception 'not allowed';
  end if;
  update public.orders set status = case when accept then 'preparing' else 'cancelled' end
  where id = o.id;
  perform public.notify_order(o.user_id, o.id, case when accept then 'preparing' else 'cancelled' end);
end;
$$;
revoke all on function public.store_answer_order(bigint, boolean) from public, anon;
grant execute on function public.store_answer_order(bigint, boolean) to authenticated;

-- What the cart needs to preview a code: its percent and where it applies.
create or replace function public.promo_info(code text) returns jsonb
language sql stable security definer set search_path = '' as $$
  select case when p.code is null then null
    else jsonb_build_object('percent', p.percent_off, 'kind', p.kind, 'store_id', p.store_id) end
  from public.valid_promo(promo_info.code) p;
$$;
revoke all on function public.promo_info(text) from public, anon;
grant execute on function public.promo_info(text) to authenticated;
