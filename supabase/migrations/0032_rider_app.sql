-- The rider's app, as reviewed on 6 Dec 2026:
--
-- 1. Online / offline. Only online riders see open orders and requests,
--    are told about new ones, and may take them. Riders working when this
--    runs stay online, so the app in the shops (1.0.7, without the switch)
--    keeps working; new riders start offline.
-- 2. A price only before taking the order. An online rider may take an
--    open order for a higher price: the order is held for them while the
--    customer answers (a card in the chat and on the tracking page, and a
--    notification). The customer has 10 minutes; after that, or when the
--    rider withdraws, the price is declined and the order is open again.
--    Nothing waits forever: an open price that is 10 minutes old is
--    declined the next time anyone reads or acts on orders (there is no
--    cron here). Old prices close as "declined", the status the apps in the
--    shops know.
--    The raise is capped like the raise on a private request (0025).
-- 3. After taking the order the price no longer moves: re-pricing from
--    where the rider stands and recording a payment are refused. The
--    payment is recorded at delivery from the method the customer chose
--    (ledger_on_delivery, 0025).
-- 4. A photo when delivering (the app asks for it; the database keeps it
--    optional for the app in the shops) kept apart from the pickup photo.
-- 5. Riders rate customers (1-5) after delivering. Riders see the
--    customer's rating before taking an order, and every rating they gave
--    and got.
-- 6. A rider shops as a customer too: they never see, take or price their
--    own order or request.
-- 7. The open order shows where to pick it up (the store when it has one),
--    the kind of order with the store's picture, and the request's text.
--
-- Safe to run more than once.

-- ───────────── 1. Online / offline
do $$
begin
  if not exists (select 1 from information_schema.columns
                 where table_schema = 'public' and table_name = 'profiles'
                   and column_name = 'is_online') then
    alter table public.profiles add column is_online boolean not null default false;
    update public.profiles set is_online = true where role = 'rider';
  end if;
end;
$$;

create or replace function public.rider_is_online() returns boolean
language sql stable security definer set search_path = '' as $$
  select coalesce((select p.is_online from public.profiles p
                   where p.id = auth.uid() and p.role = 'rider'), false);
$$;
revoke all on function public.rider_is_online() from public, anon;
grant execute on function public.rider_is_online() to authenticated;

create or replace function public.rider_set_online(online boolean) returns boolean
language plpgsql security definer set search_path = '' as $$
declare me public.profiles%rowtype;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.role is distinct from 'rider' then raise exception 'not allowed'; end if;
  if rider_set_online.online and coalesce(me.account_status, 'active') <> 'active' then
    raise exception 'account suspended';
  end if;
  update public.profiles set is_online = coalesce(rider_set_online.online, false) where id = me.id;
  return coalesce(rider_set_online.online, false);
end;
$$;
revoke all on function public.rider_set_online(boolean) from public, anon;
grant execute on function public.rider_set_online(boolean) to authenticated;

-- ───────────── 5. Riders rate customers
create table if not exists public.customer_ratings (
  order_id bigint primary key references public.orders (id) on delete cascade,
  customer_id uuid not null references public.profiles (id) on delete cascade,
  rider_id uuid not null references public.profiles (id) on delete cascade,
  stars int not null check (stars between 1 and 5),
  created_at timestamptz not null default now()
);
create index if not exists customer_ratings_customer on public.customer_ratings (customer_id);
create index if not exists customer_ratings_rider on public.customer_ratings (rider_id, created_at);
alter table public.customer_ratings enable row level security;
drop policy if exists "ratings seen by their rider" on public.customer_ratings;
create policy "ratings seen by their rider" on public.customer_ratings
  for select to authenticated using (rider_id = auth.uid() or public.is_admin());

create or replace function public.customer_average(customer uuid) returns numeric
language sql stable security definer set search_path = '' as $$
  select round(avg(c.stars)::numeric, 1) from public.customer_ratings c
  where c.customer_id = customer_average.customer;
