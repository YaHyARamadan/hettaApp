-- Customer service, partner places and "order anything" requests.
--
-- Model (after Mrsool and Glovo "Anything"): the customer describes what
-- they want and where to buy it (a partner place or any point on the map),
-- riders send price offers (items + delivery), the customer accepts one and
-- it becomes a normal order with that rider. Partner places are shops the
-- business has an agreement with; admins add them with their location.

-- ───────────── Support role
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check
  check (role in ('customer', 'admin', 'rider', 'support'));

create or replace function public.is_staff_support() returns boolean
language sql stable security definer set search_path = '' as $$
  select public.my_role() in ('admin', 'support');
$$;
grant execute on function public.is_staff_support() to authenticated;

create or replace function public.admin_set_role(email text, new_role text)
returns void language plpgsql security definer set search_path = '' as $$
declare target uuid;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if new_role not in ('customer', 'admin', 'rider', 'support') then raise exception 'invalid role'; end if;
  select u.id into target from auth.users u where lower(u.email) = lower(admin_set_role.email);
  if target is null then raise exception 'no account with this email'; end if;
  if target = auth.uid() and new_role <> 'admin' then
    raise exception 'you cannot remove your own admin role';
  end if;
  update public.profiles set role = new_role where id = target;
end;
$$;

create or replace function public.admin_create_staff(
  email text, password text, full_name text, phone text, new_role text default 'rider'
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := gen_random_uuid();
  clean_email text := lower(trim(admin_create_staff.email));
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if new_role not in ('admin', 'rider', 'support') then raise exception 'invalid role'; end if;
  if clean_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'invalid email'; end if;
  if length(coalesce(admin_create_staff.password, '')) < 6 then raise exception 'password too short'; end if;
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
  update public.profiles
  set role = new_role, phone = trim(coalesce(admin_create_staff.phone, '')),
      full_name = trim(admin_create_staff.full_name)
  where id = uid;
  return uid;
end;
$$;

-- ───────────── Reports (support tickets)
create table if not exists public.support_tickets (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  order_id bigint references public.orders (id) on delete set null,
  subject text not null check (length(trim(subject)) between 1 and 120),
  status text not null default 'open' check (status in ('open', 'in_progress', 'resolved')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.ticket_messages (
  id bigint generated always as identity primary key,
  ticket_id bigint not null references public.support_tickets (id) on delete cascade,
  sender_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  from_staff boolean not null default false,
  body text not null check (length(trim(body)) between 1 and 2000),
  created_at timestamptz not null default now()
);
alter table public.support_tickets enable row level security;
alter table public.ticket_messages enable row level security;

create policy "own or staff tickets" on public.support_tickets
  for select to authenticated using (user_id = auth.uid() or public.is_staff_support());
create policy "customers open tickets" on public.support_tickets
  for insert to authenticated with check (user_id = auth.uid());
create policy "staff update tickets" on public.support_tickets
  for update to authenticated using (public.is_staff_support()) with check (public.is_staff_support());

create policy "ticket members read" on public.ticket_messages
  for select to authenticated using (
    public.is_staff_support()
    or exists (select 1 from public.support_tickets t where t.id = ticket_id and t.user_id = auth.uid())
  );
create policy "ticket members write" on public.ticket_messages
  for insert to authenticated with check (
    sender_id = auth.uid()
    and from_staff = public.is_staff_support()
    and (public.is_staff_support()
         or exists (select 1 from public.support_tickets t where t.id = ticket_id and t.user_id = auth.uid()))
  );
alter publication supabase_realtime add table public.ticket_messages;

-- Tickets with who opened them, for staff and for the customer's own list.
create or replace function public.list_tickets()
returns table (id bigint, order_id bigint, subject text, status text, created_at timestamptz,
               updated_at timestamptz, customer_name text, customer_email text)
language sql stable security definer set search_path = '' as $$
  select t.id, t.order_id, t.subject, t.status, t.created_at, t.updated_at,
         coalesce(p.full_name, ''), coalesce(u.email::text, '')
  from public.support_tickets t
  left join public.profiles p on p.id = t.user_id
  left join auth.users u on u.id = t.user_id
  where t.user_id = auth.uid() or public.is_staff_support()
  order by (t.status = 'resolved'), t.updated_at desc
  limit 300;
$$;
revoke all on function public.list_tickets() from public, anon;
grant execute on function public.list_tickets() to authenticated;

create or replace function public.touch_ticket() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.support_tickets set updated_at = now(),
    status = case when new.from_staff and status = 'open' then 'in_progress' else status end
  where id = new.ticket_id;
  return new;
end;
$$;
drop trigger if exists ticket_messages_touch on public.ticket_messages;
create trigger ticket_messages_touch after insert on public.ticket_messages
  for each row execute function public.touch_ticket();

-- ───────────── Partner places
create table if not exists public.partner_places (
  id uuid primary key default gen_random_uuid(),
  category_id text references public.categories (id) on delete set null,
  name_en text not null,
  name_ar text not null,
  address text not null default '',
  lat double precision not null check (lat between -90 and 90),
  lng double precision not null check (lng between -180 and 180),
  phone text not null default '',
  email text not null default '',
  active boolean not null default true,
  created_at timestamptz not null default now()
);
alter table public.partner_places enable row level security;
create policy "active places are public" on public.partner_places
  for select using (active or public.is_admin());
create policy "admin writes places" on public.partner_places
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- ───────────── Order anything: requests and rider offers
create table if not exists public.custom_requests (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  description text not null check (length(trim(description)) between 3 and 1000),
  place_id uuid references public.partner_places (id) on delete set null,
  pickup_label text not null default '',
  pickup_lat double precision not null,
  pickup_lng double precision not null,
  address_id uuid references public.addresses (id) on delete set null,
  status text not null default 'open' check (status in ('open', 'accepted', 'cancelled')),
  order_id bigint references public.orders (id) on delete set null,
  created_at timestamptz not null default now()
);
create table if not exists public.request_offers (
  id bigint generated always as identity primary key,
  request_id bigint not null references public.custom_requests (id) on delete cascade,
  rider_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  items_piasters int not null check (items_piasters between 0 and 10000000),
  delivery_piasters int not null check (delivery_piasters between 0 and 1000000),
  note text not null default '',
  status text not null default 'pending' check (status in ('pending', 'accepted', 'rejected')),
  created_at timestamptz not null default now(),
  unique (request_id, rider_id)
);
alter table public.custom_requests enable row level security;
alter table public.request_offers enable row level security;

create policy "own requests" on public.custom_requests
  for select to authenticated using (
    user_id = auth.uid() or public.is_admin()
    or (public.my_role() = 'rider' and status = 'open')
  );
create policy "customers post requests" on public.custom_requests
  for insert to authenticated with check (user_id = auth.uid());
create policy "customers cancel requests" on public.custom_requests
  for update to authenticated using (user_id = auth.uid() and status = 'open')
  with check (user_id = auth.uid() and status in ('open', 'cancelled'));

create policy "offers visible to both sides" on public.request_offers
  for select to authenticated using (
    rider_id = auth.uid() or public.is_admin()
    or exists (select 1 from public.custom_requests r where r.id = request_id and r.user_id = auth.uid())
  );
create policy "riders make offers" on public.request_offers
  for insert to authenticated with check (
    rider_id = auth.uid() and public.my_role() = 'rider'
    and exists (select 1 from public.custom_requests r where r.id = request_id and r.status = 'open')
  );
create policy "riders change their offer" on public.request_offers
  for update to authenticated using (rider_id = auth.uid() and status = 'pending')
  with check (rider_id = auth.uid() and status = 'pending');

-- Riders see open requests with distance info and the customer's area.
create or replace function public.open_requests()
returns table (id bigint, description text, pickup_label text, pickup_lat double precision,
               pickup_lng double precision, drop_label text, drop_lat double precision,
               drop_lng double precision, created_at timestamptz, my_offer_piasters int, offers int)
language plpgsql stable security definer set search_path = '' as $$
begin
  if public.my_role() <> 'rider' then raise exception 'not allowed'; end if;
  return query
    select r.id, r.description, r.pickup_label, r.pickup_lat, r.pickup_lng,
           coalesce(a.street || ', ' || a.city, ''), a.lat, a.lng, r.created_at,
           (select o.items_piasters + o.delivery_piasters from public.request_offers o
             where o.request_id = r.id and o.rider_id = auth.uid()),
           (select count(*)::int from public.request_offers o where o.request_id = r.id)
    from public.custom_requests r
    left join public.addresses a on a.id = r.address_id
    where r.status = 'open'
    order by r.created_at desc limit 100;
end;
$$;
revoke all on function public.open_requests() from public, anon;
grant execute on function public.open_requests() to authenticated;

-- The customer accepts an offer: it becomes an order with that rider.
create or replace function public.accept_request_offer(offer_id bigint)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  o public.request_offers%rowtype;
  r public.custom_requests%rowtype;
  rider public.profiles%rowtype;
  addr public.addresses%rowtype;
  new_order bigint;
begin
  select * into o from public.request_offers where id = accept_request_offer.offer_id;
  select * into r from public.custom_requests where id = o.request_id;
  if r.id is null or r.user_id <> auth.uid() or r.status <> 'open' or o.status <> 'pending' then
    raise exception 'not allowed';
  end if;
  select * into rider from public.profiles where id = o.rider_id;
  select * into addr from public.addresses where id = r.address_id;

  insert into public.orders (
    user_id, status, address_id, address_text, payment_method,
    subtotal_piasters, delivery_fee_piasters, discount_piasters, total_piasters,
    rider_id, rider_name, rider_phone, rider_image_url,
    pickup_lat, pickup_lng, pickup_label
  ) values (
    auth.uid(), 'preparing', r.address_id,
    coalesce(addr.street || ', ' || addr.city, ''), 'cash',
    o.items_piasters, o.delivery_piasters, 0, o.items_piasters + o.delivery_piasters,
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
revoke all on function public.accept_request_offer(bigint) from public, anon;
grant execute on function public.accept_request_offer(bigint) to authenticated;

-- Team list includes support.
drop function if exists public.admin_team();
create or replace function public.admin_team()
returns table (
  id uuid, email text, full_name text, phone text, role text,
  active_orders int, delivered_today int, delivered_total int, extra_fees_piasters int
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
           and o.delivered_at >= date_trunc('day', now())),
      (select count(*)::int from public.orders o
         where o.rider_id = p.id and o.status = 'delivered'),
      (select coalesce(sum(o.extra_fee_piasters), 0)::int from public.orders o
         where o.rider_id = p.id and o.status = 'delivered' and o.extra_fee_status = 'accepted')
    from public.profiles p join auth.users u on u.id = p.id
    where p.role <> 'customer'
    order by p.role, p.full_name;
end;
$$;
revoke all on function public.admin_team() from public, anon;
grant execute on function public.admin_team() to authenticated;
