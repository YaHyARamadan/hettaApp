-- Security hardening.
--  * Promo codes are no longer listable by clients: a signed-in user can only
--    check one code they already know, through promo_percent().
--  * place_order rejects absurd carts (item count, quantity, bad ids) instead
--    of trusting the client.

drop policy if exists "active promo codes are readable" on public.promo_codes;

create function public.promo_percent(code text) returns int
language sql security definer set search_path = '' stable as $$
  select percent_off from public.promo_codes
  where public.promo_codes.code = upper(trim(promo_percent.code)) and active;
$$;

revoke all on function public.promo_percent(text) from public, anon;
grant execute on function public.promo_percent(text) to authenticated;

create or replace function public.place_order(
  items jsonb,
  address_id uuid,
  payment_method_id text,
  promo_code text default null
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
  promo_percent int;
  qty int;
  addr public.addresses;
  method_type text;
begin
  if uid is null then
    raise exception 'not signed in';
  end if;
  if jsonb_typeof(items) <> 'array' or jsonb_array_length(items) = 0 then
    raise exception 'empty order';
  end if;
  if jsonb_array_length(items) > 50 then
    raise exception 'too many items';
  end if;

  select * into addr from public.addresses a
  where a.id = place_order.address_id and a.user_id = uid;
  if not found then
    raise exception 'unknown address';
  end if;

  select type into method_type from public.payment_methods
  where id = place_order.payment_method_id and active;
  if method_type is null then
    raise exception 'unknown payment method';
  end if;

  insert into public.orders (
    user_id, address_id, address_text, payment_method,
    subtotal_piasters, delivery_fee_piasters, total_piasters,
    rider_name, rider_phone, rider_rating
  ) values (
    uid, addr.id, addr.street || ', ' || addr.city, method_type,
    0, 0, 0, 'Ahmed Mohamed', '+201000000000', 4.9
  ) returning id into new_order_id;

  for item in select * from jsonb_array_elements(items) loop
    qty := (item ->> 'quantity')::int;
    if qty is null or qty < 1 or qty > 99 then
      raise exception 'invalid quantity';
    end if;

    select * into p from public.products where id = item ->> 'product_id';
    if not found then
      raise exception 'unknown product %', item ->> 'product_id';
    end if;

    unit_price := p.price_piasters;
    size_row := null;
    if item ? 'size_id' and item ->> 'size_id' is not null then
      select * into size_row from public.product_options
      where id = item ->> 'size_id' and product_id = p.id and kind = 'size';
      if not found then
        raise exception 'unknown size';
      end if;
      unit_price := unit_price + size_row.price_delta_piasters;
    end if;

    select coalesce(string_agg(o.name_en, ', '), ''), coalesce(sum(o.price_delta_piasters), 0)
    into addon_names, addon_total
    from public.product_options o
    where o.product_id = p.id and o.kind = 'addon'
      and o.id in (select jsonb_array_elements_text(coalesce(item -> 'addon_ids', '[]'::jsonb)));
    unit_price := unit_price + addon_total;

    insert into public.order_items (
      order_id, product_id, name, image_url, size_name, add_on_names,
      quantity, unit_price_piasters
    ) values (
      new_order_id, p.id, p.name_en, p.image_url, coalesce(size_row.name_en, ''),
      addon_names, qty, unit_price
    );
    subtotal := subtotal + unit_price * qty;
  end loop;

  fee := case when subtotal >= 30000 then 0 else 2000 end;
  if promo_code is not null then
    select percent_off into promo_percent from public.promo_codes
    where code = upper(trim(promo_code)) and active;
    discount := coalesce(subtotal * promo_percent / 100, 0);
  end if;

  update public.orders
  set subtotal_piasters = subtotal,
      delivery_fee_piasters = fee,
      discount_piasters = discount,
      total_piasters = subtotal + fee - discount
  where id = new_order_id;

  return new_order_id;
end;
$$;
