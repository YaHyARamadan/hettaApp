-- Delivery is priced by the company from the distance, never by the rider,
-- and the rider proves the pickup with a photo.
--
-- Pricing
--   fee = base + per km x road km, rounded to 50 piasters and kept between
--   the minimum and the maximum the admin sets in app_settings. Road km is
--   the straight-line distance times 1.3, a common city road factor.
--   * A new order (menu or private request) gets its fee from the pickup
--     point (the store, or the place the customer picked) to the door.
--   * A rider's offer on a private request gets the same company fee; the
--     rider only prices the items.
--   * If the real pickup point turns out farther, the rider asks for a
--     re-price from where they stand. The company fee is computed again and,
--     when it is higher, the customer approves it in the chat before it
--     applies (a 'distance' price change). The rider can no longer type a
--     price of their own.
--
-- Pickup photo
--   Marking "picked up" needs a photo of the order taken at the restaurant.
--   It is stored in the public 'pickup-photos' bucket under the order id,
--   kept on the order, and posted in the order chat as a 'photo' message so
--   the customer and the admin see it.
--
-- Safe to run more than once.

-- ───────────── Settings the admin controls
alter table public.app_settings
  add column if not exists base_delivery_fee_piasters int not null default 1000
    check (base_delivery_fee_piasters >= 0),
  add column if not exists per_km_piasters int not null default 500
    check (per_km_piasters >= 0),
  add column if not exists min_delivery_fee_piasters int not null default 1500
    check (min_delivery_fee_piasters >= 0),
  add column if not exists max_delivery_fee_piasters int not null default 6000
    check (max_delivery_fee_piasters >= 0);

-- ───────────── Distance and fee
create or replace function public.road_km(
  lat1 double precision, lng1 double precision,
  lat2 double precision, lng2 double precision
) returns double precision
language sql immutable set search_path = '' as $$
  select 1.3 * 2 * 6371 * asin(sqrt(
    power(sin(radians(lat2 - lat1) / 2), 2)
    + cos(radians(lat1)) * cos(radians(lat2)) * power(sin(radians(lng2 - lng1) / 2), 2)
  ));
$$;

create or replace function public.distance_fee(km double precision)
returns int language plpgsql stable security definer set search_path = '' as $$
declare
  cfg public.app_settings;
  fee int;
begin
  select * into cfg from public.app_settings limit 1;
  fee := cfg.base_delivery_fee_piasters + round(cfg.per_km_piasters * greatest(km, 0))::int;
  fee := (round(fee / 50.0) * 50)::int;
  return least(greatest(fee, cfg.min_delivery_fee_piasters),
               greatest(cfg.max_delivery_fee_piasters, cfg.min_delivery_fee_piasters));
end;
$$;
grant execute on function public.distance_fee(double precision) to authenticated;

-- The fee between two points, or null when one of them is unknown.
create or replace function public.fee_between(
  from_lat double precision, from_lng double precision,
  to_lat double precision, to_lng double precision
) returns int language sql stable set search_path = '' as $$
  select case when from_lat is null or from_lng is null or to_lat is null or to_lng is null
              then null
              else public.distance_fee(public.road_km(from_lat, from_lng, to_lat, to_lng)) end;
$$;

-- ───────────── New orders: the company fee
-- Before a rider takes the order, any change of pickup or address prices
-- the delivery again. Free delivery (a fee of zero) stays free.
create or replace function public.price_order_delivery() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  a public.addresses%rowtype;
  p_lat double precision := new.pickup_lat;
  p_lng double precision := new.pickup_lng;
  fee int;
begin
  if new.rider_id is not null or coalesce(new.delivery_fee_piasters, 0) = 0 then
    return new;
  end if;
  if p_lat is null and new.store_id is not null then
    select pl.lat, pl.lng into p_lat, p_lng from public.partner_places pl where pl.id = new.store_id;
  end if;
  select * into a from public.addresses where id = new.address_id;
  fee := public.fee_between(p_lat, p_lng, a.lat, a.lng);
  if fee is null or fee = new.delivery_fee_piasters then return new; end if;
  new.total_piasters := greatest(new.total_piasters - new.delivery_fee_piasters + fee, 0);
  new.delivery_fee_piasters := fee;
  return new;
end;
$$;
drop trigger if exists orders_price_delivery on public.orders;
create trigger orders_price_delivery
  before insert or update of pickup_lat, pickup_lng, address_id on public.orders
  for each row execute function public.price_order_delivery();

-- A rider's offer on a private request carries the company fee.
create or replace function public.price_request_offer() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  r public.custom_requests%rowtype;
  a public.addresses%rowtype;
  fee int;
begin
  select * into r from public.custom_requests where id = new.request_id;
  select * into a from public.addresses where id = r.address_id;
  fee := public.fee_between(r.pickup_lat, r.pickup_lng, a.lat, a.lng);
  if fee is not null then new.delivery_piasters := fee; end if;
  return new;
