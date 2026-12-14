-- Payment: cash, card on delivery, InstaPay and Vodafone Cash.
-- Checkout: one call, one transaction (the order, its pickup shop and the
-- transfer reference together), so a failure can never leave half an order
-- that a retry then duplicates.

-- ───────────── Methods
alter table public.payment_methods drop constraint if exists payment_methods_type_check;
alter table public.payment_methods add constraint payment_methods_type_check
  check (type in ('cash', 'card', 'wallet', 'instapay', 'vodafone_cash'));

-- Where the customer sends a transfer: the InstaPay address or the Vodafone
-- Cash number. Set it from the SQL editor, for example:
--   update public.payment_methods set account = '010xxxxxxxx' where id = 'vodafone_cash';
--   update public.payment_methods set account = 'hetta@instapay' where id = 'instapay';
alter table public.payment_methods add column if not exists account text not null default '';

-- The public may read the account to pay into it.
drop policy if exists "active payment methods are public" on public.payment_methods;
create policy "active payment methods are public" on public.payment_methods
  for select using (active);

insert into public.payment_methods (id, type, sort, active) values
  ('cash', 'cash', 1, true),
  ('card', 'card', 2, true),
  ('instapay', 'instapay', 3, true),
  ('vodafone_cash', 'vodafone_cash', 4, true)
on conflict (id) do update set type = excluded.type, sort = excluded.sort, active = true;
update public.payment_methods set active = false where id = 'wallet';

-- ───────────── Orders remember how they are paid
alter table public.orders drop constraint if exists orders_payment_method_check;
alter table public.orders add constraint orders_payment_method_check
  check (payment_method in ('cash', 'card', 'wallet', 'instapay', 'vodafone_cash'));
alter table public.orders
  add column if not exists payment_reference text,
  add column if not exists payment_status text not null default 'unpaid';
alter table public.orders drop constraint if exists orders_payment_status_check;
alter table public.orders add constraint orders_payment_status_check
  check (payment_status in ('unpaid', 'awaiting_verification', 'paid'));

-- ───────────── One call places the whole order
create or replace function public.place_order_v2(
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
  new_id bigint;
  method_type text;
  reference text := nullif(left(trim(coalesce(place_order_v2.payment_reference, '')), 100), '');
  is_transfer boolean;
begin
  select m.type into method_type from public.payment_methods m
  where m.id = place_order_v2.payment_method_id and m.active;
  if method_type is null then raise exception 'unknown payment method'; end if;

  is_transfer := method_type in ('instapay', 'vodafone_cash');
  if is_transfer and (reference is null or length(reference) < 4) then
    raise exception 'payment reference required';
  end if;

  -- Prices, address, store and items: the same checks as before.
  new_id := public.place_order(
    place_order_v2.items,
    place_order_v2.address_id,
    place_order_v2.payment_method_id,
    place_order_v2.promo_code
  );

  update public.orders o
  set payment_reference = reference,
      payment_status = case when is_transfer then 'awaiting_verification' else 'unpaid' end
  where o.id = new_id;

  if place_order_v2.pickup_lat is not null and place_order_v2.pickup_lng is not null then
    perform public.set_order_pickup(
      new_id, place_order_v2.pickup_lat, place_order_v2.pickup_lng, place_order_v2.pickup_label
    );
  end if;

  -- The rider and the admin read the order chat: the transfer shows there.
  if is_transfer then
    insert into public.order_messages (order_id, body)
    values (
      new_id,
      case method_type when 'instapay' then 'InstaPay' else 'Vodafone Cash' end
        || ' · ' || reference
    );
  end if;

  return new_id;
end;
$$;

revoke all on function public.place_order_v2(jsonb, uuid, text, text, text, double precision, double precision, text) from public, anon;
grant execute on function public.place_order_v2(jsonb, uuid, text, text, text, double precision, double precision, text) to authenticated;
