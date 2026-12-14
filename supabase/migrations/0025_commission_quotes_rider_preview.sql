-- Money that adds up: one delivery price from the map distance, the
-- rider's share, the app fee, delivery offers and the admin's statistics.
--
-- Pricing (all set by the admin in app_settings)
--   road km      = straight-line km x road_factor (default 1.3)
--   base fee     = base + per_km x road km, rounded to 50 piasters and kept
--                  between the minimum and the maximum. This is the
--                  delivery's real value and what the rider is paid from.
--   customer fee = base fee x (100 + delivery_adjust_percent) / 100.
--                  -20 is a 20% delivery offer and +10 a 10% surcharge. The
--                  company pays for an offer: the rider still earns from
--                  the base fee.
--   Free delivery (Plus members, or a subtotal above the free limit) makes
--   the customer fee zero. The rider is still paid from the base fee.
--
-- The rider's money on a delivered order
--   gross    = the order's rider fee (base fee + accepted rider raises)
--   share    = gross x rider share % (the rider's own %, or the default)
--   app fee  = share x app_fee_percent (default 1%), the app's cut
--   earning  = share - app fee: the net that goes in the rider's ledger
--   The percentages are copied onto the ledger row, so changing a setting
--   later never rewrites what was earned.
--   The company keeps: customer delivery fee - earning (company margin).
--   Promo discounts are reported on their own.
--
-- Also here
--   * quote_delivery: the exact fee checkout shows is the fee place_order
--     charges (one function computes both).
--   * place_order computes the distance fee itself, and the delivery promo
--     uses that same fee.
--   * Private requests: the offer carries the company fee, plus an optional
--     rider raise (extra_piasters) that the customer sees before accepting.
--   * Riders are told about new orders and new requests; the customer is
--     told when a rider takes their order.
--   * staff_orders gives the rider what they need before taking an order:
--     the items, the distance, the fee and their net. The customer's phone
--     stays hidden until the rider takes the order.
--   * admin_delivery_stats: orders, items, km, delivery revenue, rider
--     earnings, app fees and the company's margin, for any period, in total
--     and per rider.
--
-- Safe to run more than once.

-- ───────────── Settings
alter table public.app_settings
  add column if not exists road_factor numeric(3, 2) not null default 1.30
    check (road_factor between 1 and 3),
  add column if not exists delivery_adjust_percent int not null default 0
    check (delivery_adjust_percent between -90 and 100),
  add column if not exists rider_share_percent int not null default 80
    check (rider_share_percent between 0 and 100),
  add column if not exists app_fee_percent numeric(4, 2) not null default 1
    check (app_fee_percent between 0 and 50),
  add column if not exists hub_lat double precision,
  add column if not exists hub_lng double precision;

alter table public.profiles
  add column if not exists rider_share_percent int
    check (rider_share_percent is null or rider_share_percent between 0 and 100);

alter table public.orders
  add column if not exists distance_km numeric(7, 2),
  add column if not exists rider_fee_piasters int check (rider_fee_piasters >= 0);

alter table public.request_offers
  add column if not exists extra_piasters int not null default 0
    check (extra_piasters between 0 and 1000000);

alter table public.price_changes
  add column if not exists new_rider_fee_piasters int;

alter table public.rider_ledger
  add column if not exists gross_piasters int,
  add column if not exists share_percent int,
  add column if not exists app_fee_piasters int;

-- ───────────── Distance and fees
create or replace function public.road_km(
  lat1 double precision, lng1 double precision,
  lat2 double precision, lng2 double precision
) returns double precision
language sql stable security definer set search_path = '' as $$
  select coalesce((select s.road_factor from public.app_settings s limit 1), 1.3)
       * 2 * 6371 * asin(sqrt(
           power(sin(radians(lat2 - lat1) / 2), 2)
           + cos(radians(lat1)) * cos(radians(lat2)) * power(sin(radians(lng2 - lng1) / 2), 2)
         ));
$$;

-- The delivery's real value, before any offer.
create or replace function public.base_distance_fee(km double precision)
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
grant execute on function public.base_distance_fee(double precision) to authenticated;

-- What the customer pays for a base fee, after the admin's offer or surcharge.
create or replace function public.customer_fee(base_fee int)
returns int language sql stable security definer set search_path = '' as $$
  select greatest((round(base_fee * (100 + coalesce(s.delivery_adjust_percent, 0)) / 100.0 / 50.0) * 50)::int, 0)
  from public.app_settings s limit 1;
$$;
grant execute on function public.customer_fee(int) to authenticated;

create or replace function public.distance_fee(km double precision)
returns int language sql stable security definer set search_path = '' as $$
  select public.customer_fee(public.base_distance_fee(km));
$$;
grant execute on function public.distance_fee(double precision) to authenticated;

-- One place decides the price of a delivery: from the chosen pickup, else
-- the store, else the company's hub, to the address. Without both points
-- the flat fee applies.
create or replace function public.delivery_parts(
  store uuid, p_lat double precision, p_lng double precision, address uuid
) returns table (km double precision, base_fee int, fee int)
language plpgsql stable security definer set search_path = '' as $$
declare
  cfg public.app_settings;
  a public.addresses%rowtype;
  from_lat double precision := p_lat;
  from_lng double precision := p_lng;
  d double precision;
  b int;
begin
  select * into cfg from public.app_settings limit 1;
  if from_lat is null or from_lng is null then
    select pl.lat, pl.lng into from_lat, from_lng from public.partner_places pl where pl.id = store;
  end if;
  if from_lat is null or from_lng is null then
    from_lat := cfg.hub_lat; from_lng := cfg.hub_lng;
  end if;
  select * into a from public.addresses x where x.id = address;
  if from_lat is null or from_lng is null or a.lat is null or a.lng is null then
    km := null; base_fee := cfg.delivery_fee_piasters;
  else
    d := public.road_km(from_lat, from_lng, a.lat, a.lng);
    km := round(d::numeric, 2)::double precision;
    base_fee := public.base_distance_fee(d);
  end if;
  fee := public.customer_fee(base_fee);
  return next;
end;
$$;
revoke all on function public.delivery_parts(uuid, double precision, double precision, uuid) from public, anon;

-- Kept for the request offers trigger of 0023.
create or replace function public.fee_between(
  from_lat double precision, from_lng double precision,
  to_lat double precision, to_lng double precision
) returns int language sql stable set search_path = '' as $$
  select case when from_lat is null or from_lng is null or to_lat is null or to_lng is null
              then null
              else public.distance_fee(public.road_km(from_lat, from_lng, to_lat, to_lng)) end;
$$;

-- ───────────── The quote checkout shows
create or replace function public.quote_delivery(
  address_id uuid,
  store_id uuid default null,
  pickup_lat double precision default null,
  pickup_lng double precision default null,
  subtotal_piasters int default 0
) returns table (km double precision, fee_piasters int, full_fee_piasters int,
                 is_free boolean, adjust_percent int)
language plpgsql stable security definer set search_path = '' as $$
declare
  cfg public.app_settings;
  member boolean;
  parts record;
begin
  if not exists (select 1 from public.addresses a
                 where a.id = quote_delivery.address_id and a.user_id = auth.uid()) then
    raise exception 'unknown address';
  end if;
  select * into cfg from public.app_settings limit 1;
  select coalesce(p.is_plus, false) into member from public.profiles p where p.id = auth.uid();
  select * into parts from public.delivery_parts(
    quote_delivery.store_id, quote_delivery.pickup_lat, quote_delivery.pickup_lng, quote_delivery.address_id);
  km := parts.km;
  full_fee_piasters := parts.fee;
  is_free := coalesce(member, false)
             or coalesce(quote_delivery.subtotal_piasters, 0) >= cfg.free_delivery_from_piasters;
  fee_piasters := case when is_free then 0 else parts.fee end;
  adjust_percent := cfg.delivery_adjust_percent;
  return next;
end;
$$;
revoke all on function public.quote_delivery(uuid, uuid, double precision, double precision, int) from public, anon;
grant execute on function public.quote_delivery(uuid, uuid, double precision, double precision, int) to authenticated;

-- ───────────── Placing an order: the fee comes from the distance
create or replace function public.place_order_v3(
  items jsonb,
  address_id uuid,
  payment_method_id text,
  promo_code text default null,
  payment_reference text default null,
  pickup_lat double precision default null,
  pickup_lng double precision default null,
  pickup_label text default null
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
  parts record;
  reference text := nullif(left(trim(coalesce(place_order_v3.payment_reference, '')), 100), '');
  is_transfer boolean;
  has_pickup boolean := place_order_v3.pickup_lat is not null and place_order_v3.pickup_lng is not null;
begin
  if uid is null then raise exception 'not signed in'; end if;
  if jsonb_typeof(items) <> 'array' or jsonb_array_length(items) = 0 then
    raise exception 'empty order';
  end if;
  if jsonb_array_length(items) > 50 then raise exception 'too many items'; end if;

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
  where a.id = place_order_v3.address_id and a.user_id = uid;
  if not found then raise exception 'unknown address'; end if;

  select m.type into method_type from public.payment_methods m
  where m.id = place_order_v3.payment_method_id and m.active;
  if method_type is null then raise exception 'unknown payment method'; end if;
  is_transfer := method_type in ('instapay', 'vodafone_cash');
  if is_transfer and (reference is null or length(reference) < 4) then
    raise exception 'payment reference required';
  end if;

  insert into public.orders (
    user_id, status, store_id, address_id, address_text, payment_method,
    subtotal_piasters, delivery_fee_piasters, total_piasters, eta_minutes,
    pickup_lat, pickup_lng, pickup_label, payment_reference, payment_status
  ) values (
    uid, case when order_store is null then 'preparing' else 'pending' end, order_store,
    addr.id, addr.street || ', ' || addr.city, method_type, 0, 0, 0, cfg.eta_minutes,
    case when has_pickup then place_order_v3.pickup_lat end,
    case when has_pickup then place_order_v3.pickup_lng end,
    case when has_pickup then left(coalesce(place_order_v3.pickup_label, ''), 200) else '' end,
    reference,
    case when is_transfer then 'awaiting_verification' else 'unpaid' end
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

  select * into parts from public.delivery_parts(
    order_store,
    case when has_pickup then place_order_v3.pickup_lat end,
    case when has_pickup then place_order_v3.pickup_lng end,
    addr.id);
  fee := case when member or subtotal >= cfg.free_delivery_from_piasters then 0 else parts.fee end;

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
      discount_piasters = discount, total_piasters = subtotal + fee - discount,
      distance_km = parts.km, rider_fee_piasters = parts.base_fee
  where id = new_order_id;

  if is_transfer then
    insert into public.order_messages (order_id, body)
    values (new_order_id,
            case method_type when 'instapay' then 'InstaPay' else 'Vodafone Cash' end || ' · ' || reference);
  end if;

  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (uid, 'order', new_order_id, 'Order placed', 'تم استلام طلبك',
          'We are preparing order #' || new_order_id || '.',
          'بنجهز طلبك رقم #' || new_order_id || '.');
  return new_order_id;
end;
$$;
revoke all on function public.place_order_v3(jsonb, uuid, text, text, text, double precision, double precision, text) from public, anon;
grant execute on function public.place_order_v3(jsonb, uuid, text, text, text, double precision, double precision, text) to authenticated;

-- The older entry points go through the same pricing.
create or replace function public.place_order_v2(
  items jsonb, address_id uuid, payment_method_id text, promo_code text default null,
  payment_reference text default null, pickup_lat double precision default null,
  pickup_lng double precision default null, pickup_label text default null
) returns bigint
language sql security definer set search_path = '' as $$
  select public.place_order_v3(items, address_id, payment_method_id, promo_code,
                               payment_reference, pickup_lat, pickup_lng, pickup_label);
$$;

create or replace function public.place_order(
  items jsonb, address_id uuid, payment_method_id text, promo_code text default null
) returns bigint
language sql security definer set search_path = '' as $$
  select public.place_order_v3(items, address_id, payment_method_id, promo_code);
$$;

-- Before a rider takes it, a new pickup or address prices it again. The
-- delivery promo of the order stays as it was placed.
create or replace function public.price_order_delivery() returns trigger
language plpgsql security definer set search_path = '' as $$
declare parts record;
begin
  if tg_op = 'INSERT' or new.rider_id is not null then return new; end if;
  select * into parts from public.delivery_parts(new.store_id, new.pickup_lat, new.pickup_lng, new.address_id);
  new.distance_km := parts.km;
  new.rider_fee_piasters := parts.base_fee;
  if coalesce(new.delivery_fee_piasters, 0) > 0 and parts.fee <> new.delivery_fee_piasters then
    new.total_piasters := greatest(new.total_piasters - new.delivery_fee_piasters + parts.fee, 0);
    new.delivery_fee_piasters := parts.fee;
  end if;
  return new;
end;
$$;
drop trigger if exists orders_price_delivery on public.orders;
create trigger orders_price_delivery
  before insert or update of pickup_lat, pickup_lng, address_id on public.orders
  for each row execute function public.price_order_delivery();

-- ───────────── Re-pricing from the real pickup point
create or replace function public.rider_request_reprice(
  order_id bigint, lat double precision, lng double precision
) returns int
language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
  a public.addresses%rowtype;
  km double precision;
  base int;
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
  base := public.base_distance_fee(km);
  fee := public.customer_fee(base);
  if fee <= o.delivery_fee_piasters then return o.delivery_fee_piasters; end if;

  insert into public.price_changes
    (order_id, rider_id, kind, old_total_piasters, new_total_piasters, new_fee_piasters,
     new_rider_fee_piasters, reason)
  values (o.id, o.rider_id, 'distance', o.total_piasters,
          o.total_piasters - o.delivery_fee_piasters + fee, fee,
          greatest(coalesce(o.rider_fee_piasters, 0), base),
          'distance:' || round(km::numeric, 1)::text)
  returning id into new_id;
  perform public.post_price_change(new_id);
  return fee;
end;
$$;

create or replace function public.apply_distance_change() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.kind = 'distance' and new.status = 'accepted' and old.status = 'pending' then
    update public.orders o
    set delivery_fee_piasters = new.new_fee_piasters,
        rider_fee_piasters = coalesce(new.new_rider_fee_piasters, o.rider_fee_piasters)
    where o.id = new.order_id;
  end if;
  return new;
end;
$$;

-- ───────────── Private requests: company fee + the rider's raise
create or replace function public.price_request_offer() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  r public.custom_requests%rowtype;
  cfg public.app_settings;
  fee int;
begin
  select * into r from public.custom_requests where id = new.request_id;
  select * into cfg from public.app_settings limit 1;
  select p.fee into fee from public.delivery_parts(null, r.pickup_lat, r.pickup_lng, r.address_id) p;
  if fee is not null then new.delivery_piasters := fee; end if;
  if new.extra_piasters > greatest(cfg.max_delivery_fee_piasters, 1000) then
    raise exception 'raise is too high';
  end if;
  return new;
end;
$$;
drop trigger if exists request_offers_price on public.request_offers;
create trigger request_offers_price
  before insert or update of delivery_piasters, extra_piasters on public.request_offers
  for each row execute function public.price_request_offer();

create or replace function public.notify_request_offer() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  r public.custom_requests%rowtype;
  total numeric := (new.items_piasters + new.delivery_piasters + new.extra_piasters) / 100.0;
begin
  select * into r from public.custom_requests where id = new.request_id;
  if r.id is null then return new; end if;
  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  values (
    r.user_id, 'order',
    'A rider sent you a price', 'طيار بعتلك سعر',
    left(r.description, 80) || ' · ' || total::text || ' EGP',
    left(r.description, 80) || ' · ' || total::text || ' ج.م'
  );
  return new;
end;
$$;

create or replace function public.accept_request_offer(
  offer_id bigint,
  payment_method_id text default 'cash',
  payment_reference text default null
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  o public.request_offers%rowtype;
  r public.custom_requests%rowtype;
  rider public.profiles%rowtype;
  addr public.addresses%rowtype;
  parts record;
  method text := coalesce(nullif(accept_request_offer.payment_method_id, ''), 'cash');
  reference text := nullif(left(trim(coalesce(accept_request_offer.payment_reference, '')), 100), '');
  delivery int;
  new_order bigint;
begin
  select * into o from public.request_offers where id = accept_request_offer.offer_id for update;
  select * into r from public.custom_requests where id = o.request_id for update;
  if r.id is null or r.user_id <> auth.uid() or r.status <> 'open' or o.status <> 'pending' then
    raise exception 'not allowed';
  end if;
  if not exists (select 1 from public.payment_methods m where m.id = method and m.active) then
    raise exception 'unknown payment method';
  end if;
  if method in ('instapay', 'vodafone_cash') and (reference is null or length(reference) < 4) then
    raise exception 'payment reference required';
  end if;
  select * into rider from public.profiles where id = o.rider_id;
  select * into addr from public.addresses where id = r.address_id;
  select * into parts from public.delivery_parts(null, r.pickup_lat, r.pickup_lng, r.address_id);
  delivery := o.delivery_piasters + o.extra_piasters;

  insert into public.orders (
    user_id, status, address_id, address_text, payment_method,
    subtotal_piasters, delivery_fee_piasters, discount_piasters, total_piasters,
    rider_id, rider_name, rider_phone, rider_image_url, rider_rating, rider_step,
    pickup_lat, pickup_lng, pickup_label, payment_reference, payment_status,
    distance_km, rider_fee_piasters
  ) values (
    auth.uid(), 'preparing', r.address_id,
    coalesce(addr.street || ', ' || addr.city, ''), method,
    o.items_piasters, delivery, 0, o.items_piasters + delivery,
    o.rider_id, nullif(rider.full_name, ''), nullif(rider.phone, ''), nullif(rider.avatar_url, ''),
    public.rider_average(o.rider_id), 'accepted',
    r.pickup_lat, r.pickup_lng, r.pickup_label, reference,
    case when method in ('instapay', 'vodafone_cash') then 'awaiting_verification' else 'unpaid' end,
    parts.km, parts.base_fee + o.extra_piasters
  ) returning id into new_order;

  insert into public.order_items (order_id, name, quantity, unit_price_piasters)
  values (new_order, left(r.description, 200), 1, o.items_piasters);

  update public.request_offers set status = case when id = o.id then 'accepted' else 'rejected' end
  where request_id = r.id;
  update public.custom_requests set status = 'accepted', order_id = new_order where id = r.id;

  insert into public.order_messages (order_id, sender_id, body, kind)
  values (new_order, o.rider_id, 'accepted', 'step');
  if o.note <> '' then
    insert into public.order_messages (order_id, sender_id, body, kind)
    values (new_order, o.rider_id, left(o.note, 1000), 'text');
  end if;

  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (
    o.rider_id, 'order', new_order,
    'Your offer was accepted', 'العميل وافق على عرضك',
    'Order #' || new_order || ': ' || left(r.description, 80),
    'الطلب رقم #' || new_order || ': ' || left(r.description, 80)
  );
  return new_order;
end;
$$;
revoke all on function public.accept_request_offer(bigint, text, text) from public, anon;
grant execute on function public.accept_request_offer(bigint, text, text) to authenticated;

-- Riders see what an offer earns before sending it.
drop function if exists public.open_requests();
create or replace function public.open_requests()
returns table (id bigint, description text, pickup_label text, pickup_lat double precision,
               pickup_lng double precision, drop_label text, drop_lat double precision,
               drop_lng double precision, created_at timestamptz, my_offer_piasters int, offers int,
               distance_km double precision, delivery_piasters int, my_extra_piasters int)
language plpgsql stable security definer set search_path = '' as $$
begin
  if public.my_role() <> 'rider' then raise exception 'not allowed'; end if;
  return query
    select r.id, r.description, r.pickup_label, r.pickup_lat, r.pickup_lng,
           coalesce(a.street || ', ' || a.city, ''), a.lat, a.lng, r.created_at,
           (select o.items_piasters + o.delivery_piasters + o.extra_piasters from public.request_offers o
             where o.request_id = r.id and o.rider_id = auth.uid()),
           (select count(*)::int from public.request_offers o where o.request_id = r.id),
           q.km, q.fee,
           (select o.extra_piasters from public.request_offers o
             where o.request_id = r.id and o.rider_id = auth.uid())
    from public.custom_requests r
    left join public.addresses a on a.id = r.address_id
    left join lateral public.delivery_parts(null, r.pickup_lat, r.pickup_lng, r.address_id) q on true
    where r.status = 'open'
    order by r.created_at desc limit 100;
end;
$$;
revoke all on function public.open_requests() from public, anon;
grant execute on function public.open_requests() to authenticated;

-- ───────────── Who hears about what
create or replace function public.notify_riders_new_work() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  is_request boolean := tg_table_name = 'custom_requests';
  body_en text;
  body_ar text;
begin
  if is_request then
    body_en := left(new.description, 80);
    body_ar := left(new.description, 80);
  else
    if new.rider_id is not null then return new; end if;
    body_en := 'Order #' || new.id || ' is waiting for a rider';
    body_ar := 'الطلب رقم #' || new.id || ' مستني طيار';
  end if;
  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  select p.id, 'order',
         case when is_request then 'New private order' else 'New order' end,
         case when is_request then 'طلب خاص جديد' else 'طلب جديد' end,
         body_en, body_ar
  from public.profiles p
  where p.role = 'rider';
  return new;
end;
$$;
drop trigger if exists custom_requests_notify_riders on public.custom_requests;
create trigger custom_requests_notify_riders after insert on public.custom_requests
  for each row execute function public.notify_riders_new_work();
drop trigger if exists orders_notify_riders on public.orders;
create trigger orders_notify_riders after insert on public.orders
  for each row execute function public.notify_riders_new_work();

-- Taking an order tells the customer who is coming.
create or replace function public.rider_claim_order(order_id bigint, extra_fee_piasters int default 0)
returns void language plpgsql security definer set search_path = '' as $$
declare
  me public.profiles%rowtype;
  customer uuid;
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
                    where r.order_id = o.id and r.rider_id = me.id)
  returning o.user_id into customer;
  if not found then raise exception 'order is no longer available'; end if;
  insert into public.order_messages (order_id, body, kind)
  values (rider_claim_order.order_id, 'accepted', 'step');
  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (
    customer, 'order', rider_claim_order.order_id,
    'A rider took your order', 'طيار قبل طلبك',
    coalesce(nullif(me.full_name, ''), 'Your rider') || ' is on order #' || rider_claim_order.order_id,
    coalesce(nullif(me.full_name, ''), 'الطيار') || ' ماسك الطلب رقم #' || rider_claim_order.order_id
  );
end;
$$;

-- ───────────── The rider's earning on delivery
create or replace function public.ledger_on_delivery() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  cfg public.app_settings;
  is_transfer boolean := new.payment_method in ('instapay', 'vodafone_cash');
  new_id bigint;
  gross int;
  share int;
  rider_part int;
  app_fee int;
begin
  if new.status <> 'delivered' or old.status = 'delivered' or new.rider_id is null then
    return new;
  end if;
  if not exists (select 1 from public.rider_ledger l
                 where l.order_id = new.id and l.kind in ('collected', 'transfer')) then
    insert into public.rider_ledger (rider_id, order_id, kind, method, amount_piasters, reference, status, created_by)
    values (new.rider_id, new.id,
            case when is_transfer then 'transfer' else 'collected' end,
            new.payment_method, new.total_piasters, coalesce(new.payment_reference, ''),
            case when is_transfer then 'pending' else 'confirmed' end, new.rider_id)
    returning id into new_id;
    perform public.post_payment_message(new_id);
  end if;

  select * into cfg from public.app_settings limit 1;
  select coalesce(p.rider_share_percent, cfg.rider_share_percent) into share
  from public.profiles p where p.id = new.rider_id;
  share := coalesce(share, cfg.rider_share_percent);
  gross := coalesce(new.rider_fee_piasters, new.delivery_fee_piasters, 0)
         + case when new.extra_fee_status = 'accepted' then coalesce(new.extra_fee_piasters, 0) else 0 end;
  rider_part := round(gross * share / 100.0)::int;
  app_fee := round(rider_part * cfg.app_fee_percent / 100.0)::int;

  insert into public.rider_ledger
    (rider_id, order_id, kind, method, amount_piasters, created_by,
     gross_piasters, share_percent, app_fee_piasters)
  values (new.rider_id, new.id, 'earning', 'cash', rider_part - app_fee, new.rider_id,
          gross, share, app_fee)
  on conflict do nothing;
  return new;
end;
$$;

-- ───────────── What the rider sees before taking an order
drop function if exists public.staff_orders();
create or replace function public.staff_orders()
returns table (
  id bigint, status text, created_at timestamptz, total_piasters int,
  payment_method text, address_text text, lat double precision, lng double precision,
  customer_name text, customer_phone text, item_count int, rider_id uuid, rider_name text,
  pickup_lat double precision, pickup_lng double precision, pickup_label text,
  extra_fee_piasters int, extra_fee_status text, rider_step text, price_pending boolean,
  items jsonb, subtotal_piasters int, delivery_fee_piasters int, distance_km double precision,
  rider_net_piasters int, store_name text
)
language plpgsql stable security definer set search_path = '' as $$
declare
  r text := public.my_role();
  cfg public.app_settings;
  my_share int;
begin
  if r not in ('admin', 'manager', 'rider') then raise exception 'not allowed'; end if;
  select * into cfg from public.app_settings limit 1;
  select coalesce(p.rider_share_percent, cfg.rider_share_percent) into my_share
  from public.profiles p where p.id = auth.uid();
  my_share := coalesce(my_share, cfg.rider_share_percent);
  return query
    select o.id, o.status, o.created_at, o.total_piasters, o.payment_method,
           o.address_text, a.lat, a.lng,
           coalesce(p.full_name, ''),
           case when r in ('admin', 'manager') or o.rider_id = auth.uid()
                then coalesce(p.phone, '') else '' end,
           coalesce((select sum(i.quantity)::int from public.order_items i where i.order_id = o.id), 0),
           o.rider_id, o.rider_name, o.pickup_lat, o.pickup_lng, o.pickup_label,
           o.extra_fee_piasters, o.extra_fee_status, o.rider_step,
           exists (select 1 from public.price_changes c where c.order_id = o.id and c.status = 'pending'),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'name', i.name, 'quantity', i.quantity, 'size', i.size_name,
                        'add_ons', i.add_on_names, 'unit_piasters', i.unit_price_piasters)
                      order by i.id)
                     from public.order_items i where i.order_id = o.id), '[]'::jsonb),
           o.subtotal_piasters, o.delivery_fee_piasters, o.distance_km::double precision,
           (round(coalesce(o.rider_fee_piasters, o.delivery_fee_piasters, 0) * my_share / 100.0)
            - round(round(coalesce(o.rider_fee_piasters, o.delivery_fee_piasters, 0) * my_share / 100.0)
                    * cfg.app_fee_percent / 100.0))::int,
           coalesce(s.name_ar, '')
    from public.orders o
    left join public.addresses a on a.id = o.address_id
    left join public.profiles p on p.id = o.user_id
    left join public.partner_places s on s.id = o.store_id
    where r in ('admin', 'manager')
       or o.rider_id = auth.uid()
       or (o.rider_id is null and o.status in ('pending', 'preparing')
           and not exists (select 1 from public.order_rejections x
                           where x.order_id = o.id and x.rider_id = auth.uid()))
    order by o.created_at desc
    limit 200;