end;
$$;
drop trigger if exists request_offers_price on public.request_offers;
create trigger request_offers_price
  before insert or update of delivery_piasters on public.request_offers
  for each row execute function public.price_request_offer();

-- ───────────── Re-pricing from the real pickup point
alter table public.price_changes drop constraint if exists price_changes_kind_check;
alter table public.price_changes add constraint price_changes_kind_check
  check (kind in ('change', 'claim_fee', 'distance'));
alter table public.price_changes
  add column if not exists new_fee_piasters int;

-- The rider stands at the real pickup point and asks the company price.
-- Returns the new fee; a higher one waits for the customer.
create or replace function public.rider_request_reprice(
  order_id bigint, lat double precision, lng double precision
) returns int
language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
  a public.addresses%rowtype;
  km double precision;
  fee int;
  new_id bigint;
begin
  select * into o from public.orders x where x.id = rider_request_reprice.order_id for update;
  if o.id is null or o.rider_id is distinct from auth.uid() then raise exception 'not allowed'; end if;
  if o.status in ('delivered', 'cancelled') then raise exception 'order is closed'; end if;
  if o.rider_step in ('picked_up', 'arrived') then raise exception 'too late to re-price'; end if;
  if exists (select 1 from public.price_changes c where c.order_id = o.id and c.status = 'pending') then
    raise exception 'waiting for the customer';
  end if;
  select * into a from public.addresses where id = o.address_id;
  if a.lat is null or rider_request_reprice.lat is null then raise exception 'unknown location'; end if;

  km := public.road_km(rider_request_reprice.lat, rider_request_reprice.lng, a.lat, a.lng);
  fee := public.distance_fee(km);
  if fee <= o.delivery_fee_piasters then return o.delivery_fee_piasters; end if;

  insert into public.price_changes
    (order_id, rider_id, kind, old_total_piasters, new_total_piasters, new_fee_piasters, reason)
  values (o.id, o.rider_id, 'distance', o.total_piasters,
          o.total_piasters - o.delivery_fee_piasters + fee, fee,
          'distance:' || round(km::numeric, 1)::text)
  returning id into new_id;
  perform public.post_price_change(new_id);
  return fee;
end;
$$;
revoke all on function public.rider_request_reprice(bigint, double precision, double precision) from public, anon;
grant execute on function public.rider_request_reprice(bigint, double precision, double precision) to authenticated;

-- Riders no longer type prices: the old calls are refused.
create or replace function public.rider_propose_price(
  order_id bigint, new_total_piasters int, reason text default ''
) returns bigint
language plpgsql security definer set search_path = '' as $$
begin
  raise exception 'prices are set by the company';
end;
$$;

-- Taking an order never adds a rider fee any more.
create or replace function public.rider_claim_order(order_id bigint, extra_fee_piasters int default 0)
returns void language plpgsql security definer set search_path = '' as $$
declare
  me public.profiles%rowtype;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.role is distinct from 'rider' then raise exception 'not allowed'; end if;
  update public.orders o
  set rider_id = me.id,
      rider_name = nullif(me.full_name, ''),
      rider_phone = nullif(me.phone, ''),
      rider_image_url = nullif(me.avatar_url, ''),
      rider_rating = public.rider_average(me.id),
      rider_step = 'accepted',
      extra_fee_piasters = 0,
      extra_fee_status = 'none'
  where o.id = rider_claim_order.order_id
    and o.rider_id is null
    and o.status in ('pending', 'preparing')
    and not exists (select 1 from public.order_rejections r
                    where r.order_id = o.id and r.rider_id = me.id);
  if not found then raise exception 'order is no longer available'; end if;
  insert into public.order_messages (order_id, body, kind)
  values (rider_claim_order.order_id, 'accepted', 'step');
end;
$$;

-- Accepting a distance change also sets the order's delivery fee.
create or replace function public.apply_distance_change() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.kind = 'distance' and new.status = 'accepted' and old.status = 'pending' then
    update public.orders o set delivery_fee_piasters = new.new_fee_piasters
    where o.id = new.order_id;
  end if;
  return new;
end;
$$;
drop trigger if exists price_changes_apply_distance on public.price_changes;
create trigger price_changes_apply_distance after update of status on public.price_changes
  for each row execute function public.apply_distance_change();

-- ───────────── Pickup photo
alter table public.order_messages drop constraint if exists order_messages_kind_check;
alter table public.order_messages add constraint order_messages_kind_check
  check (kind in ('text', 'step', 'price', 'payment', 'photo'));
alter table public.orders add column if not exists pickup_photo_url text;

insert into storage.buckets (id, name, public)
values ('pickup-photos', 'pickup-photos', true)
on conflict (id) do nothing;