$$;
revoke all on function public.customer_average(uuid) from public, anon, authenticated;

create or replace function public.rider_rate_customer(order_id bigint, stars int) returns void
language plpgsql security definer set search_path = '' as $$
declare o public.orders%rowtype;
begin
  if rider_rate_customer.stars is null or rider_rate_customer.stars not between 1 and 5 then
    raise exception 'invalid rating';
  end if;
  select * into o from public.orders x where x.id = rider_rate_customer.order_id;
  if o.id is null or o.rider_id is distinct from auth.uid() or o.status <> 'delivered' then
    raise exception 'not allowed';
  end if;
  insert into public.customer_ratings (order_id, customer_id, rider_id, stars)
  values (o.id, o.user_id, o.rider_id, rider_rate_customer.stars)
  on conflict on constraint customer_ratings_pkey
  do update set stars = excluded.stars, created_at = now();
end;
$$;
revoke all on function public.rider_rate_customer(bigint, int) from public, anon;
grant execute on function public.rider_rate_customer(bigint, int) to authenticated;

-- Every rating the rider got (from customers, on orders) and gave.
create or replace function public.rider_ratings()
returns table (direction text, order_id bigint, stars int, other_name text, rated_at timestamptz)
language plpgsql stable security definer set search_path = '' as $$
begin
  if public.my_role() <> 'rider' then raise exception 'not allowed'; end if;
  return query
    select t.direction, t.order_id, t.stars, t.other_name, t.rated_at from (
      select 'received'::text as direction, o.id as order_id, o.rating as stars,
             coalesce(p.full_name, '') as other_name,
             coalesce(o.delivered_at, o.created_at) as rated_at
      from public.orders o
      left join public.profiles p on p.id = o.user_id
      where o.rider_id = auth.uid() and o.rating is not null
      union all
      select 'given'::text, c.order_id, c.stars, coalesce(p.full_name, ''), c.created_at
      from public.customer_ratings c
      left join public.profiles p on p.id = c.customer_id
      where c.rider_id = auth.uid()
    ) t
    order by t.rated_at desc
    limit 200;
end;
$$;
revoke all on function public.rider_ratings() from public, anon;
grant execute on function public.rider_ratings() to authenticated;