end;
$$;
revoke all on function public.staff_orders() from public, anon;
grant execute on function public.staff_orders() to authenticated;

-- ───────────── The admin's controls
create or replace function public.admin_update_pricing_v2(
  base_piasters int, per_km int, min_fee int, max_fee int,
  road_factor numeric, adjust_percent int, rider_share int, app_fee numeric
) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if base_piasters < 0 or per_km < 0 or min_fee < 0 or max_fee < min_fee or max_fee > 1000000
     or road_factor not between 1 and 3 or adjust_percent not between -90 and 100
     or rider_share not between 0 and 100 or app_fee not between 0 and 50 then
    raise exception 'invalid pricing';
  end if;
  update public.app_settings s
  set base_delivery_fee_piasters = base_piasters,
      per_km_piasters = per_km,
      min_delivery_fee_piasters = min_fee,
      max_delivery_fee_piasters = max_fee,
      road_factor = admin_update_pricing_v2.road_factor,
      delivery_adjust_percent = adjust_percent,
      rider_share_percent = rider_share,
      app_fee_percent = app_fee
  where s.id;
end;
$$;
revoke all on function public.admin_update_pricing_v2(int, int, int, int, numeric, int, int, numeric) from public, anon;
grant execute on function public.admin_update_pricing_v2(int, int, int, int, numeric, int, int, numeric) to authenticated;

