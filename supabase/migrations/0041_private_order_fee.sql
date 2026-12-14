-- A private order costs more to deliver than a plain one, the way couriers
-- price "buy it for me" trips (Mrsool lets them bid within a range set by
-- the distance): the rider shops, waits at the counter and pays up front.
-- The customer pays the distance fee plus an extra of
-- private_extra_percent of the base fee (at least private_extra_min), and
-- the extra is added to the rider's fee, so most of it reaches the rider.
-- Plus members still get the distance part free, not the extra.
-- The rider can still ask for more before taking it (offer_price).

alter table public.app_settings
  add column if not exists private_extra_percent int not null default 30,
  add column if not exists private_extra_min_piasters int not null default 1000;
alter table public.app_settings drop constraint if exists app_settings_private_extra_check;
alter table public.app_settings add constraint app_settings_private_extra_check
  check (private_extra_percent between 0 and 200
         and private_extra_min_piasters between 0 and 100000);

-- The extra on a private order's delivery, rounded to 50 piasters.
create or replace function public.private_extra(base_fee int)
returns int language sql stable security definer set search_path = '' as $$
  select greatest(
    coalesce(s.private_extra_min_piasters, 0),
    (round(coalesce(base_fee, 0) * coalesce(s.private_extra_percent, 0) / 100.0 / 50.0) * 50)::int)
  from public.app_settings s limit 1;
$$;
revoke all on function public.private_extra(int) from public, anon, authenticated;

-- What a private order's delivery costs, before placing it: the same shape
-- as quote_delivery.
create or replace function public.quote_private_delivery(
  address_id uuid,
  pickup_lat double precision default null,
  pickup_lng double precision default null
) returns table (km double precision, fee_piasters int, full_fee_piasters int,
                 is_free boolean, adjust_percent int)
language plpgsql stable security definer set search_path = '' as $$
declare
  cfg public.app_settings;
  member boolean;
  parts record;
  extra int;
begin
  if not exists (select 1 from public.addresses a
                 where a.id = quote_private_delivery.address_id and a.user_id = auth.uid()) then
    raise exception 'unknown address';
  end if;
  select * into cfg from public.app_settings limit 1;
  select coalesce(p.is_plus, false) into member from public.profiles p where p.id = auth.uid();
  select * into parts from public.delivery_parts(
    null, quote_private_delivery.pickup_lat, quote_private_delivery.pickup_lng,
    quote_private_delivery.address_id);
  extra := public.private_extra(parts.base_fee);
  km := parts.km;
  full_fee_piasters := parts.fee + extra;
  is_free := false;
  fee_piasters := (case when coalesce(member, false) then 0 else parts.fee end) + extra;
  adjust_percent := cfg.delivery_adjust_percent;
  return next;
end;
$$;
revoke all on function public.quote_private_delivery(uuid, double precision, double precision) from public, anon;
grant execute on function public.quote_private_delivery(uuid, double precision, double precision) to authenticated;

-- A new pickup or address before a rider takes it prices it again; a
-- private order keeps its extra.
create or replace function public.price_order_delivery() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  parts record;
  extra int := 0;
  member boolean := false;
  new_fee int;
begin
  if tg_op = 'INSERT' or new.rider_id is not null then return new; end if;
  select * into parts from public.delivery_parts(new.store_id, new.pickup_lat, new.pickup_lng, new.address_id);
  if new.request_kind is not null then
    extra := public.private_extra(parts.base_fee);
    select coalesce(p.is_plus, false) into member from public.profiles p where p.id = new.user_id;
  end if;
  new.distance_km := parts.km;
  new.rider_fee_piasters := parts.base_fee + extra;
  new_fee := (case when member then 0 else parts.fee end) + extra;
  if coalesce(new.delivery_fee_piasters, 0) > 0 and new_fee <> new.delivery_fee_piasters then
    new.total_piasters := greatest(new.total_piasters - new.delivery_fee_piasters + new_fee, 0);
    new.delivery_fee_piasters := new_fee;
  end if;
  return new;
end;
$$;

-- Placing a private order: as in 0039, with the extra.
create or replace function public.place_custom_order(
  description text,
  kind text,
  address_id uuid,
  payment_method_id text,
  pickup_lat double precision default null,
  pickup_lng double precision default null,
  pickup_label text default null
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  wanted text := trim(coalesce(place_custom_order.description, ''));
  addr public.addresses%rowtype;
  method_type text;
  cfg public.app_settings;
  member boolean;
  parts record;
  fee int;
  extra int;
  has_pickup boolean := place_custom_order.pickup_lat is not null and place_custom_order.pickup_lng is not null;
  new_id bigint;
begin
  if uid is null then raise exception 'not signed in'; end if;
  if length(wanted) < 3 then raise exception 'describe the order'; end if;
  if coalesce(place_custom_order.kind, '') not in ('restaurant', 'market', 'parcel', 'other') then
    raise exception 'invalid kind';
  end if;
  select * into addr from public.addresses a
  where a.id = place_custom_order.address_id and a.user_id = uid;
  if addr.id is null then raise exception 'unknown address'; end if;
  select m.type into method_type from public.payment_methods m
  where m.id = place_custom_order.payment_method_id and m.active;
  if method_type is null then raise exception 'unknown payment method'; end if;
  -- The rider pays the shop up front and collects it all at the door.
  if method_type <> 'cash' then raise exception 'private orders are cash only'; end if;

  select * into cfg from public.app_settings limit 1;
  select coalesce(p.is_plus, false) into member from public.profiles p where p.id = uid;
  select * into parts from public.delivery_parts(
    null,
    case when has_pickup then place_custom_order.pickup_lat end,
    case when has_pickup then place_custom_order.pickup_lng end,
    addr.id);
  -- The rider buys the items and waits at the shop: the trip costs more
  -- than a plain delivery, and the extra goes to the rider's share.
  extra := public.private_extra(parts.base_fee);
  fee := (case when member then 0 else parts.fee end) + extra;

  insert into public.orders (
    user_id, status, address_id, address_text, payment_method,
    subtotal_piasters, delivery_fee_piasters, discount_piasters, total_piasters, eta_minutes,
    pickup_lat, pickup_lng, pickup_label, payment_status,
    distance_km, rider_fee_piasters, request_kind, request_text
  ) values (
    uid, 'preparing', addr.id, addr.street || ', ' || addr.city, method_type,
    0, fee, 0, fee, cfg.eta_minutes,
    case when has_pickup then place_custom_order.pickup_lat end,
    case when has_pickup then place_custom_order.pickup_lng end,
    case when has_pickup then left(coalesce(place_custom_order.pickup_label, ''), 200) else '' end,
    case when method_type in ('instapay', 'vodafone_cash') then 'awaiting_verification' else 'unpaid' end,
    parts.km, parts.base_fee + extra, place_custom_order.kind, left(wanted, 1000)
  ) returning id into new_id;

  insert into public.order_items (order_id, name, quantity, unit_price_piasters, note)
  values (new_id, left(wanted, 200), 1, 0, left(wanted, 1000));

  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (uid, 'order', new_id, 'Order placed', 'تم استلام طلبك',
          'A rider will take order #' || new_id || ' soon.',
          'طيار هياخد طلبك رقم #' || new_id || ' قريب.');
  return new_id;
end;
$$;
revoke all on function public.place_custom_order(text, text, uuid, text, double precision, double precision, text) from public, anon;
grant execute on function public.place_custom_order(text, text, uuid, text, double precision, double precision, text) to authenticated;
