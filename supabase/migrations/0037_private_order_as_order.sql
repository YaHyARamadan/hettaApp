-- 0037: a private order ("order anything") is an order like any other.
--
-- Before, the customer wrote a request and waited for riders' prices. Now:
-- 1. The customer writes what they need, picks the drop-off and how they
--    pay, and it is placed as an order at once. The delivery is priced by
--    distance like every order (delivery_parts); the items are not known
--    yet, so the total starts as the delivery.
-- 2. It is in the riders' list with the other orders and is taken the same
--    way (rider_claim_order).
-- 3. The rider buys the items and enters what they cost with a photo of
--    the receipt (rider_set_purchase). The customer sees the new total, the
--    receipt in the chat, and a notification. Without it the order cannot
--    be marked as picked up.
-- Requests already open keep working as before.

alter table public.orders
  add column if not exists request_kind text,
  add column if not exists request_text text not null default '',
  add column if not exists purchase_piasters int,
  add column if not exists receipt_url text;
alter table public.orders drop constraint if exists orders_request_kind_check;
alter table public.orders add constraint orders_request_kind_check
  check (request_kind is null or request_kind in ('restaurant', 'market', 'parcel', 'other'));
alter table public.orders drop constraint if exists orders_purchase_check;
alter table public.orders add constraint orders_purchase_check
  check (purchase_piasters is null or purchase_piasters between 100 and 10000000);

-- ───────────── Placing a private order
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

  select * into cfg from public.app_settings limit 1;
  select coalesce(p.is_plus, false) into member from public.profiles p where p.id = uid;
  select * into parts from public.delivery_parts(
    null,
    case when has_pickup then place_custom_order.pickup_lat end,
    case when has_pickup then place_custom_order.pickup_lng end,
    addr.id);
  fee := case when member then 0 else parts.fee end;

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
    parts.km, parts.base_fee, place_custom_order.kind, left(wanted, 1000)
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

