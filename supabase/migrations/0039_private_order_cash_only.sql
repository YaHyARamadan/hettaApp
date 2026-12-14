-- A private order is paid in cash: the rider buys the items with their own
-- money and collects the receipt's price plus the delivery at the door. An
-- order paid ahead (card, wallet, transfer) would leave the rider unpaid
-- for the items, since only the delivery is known when it is placed.
-- Same function as 0037 with the cash check added.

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
  -- The rider pays the shop up front and collects it all at the door.
  if method_type <> 'cash' then raise exception 'private orders are cash only'; end if;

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