drop policy if exists "riders upload pickup photos" on storage.objects;
create policy "riders upload pickup photos" on storage.objects
  for insert to authenticated with check (
    bucket_id = 'pickup-photos'
    and exists (select 1 from public.orders o
                where o.id::text = (storage.foldername(name))[1]
                  and o.rider_id = auth.uid())
  );

drop function if exists public.rider_mark_step(bigint, text);
create or replace function public.rider_mark_step(order_id bigint, step text, photo_url text default null)
returns void language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
  steps constant text[] := array['accepted', 'at_store', 'picked_up', 'arrived', 'delivered'];
  next_rank int := array_position(steps, rider_mark_step.step);
  current_rank int;
  new_status text;
  photo text := nullif(trim(coalesce(rider_mark_step.photo_url, '')), '');
begin
  if next_rank is null or next_rank = 1 then raise exception 'invalid step'; end if;
  select * into o from public.orders x where x.id = rider_mark_step.order_id for update;
  if o.id is null or o.rider_id is distinct from auth.uid() then raise exception 'not allowed'; end if;
  if o.status in ('delivered', 'cancelled') then raise exception 'order is closed'; end if;
  if o.extra_fee_status = 'proposed'
     or exists (select 1 from public.price_changes c where c.order_id = o.id and c.status = 'pending') then
    raise exception 'waiting for the customer';
  end if;
  if rider_mark_step.step = 'picked_up' and photo is null then
    raise exception 'pickup photo required';
  end if;
  if photo is not null and photo not like '%/pickup-photos/' || o.id || '/%' then
    raise exception 'invalid photo';
  end if;

  current_rank := coalesce(
    array_position(steps, o.rider_step),
    case when o.status = 'onTheWay' then 3 else 1 end
  );
  if next_rank <> current_rank + 1 then raise exception 'step out of order'; end if;

  new_status := case rider_mark_step.step
    when 'at_store' then case when o.status = 'pending' then 'preparing' else o.status end
    when 'picked_up' then 'onTheWay'
    when 'arrived' then 'onTheWay'
    when 'delivered' then 'delivered'
  end;

  update public.orders x
  set rider_step = rider_mark_step.step,
      status = new_status,
      pickup_photo_url = coalesce(photo, x.pickup_photo_url),
      picked_up_at = case when rider_mark_step.step = 'picked_up' then now() else x.picked_up_at end,
      delivered_at = case when rider_mark_step.step = 'delivered' then now() else x.delivered_at end
  where x.id = o.id;

  insert into public.order_messages (order_id, sender_id, body, kind)
  values (o.id, o.rider_id, rider_mark_step.step, 'step');
  if photo is not null then
    insert into public.order_messages (order_id, sender_id, body, kind)
    values (o.id, o.rider_id, left(photo, 1000), 'photo');
  end if;

  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (
    o.user_id, 'order', o.id,
    case rider_mark_step.step
      when 'at_store' then 'Your rider is at the restaurant'
      when 'picked_up' then 'Your order is on the way'
      when 'arrived' then 'Your rider is at your door'
      else 'Order delivered' end,
    case rider_mark_step.step
      when 'at_store' then 'الطيار وصل المطعم'
      when 'picked_up' then 'الطيار استلم طلبك وفي الطريق'
      when 'arrived' then 'الطيار وصل عندك'
      else 'تم توصيل طلبك' end,
    'Order #' || o.id, 'الطلب رقم #' || o.id
  );

  if rider_mark_step.step = 'delivered' then
    insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
    values (
      o.user_id, 'rate', o.id,
      'How was your rider?', 'إيه رأيك في الطيار؟',
      'Rate ' || coalesce(o.rider_name, 'your rider') || ' on order #' || o.id,
      'قيّم ' || coalesce(o.rider_name, 'الطيار') || ' على الطلب رقم #' || o.id
    );
  end if;
end;
$$;
revoke all on function public.rider_mark_step(bigint, text, text) from public, anon;
grant execute on function public.rider_mark_step(bigint, text, text) to authenticated;

-- ───────────── The admin sets the pricing
create or replace function public.admin_update_pricing(
  base_piasters int, per_km int, min_fee int, max_fee int
) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if base_piasters < 0 or per_km < 0 or min_fee < 0 or max_fee < min_fee
     or max_fee > 1000000 then
    raise exception 'invalid pricing';
  end if;
  update public.app_settings
  set base_delivery_fee_piasters = base_piasters,
      per_km_piasters = per_km,
      min_delivery_fee_piasters = min_fee,
      max_delivery_fee_piasters = max_fee
  where id;
end;
$$;
revoke all on function public.admin_update_pricing(int, int, int, int) from public, anon;
grant execute on function public.admin_update_pricing(int, int, int, int) to authenticated;