-- ───────────── What the items cost, with the receipt
create or replace function public.rider_set_purchase(
  order_id bigint, amount_piasters int, receipt_url text
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
  amount int := coalesce(rider_set_purchase.amount_piasters, 0);
  receipt text := nullif(trim(coalesce(rider_set_purchase.receipt_url, '')), '');
  new_total int;
begin
  select * into o from public.orders x where x.id = rider_set_purchase.order_id for update;
  if o.id is null or o.rider_id is distinct from auth.uid() then raise exception 'not allowed'; end if;
  if o.request_kind is null then raise exception 'not a private order'; end if;
  if o.status in ('delivered', 'cancelled')
     or coalesce(o.rider_step, 'accepted') not in ('accepted', 'at_store') then
    raise exception 'order is on its way';
  end if;
  if amount < 100 or amount > 10000000 then raise exception 'invalid amount'; end if;
  if receipt is null or receipt not like '%/pickup-photos/' || o.id || '/%' then
    raise exception 'receipt photo required';
  end if;

  -- Whatever else is on the total (delivery, fees, discount) stays.
  new_total := o.total_piasters - o.subtotal_piasters + amount;
  update public.orders x
  set purchase_piasters = amount, receipt_url = receipt,
      subtotal_piasters = amount, total_piasters = new_total
  where x.id = o.id;
  update public.order_items i set unit_price_piasters = amount where i.order_id = o.id;

  insert into public.order_messages (order_id, sender_id, body, kind)
  values (o.id, o.rider_id, left(receipt, 1000), 'photo');
  insert into public.order_messages (order_id, sender_id, body, kind)
  values (o.id, o.rider_id,
          'Items bought: ' || public.egp(amount) || ' EGP · اشتريت الطلبات بـ ' || public.egp(amount) || ' ج.م',
          'text');
  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (o.user_id, 'order', o.id,
          'Your rider bought your order', 'الطيار اشترى طلبك',
          'Total: ' || public.egp(new_total) || ' EGP · order #' || o.id,
          'الإجمالي: ' || public.egp(new_total) || ' ج.م · الطلب رقم #' || o.id);
end;
$$;
revoke all on function public.rider_set_purchase(bigint, int, text) from public, anon;
grant execute on function public.rider_set_purchase(bigint, int, text) to authenticated;

-- ───────────── Picked up only with the purchase (as in 0032 otherwise)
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
  perform public.expire_price_offers();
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
  -- A private order leaves the shop only with what the items cost.
  if rider_mark_step.step = 'picked_up' and o.request_kind is not null
     and o.purchase_piasters is null then
    raise exception 'purchase amount required';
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
      pickup_photo_url = case when rider_mark_step.step = 'delivered' then x.pickup_photo_url
                              else coalesce(photo, x.pickup_photo_url) end,
      delivery_photo_url = case when rider_mark_step.step = 'delivered'
                                then coalesce(photo, x.delivery_photo_url) else x.delivery_photo_url end,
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

-- ───────────── What the rider sees: as in 0032, plus the purchase
drop function if exists public.staff_orders();
create or replace function public.staff_orders()
returns table (
  id bigint, status text, created_at timestamptz, total_piasters int,
  payment_method text, address_text text, lat double precision, lng double precision,
  customer_name text, customer_phone text, item_count int, rider_id uuid, rider_name text,
  pickup_lat double precision, pickup_lng double precision, pickup_label text,
  extra_fee_piasters int, extra_fee_status text, rider_step text, price_pending boolean,
  items jsonb, subtotal_piasters int, delivery_fee_piasters int, distance_km double precision,
  rider_net_piasters int, store_name text, store_name_en text, store_image text, kind text,
  request_text text, customer_rating numeric, customer_ratings int, price_expires_at timestamptz,
  is_custom boolean, purchase_piasters int, receipt_url text
)
language plpgsql security definer set search_path = '' as $$
declare
  r text := public.my_role();
  cfg public.app_settings;
  my_share int;
  online boolean;
begin
  if r not in ('admin', 'manager', 'rider') then raise exception 'not allowed'; end if;
  perform public.expire_price_offers();
  select * into cfg from public.app_settings limit 1;
  select coalesce(p.rider_share_percent, cfg.rider_share_percent), coalesce(p.is_online, false)
  into my_share, online
  from public.profiles p where p.id = auth.uid();
  my_share := coalesce(my_share, cfg.rider_share_percent);
  return query
    select o.id, o.status, o.created_at, o.total_piasters, o.payment_method,
           o.address_text, a.lat, a.lng,
           coalesce(p.full_name, ''),
           case when r in ('admin', 'manager') or o.rider_id = auth.uid()
                then coalesce(p.phone, '') else '' end,
           coalesce((select sum(i.quantity)::int from public.order_items i where i.order_id = o.id), 0),
           o.rider_id, o.rider_name,
           coalesce(o.pickup_lat, s.lat), coalesce(o.pickup_lng, s.lng),
           coalesce(nullif(o.pickup_label, ''), s.name_ar, ''),
           o.extra_fee_piasters, o.extra_fee_status, o.rider_step,
           exists (select 1 from public.price_changes c where c.order_id = o.id and c.status = 'pending'),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'name', i.name, 'quantity', i.quantity, 'size', i.size_name,
                        'add_ons', i.add_on_names, 'unit_piasters', i.unit_price_piasters,
                        'note', i.note)
                      order by i.id)
                     from public.order_items i where i.order_id = o.id), '[]'::jsonb),
           o.subtotal_piasters, o.delivery_fee_piasters, o.distance_km::double precision,
           (round(coalesce(o.rider_fee_piasters, o.delivery_fee_piasters, 0) * my_share / 100.0)
            - round(round(coalesce(o.rider_fee_piasters, o.delivery_fee_piasters, 0) * my_share / 100.0)
                    * cfg.app_fee_percent / 100.0))::int,
           coalesce(s.name_ar, ''), coalesce(s.name_en, ''),
           coalesce(nullif(s.logo_url, ''), nullif(s.cover_url, ''), ''),
           coalesce(o.request_kind, rq.kind, case when o.store_id is not null then 'restaurant' else 'market' end),
           coalesce(nullif(o.request_text, ''), rq.description, ''),
           public.customer_average(o.user_id),
           (select count(*)::int from public.customer_ratings cr where cr.customer_id = o.user_id),
           (select c.created_at + interval '10 minutes' from public.price_changes c
             where c.order_id = o.id and c.status = 'pending'),
           o.request_kind is not null or rq.kind is not null,
           o.purchase_piasters, o.receipt_url
    from public.orders o
    left join public.addresses a on a.id = o.address_id
    left join public.profiles p on p.id = o.user_id
    left join public.partner_places s on s.id = o.store_id
    left join lateral (select x.kind, x.description from public.custom_requests x
                       where x.order_id = o.id order by x.id desc limit 1) rq on true
    where r in ('admin', 'manager')
       or o.rider_id = auth.uid()
       or (online and o.rider_id is null and o.status in ('pending', 'preparing')
           and o.user_id <> auth.uid()
           and not exists (select 1 from public.order_rejections x
                           where x.order_id = o.id and x.rider_id = auth.uid()))
    order by o.created_at desc
    limit 200;
end;
$$;
revoke all on function public.staff_orders() from public, anon;
grant execute on function public.staff_orders() to authenticated;

-- ───────────── Riders hear what a private order is about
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
    -- A private order placed as an order (0037) says what to buy.
    is_request := new.request_kind is not null;
    body_en := case when is_request then left(new.request_text, 80)
                    else 'Order #' || new.id || ' is waiting for a rider' end;
    body_ar := case when is_request then left(new.request_text, 80)
                    else 'الطلب رقم #' || new.id || ' مستني طيار' end;
  end if;
  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  select p.id, 'order',
         case when is_request then 'New private order' else 'New order' end,
         case when is_request then 'طلب خاص جديد' else 'طلب جديد' end,
         body_en, body_ar
  from public.profiles p
  where p.role = 'rider' and p.is_online
    and coalesce(p.account_status, 'active') = 'active'
    and p.id <> new.user_id;
  return new;
end;
$$;