-- A rider's own share; null goes back to the default.
create or replace function public.admin_set_rider_share(rider uuid, percent int)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if percent is not null and percent not between 0 and 100 then raise exception 'invalid share'; end if;
  update public.profiles p set rider_share_percent = percent
  where p.id = admin_set_rider_share.rider and p.role = 'rider';
  if not found then raise exception 'no such rider'; end if;
end;
$$;
revoke all on function public.admin_set_rider_share(uuid, int) from public, anon;
grant execute on function public.admin_set_rider_share(uuid, int) to authenticated;

-- ───────────── Statistics: delivered orders in [from_at, to_at)
create or replace function public.admin_delivery_stats(from_at timestamptz, to_at timestamptz)
returns table (
  rider_id uuid, rider_name text, orders int, items int, km numeric,
  goods_piasters bigint, delivery_piasters bigint, discount_piasters bigint,
  rider_earnings_piasters bigint, app_fees_piasters bigint, company_margin_piasters bigint
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  return query
    with d as (
      select o.*,
             coalesce((select sum(i.quantity) from public.order_items i where i.order_id = o.id), 0) as qty,
             coalesce((select sum(l.amount_piasters) from public.rider_ledger l
                       where l.order_id = o.id and l.kind = 'earning'), 0) as earned,
             coalesce((select sum(l.app_fee_piasters) from public.rider_ledger l
                       where l.order_id = o.id and l.kind = 'earning'), 0) as fee
      from public.orders o
      where o.status = 'delivered'
        and coalesce(o.delivered_at, o.created_at) >= admin_delivery_stats.from_at
        and coalesce(o.delivered_at, o.created_at) < admin_delivery_stats.to_at
    )
    select d.rider_id, coalesce(max(p.full_name), ''), count(*)::int, sum(d.qty)::int,
           round(coalesce(sum(d.distance_km), 0), 1),
           sum(d.subtotal_piasters)::bigint,
           sum(d.delivery_fee_piasters + case when d.extra_fee_status = 'accepted'
                                              then coalesce(d.extra_fee_piasters, 0) else 0 end)::bigint,
           sum(d.discount_piasters)::bigint,
           sum(d.earned)::bigint, sum(d.fee)::bigint,
           (sum(d.delivery_fee_piasters + case when d.extra_fee_status = 'accepted'
                                               then coalesce(d.extra_fee_piasters, 0) else 0 end)
            - sum(d.earned))::bigint
    from d
    left join public.profiles p on p.id = d.rider_id
    group by d.rider_id
    order by count(*) desc;
end;
$$;
revoke all on function public.admin_delivery_stats(timestamptz, timestamptz) from public, anon;
grant execute on function public.admin_delivery_stats(timestamptz, timestamptz) to authenticated;