-- ───────────── 2. A price before taking the order
-- Closes one open price: declined in the table and on the chat card, the
-- order opened again when it was held for the rider, and both sides told.
-- why: 'expired' (10 minutes passed) or 'withdrawn' (the rider took it back).
create or replace function public.close_price_change(change_id bigint, why text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  c public.price_changes%rowtype;
  o public.orders%rowtype;
begin
  select * into c from public.price_changes x where x.id = close_price_change.change_id for update;
  if c.id is null or c.status <> 'pending' then return; end if;
  select * into o from public.orders x where x.id = c.order_id for update;

  update public.price_changes x set status = 'declined', decided_at = now() where x.id = c.id;
  update public.order_messages m
  set body = left(c.id || '|' || c.old_total_piasters || '|' || c.new_total_piasters || '|declined|' || c.reason, 1000)
  where m.id = c.message_id;

  if c.kind = 'claim_fee' and o.rider_id = c.rider_id and o.extra_fee_status = 'proposed'
     and o.status in ('pending', 'preparing') then
    update public.orders x
    set extra_fee_status = 'declined', extra_fee_piasters = 0, rider_step = null,
        rider_id = null, rider_name = null, rider_phone = null, rider_image_url = null
    where x.id = o.id;
  end if;

  if close_price_change.why = 'withdrawn' then
    insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
    values (o.user_id, 'order', o.id,
            'The rider withdrew the price', 'الطيار سحب عرض السعر',
            'Order #' || o.id || ' keeps its price', 'الطلب رقم #' || o.id || ' بسعره زي ما هو');
  else
    insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
    values (o.user_id, 'order', o.id,
            'The new price expired', 'عرض السعر الجديد خلص وقته',
            'Order #' || o.id || ' keeps its price', 'الطلب رقم #' || o.id || ' بسعره زي ما هو'),
           (c.rider_id, 'order', o.id,
            'Your price expired', 'عرض سعرك خلص وقته',
            'The customer did not answer on order #' || o.id,
            'العميل مردّش على الطلب رقم #' || o.id);
  end if;
end;
$$;
revoke all on function public.close_price_change(bigint, text) from public, anon, authenticated;

create or replace function public.expire_price_offers() returns void
language plpgsql security definer set search_path = '' as $$
declare c record;
begin
  for c in select x.id from public.price_changes x
           where x.status = 'pending' and x.created_at < now() - interval '10 minutes'
           for update skip locked
  loop
    perform public.close_price_change(c.id, 'expired');
  end loop;
end;
$$;
revoke all on function public.expire_price_offers() from public, anon, authenticated;

-- The rider takes an open order for its price plus [extra_piasters]. The
-- order is held for them until the customer answers (10 minutes at most).
create or replace function public.rider_offer_price(order_id bigint, extra_piasters int)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  me public.profiles%rowtype;
  cfg public.app_settings;
  o public.orders%rowtype;
  extra int := coalesce(rider_offer_price.extra_piasters, 0);
  new_id bigint;
  msg bigint;
begin
  perform public.expire_price_offers();
  select * into me from public.profiles where id = auth.uid();
  if me.role is distinct from 'rider' then raise exception 'not allowed'; end if;
  if not me.is_online then raise exception 'rider is offline'; end if;
  select * into cfg from public.app_settings limit 1;
  if extra < 100 then raise exception 'invalid price'; end if;
  if extra > greatest(cfg.max_delivery_fee_piasters, 1000) then raise exception 'raise is too high'; end if;

  update public.orders x
  set rider_id = me.id,
      rider_name = nullif(me.full_name, ''),
      rider_phone = nullif(me.phone, ''),
      rider_image_url = nullif(me.avatar_url, ''),
      rider_rating = public.rider_average(me.id),
      rider_step = 'accepted',
      extra_fee_piasters = extra,
      extra_fee_status = 'proposed'
  where x.id = rider_offer_price.order_id
    and x.rider_id is null
    and x.status in ('pending', 'preparing')
    and x.user_id <> me.id
    and not exists (select 1 from public.order_rejections r
                    where r.order_id = x.id and r.rider_id = me.id)
  returning * into o;
  if o.id is null then raise exception 'order is no longer available'; end if;

  insert into public.price_changes (order_id, rider_id, kind, old_total_piasters, new_total_piasters, reason)
  values (o.id, me.id, 'claim_fee', o.total_piasters, o.total_piasters + extra, '')
  returning id into new_id;
  insert into public.order_messages (order_id, sender_id, body, kind)
  values (o.id, me.id,
          new_id || '|' || o.total_piasters || '|' || (o.total_piasters + extra) || '|pending|',
          'price')
  returning id into msg;
  update public.price_changes x set message_id = msg where x.id = new_id;

  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (o.user_id, 'order', o.id,
          'A rider will take your order for ' || public.egp(o.total_piasters + extra) || ' EGP',
          'طيار هياخد طلبك بـ ' || public.egp(o.total_piasters + extra) || ' ج.م',
          'Accept or decline within 10 minutes. Order #' || o.id,
          'وافق أو ارفض خلال 10 دقايق. الطلب رقم #' || o.id);
  return new_id;
end;
$$;
revoke all on function public.rider_offer_price(bigint, int) from public, anon;
grant execute on function public.rider_offer_price(bigint, int) to authenticated;

create or replace function public.rider_withdraw_price(order_id bigint) returns void
language plpgsql security definer set search_path = '' as $$
declare pending bigint;
begin
  select c.id into pending from public.price_changes c
  where c.order_id = rider_withdraw_price.order_id and c.status = 'pending'
    and c.rider_id = auth.uid();
  if pending is null then raise exception 'no open price'; end if;
  perform public.close_price_change(pending, 'withdrawn');
end;
$$;
revoke all on function public.rider_withdraw_price(bigint) from public, anon;
grant execute on function public.rider_withdraw_price(bigint) to authenticated;

-- As in 0020, refusing a price that closed or ran out, and writing the
-- taken step into the chat when the customer accepts a rider's price.
create or replace function public.customer_respond_price(change_id bigint, accept boolean)
returns void language plpgsql security definer set search_path = '' as $$
declare
  c public.price_changes%rowtype;
  o public.orders%rowtype;
  answer text := case when customer_respond_price.accept then 'accepted' else 'declined' end;
begin
  perform public.expire_price_offers();
  select * into c from public.price_changes where id = customer_respond_price.change_id for update;
  select * into o from public.orders where id = c.order_id for update;
  if c.id is null or o.user_id is distinct from auth.uid() then raise exception 'not allowed'; end if;
  if c.status <> 'pending' then raise exception 'price is no longer open'; end if;

  update public.price_changes set status = answer, decided_at = now() where id = c.id;
  update public.order_messages
  set body = left(c.id || '|' || c.old_total_piasters || '|' || c.new_total_piasters || '|' || answer || '|' || c.reason, 1000)
  where id = c.message_id;

  if c.kind = 'claim_fee' then
    if accept then
      update public.orders x
      set extra_fee_status = 'accepted', total_piasters = c.new_total_piasters
      where x.id = o.id;
      insert into public.order_messages (order_id, body, kind) values (o.id, 'accepted', 'step');
    else
      update public.orders x
      set extra_fee_status = 'declined', extra_fee_piasters = 0, rider_step = null,
          rider_id = null, rider_name = null, rider_phone = null, rider_image_url = null
      where x.id = o.id;
    end if;
  elsif accept then
    update public.orders x set total_piasters = c.new_total_piasters where x.id = o.id;
  end if;

  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (
    c.rider_id, 'order', o.id,
    case when accept then 'The customer accepted your price' else 'The customer declined your price' end,
    case when accept then 'العميل وافق على السعر' else 'العميل رفض السعر' end,
    'Order #' || o.id || ': ' || public.egp(c.new_total_piasters) || ' EGP',
    'الطلب رقم #' || o.id || ': ' || public.egp(c.new_total_piasters) || ' ج.م'
  );
end;
$$;
revoke all on function public.customer_respond_price(bigint, boolean) from public, anon;
grant execute on function public.customer_respond_price(bigint, boolean) to authenticated;

-- As in 0025, for online riders only and never their own order.
create or replace function public.rider_claim_order(order_id bigint, extra_fee_piasters int default 0)
returns void language plpgsql security definer set search_path = '' as $$
declare
  me public.profiles%rowtype;
  customer uuid;
begin
  perform public.expire_price_offers();
  select * into me from public.profiles where id = auth.uid();
  if me.role is distinct from 'rider' then raise exception 'not allowed'; end if;
  if not me.is_online then raise exception 'rider is offline'; end if;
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
    and o.user_id <> me.id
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
revoke all on function public.rider_claim_order(bigint, int) from public, anon;
grant execute on function public.rider_claim_order(bigint, int) to authenticated;

-- ───────────── 3. The price stays once the order is taken
create or replace function public.rider_request_reprice(
  order_id bigint, lat double precision, lng double precision
) returns int
language plpgsql security definer set search_path = '' as $$
begin
  raise exception 'the price is set before taking the order';
end;
$$;

create or replace function public.rider_record_payment(
  order_id bigint, method text, amount_piasters int, reference text default ''
) returns bigint
language plpgsql security definer set search_path = '' as $$
begin
  raise exception 'payments are recorded at delivery';
end;
$$;

-- ───────────── 4. The delivery photo
alter table public.orders add column if not exists delivery_photo_url text;

-- As in 0023: closes old prices first, and a photo sent with "delivered"
-- is the delivery photo.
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

-- ───────────── 7. What the rider and the admin see
-- As in 0028, plus: open orders only for online riders and never their
-- own; the store as the pickup point when the order has no other; the
-- kind of order, the store's picture and English name, the request's
-- text, the customer's rating, and when an open price runs out. It closes
-- old prices first, so it is no longer "stable".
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
  request_text text, customer_rating numeric, customer_ratings int, price_expires_at timestamptz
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
           coalesce(rq.kind, case when o.store_id is not null then 'restaurant' else 'market' end),
           coalesce(rq.description, ''),
           public.customer_average(o.user_id),
           (select count(*)::int from public.customer_ratings cr where cr.customer_id = o.user_id),
           (select c.created_at + interval '10 minutes' from public.price_changes c
             where c.order_id = o.id and c.status = 'pending')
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

-- As in 0029, for online riders only, never their own request, and with
-- who asked and their rating.
drop function if exists public.open_requests();
create or replace function public.open_requests()
returns table (id bigint, description text, pickup_label text, pickup_lat double precision,
               pickup_lng double precision, drop_label text, drop_lat double precision,
               drop_lng double precision, created_at timestamptz, my_offer_piasters int, offers int,
               distance_km double precision, delivery_piasters int, my_extra_piasters int,
               kind text, payment_method text, customer_name text, customer_rating numeric,
               customer_ratings int)
language plpgsql stable security definer set search_path = '' as $$
begin
  if public.my_role() <> 'rider' then raise exception 'not allowed'; end if;
  if not public.rider_is_online() then return; end if;
  return query
    select r.id, r.description, r.pickup_label, r.pickup_lat, r.pickup_lng,
           coalesce(a.street || ', ' || a.city, ''), a.lat, a.lng, r.created_at,
           (select o.items_piasters + o.delivery_piasters + o.extra_piasters from public.request_offers o
             where o.request_id = r.id and o.rider_id = auth.uid()),
           (select count(*)::int from public.request_offers o where o.request_id = r.id),
           q.km, q.fee,
           (select o.extra_piasters from public.request_offers o
             where o.request_id = r.id and o.rider_id = auth.uid()),
           r.kind, r.payment_method,
           coalesce(p.full_name, ''),
           public.customer_average(r.user_id),
           (select count(*)::int from public.customer_ratings cr where cr.customer_id = r.user_id)
    from public.custom_requests r
    left join public.addresses a on a.id = r.address_id
    left join public.profiles p on p.id = r.user_id
    left join lateral public.delivery_parts(null, r.pickup_lat, r.pickup_lng, r.address_id) q on true
    where r.status = 'open' and r.user_id <> auth.uid()
    order by r.created_at desc limit 100;
end;
$$;
revoke all on function public.open_requests() from public, anon;
grant execute on function public.open_requests() to authenticated;

-- As in 0025, and the rider must be online and not pricing their own
-- request.
create or replace function public.price_request_offer() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  r public.custom_requests%rowtype;
  cfg public.app_settings;
  fee int;
begin
  select * into r from public.custom_requests where id = new.request_id;
  if r.user_id = new.rider_id then raise exception 'not allowed'; end if;
  if not coalesce((select p.is_online from public.profiles p where p.id = new.rider_id), false) then
    raise exception 'rider is offline';
  end if;
  select * into cfg from public.app_settings limit 1;
  select p.fee into fee from public.delivery_parts(null, r.pickup_lat, r.pickup_lng, r.address_id) p;
  if fee is not null then new.delivery_piasters := fee; end if;
  if new.extra_piasters > greatest(cfg.max_delivery_fee_piasters, 1000) then
    raise exception 'raise is too high';
  end if;
  return new;
end;
$$;

-- As in 0025: only online, active riders hear about new work, and never
-- about their own.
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
  where p.role = 'rider' and p.is_online
    and coalesce(p.account_status, 'active') = 'active'
    and p.id <> new.user_id;
  return new;
end;
$$;
