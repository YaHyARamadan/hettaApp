-- "Order anything", as reviewed on 6 Dec 2026:
--
-- 1. A request says what kind of errand it is (a restaurant meal, groceries
--    or a parcel), so the rider knows before pricing it.
-- 2. The customer picks how they pay when they write the request, not when
--    they accept a price. A transfer (InstaPay, Vodafone Cash) still sends
--    its reference on acceptance: only then is the total known.
--
-- The drop-off stays a saved address: "another place on the map" saves one
-- first, so pricing, the rider's map and the order keep one source.
--
-- Safe to run more than once.

alter table public.custom_requests
  add column if not exists kind text not null default 'other',
  add column if not exists payment_method text not null default 'cash';

alter table public.custom_requests
  drop constraint if exists custom_requests_kind_check;
alter table public.custom_requests
  add constraint custom_requests_kind_check
    check (kind in ('restaurant', 'market', 'parcel', 'other'));

alter table public.custom_requests
  drop constraint if exists custom_requests_payment_method_fkey;
alter table public.custom_requests
  add constraint custom_requests_payment_method_fkey
    foreign key (payment_method) references public.payment_methods (id);

-- A new request may only name a method the company offers now.
create or replace function public.check_request_payment() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.payment_methods m
                 where m.id = new.payment_method and m.active) then
    raise exception 'unknown payment method';
  end if;
  return new;
end;
$$;
drop trigger if exists custom_requests_payment on public.custom_requests;
create trigger custom_requests_payment
  before insert or update of payment_method on public.custom_requests
  for each row execute function public.check_request_payment();

-- ───────────── Accepting a price: the request's method wins
-- As in 0025, except that the method comes from the request. The argument
-- stays for older apps, which always sent cash.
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
  method text;
  reference text := nullif(left(trim(coalesce(accept_request_offer.payment_reference, '')), 100), '');
  delivery int;
  new_order bigint;
begin
  select * into o from public.request_offers where id = accept_request_offer.offer_id for update;
  select * into r from public.custom_requests where id = o.request_id for update;
  if r.id is null or r.user_id <> auth.uid() or r.status <> 'open' or o.status <> 'pending' then
    raise exception 'not allowed';
  end if;
  method := coalesce(nullif(r.payment_method, ''),
                     nullif(accept_request_offer.payment_method_id, ''), 'cash');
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

-- ───────────── What riders see before pricing: as in 0025, plus the kind
-- of errand and how the customer pays (the rider buys the items first).
drop function if exists public.open_requests();
create or replace function public.open_requests()
returns table (id bigint, description text, pickup_label text, pickup_lat double precision,
               pickup_lng double precision, drop_label text, drop_lat double precision,
               drop_lng double precision, created_at timestamptz, my_offer_piasters int, offers int,
               distance_km double precision, delivery_piasters int, my_extra_piasters int,
               kind text, payment_method text)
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
             where o.request_id = r.id and o.rider_id = auth.uid()),
           r.kind, r.payment_method
    from public.custom_requests r
    left join public.addresses a on a.id = r.address_id
    left join lateral public.delivery_parts(null, r.pickup_lat, r.pickup_lng, r.address_id) q on true
    where r.status = 'open'
    order by r.created_at desc limit 100;
end;
$$;
revoke all on function public.open_requests() from public, anon;
grant execute on function public.open_requests() to authenticated;
