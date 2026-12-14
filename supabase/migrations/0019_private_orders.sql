-- Private ("order anything") requests become full orders.
--
-- When the customer accepts a rider's offer the new order starts exactly
-- like a normal one the rider claimed: the rider's step is "accepted", the
-- order chat opens with that step, the rider's rating is on the order and
-- both sides are notified. The customer is also told when a rider answers
-- a request with a price.
--
-- Chat rows gain two kinds used by the next migrations: 'price' (a price
-- change the customer must answer) and 'payment' (money the rider took).
--
-- Safe to run more than once.

alter table public.order_messages drop constraint if exists order_messages_kind_check;
alter table public.order_messages add constraint order_messages_kind_check
  check (kind in ('text', 'step', 'price', 'payment'));

drop function if exists public.accept_request_offer(bigint);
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
  method text := coalesce(nullif(accept_request_offer.payment_method_id, ''), 'cash');
  reference text := nullif(left(trim(coalesce(accept_request_offer.payment_reference, '')), 100), '');
  new_order bigint;
begin
  select * into o from public.request_offers where id = accept_request_offer.offer_id;
  select * into r from public.custom_requests where id = o.request_id;
  if r.id is null or r.user_id <> auth.uid() or r.status <> 'open' or o.status <> 'pending' then
    raise exception 'not allowed';
  end if;
  if not exists (select 1 from public.payment_methods m where m.id = method and m.active) then
    raise exception 'unknown payment method';
  end if;
  select * into rider from public.profiles where id = o.rider_id;
  select * into addr from public.addresses where id = r.address_id;

  insert into public.orders (
    user_id, status, address_id, address_text, payment_method,
    subtotal_piasters, delivery_fee_piasters, discount_piasters, total_piasters,
    rider_id, rider_name, rider_phone, rider_image_url, rider_rating, rider_step,
    pickup_lat, pickup_lng, pickup_label, payment_reference, payment_status
  ) values (
    auth.uid(), 'preparing', r.address_id,
    coalesce(addr.street || ', ' || addr.city, ''), method,
    o.items_piasters, o.delivery_piasters, 0, o.items_piasters + o.delivery_piasters,
    o.rider_id, nullif(rider.full_name, ''), nullif(rider.phone, ''), nullif(rider.avatar_url, ''),
    public.rider_average(o.rider_id), 'accepted',
    r.pickup_lat, r.pickup_lng, r.pickup_label, reference,
    case when method in ('instapay', 'vodafone_cash') and reference is not null
         then 'awaiting_verification' else 'unpaid' end
  ) returning id into new_order;

  insert into public.order_items (order_id, name, quantity, unit_price_piasters)
  values (new_order, left(r.description, 200), 1, o.items_piasters);

  update public.request_offers set status = case when id = o.id then 'accepted' else 'rejected' end
  where request_id = r.id;
  update public.custom_requests set status = 'accepted', order_id = new_order where id = r.id;

  -- The chat opens with the rider's first step, like a claimed order.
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

-- The customer hears about every new price on their request.
create or replace function public.notify_request_offer() returns trigger
language plpgsql security definer set search_path = '' as $$
declare r public.custom_requests%rowtype;
begin
  select * into r from public.custom_requests where id = new.request_id;
  if r.id is null then return new; end if;
  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  values (
    r.user_id, 'order',
    'A rider sent you a price', 'طيار بعتلك سعر',
    left(r.description, 80) || ' · ' || ((new.items_piasters + new.delivery_piasters) / 100.0)::text || ' EGP',
    left(r.description, 80) || ' · ' || ((new.items_piasters + new.delivery_piasters) / 100.0)::text || ' ج.م'
  );
  return new;
end;
$$;
drop trigger if exists request_offers_notify on public.request_offers;
create trigger request_offers_notify after insert on public.request_offers
  for each row execute function public.notify_request_offer();

-- Orders made from requests before this migration get their step too.
update public.orders o set rider_step = 'accepted'
from public.custom_requests r
where r.order_id = o.id and o.rider_step is null and o.rider_id is not null
  and o.status in ('pending', 'preparing');
