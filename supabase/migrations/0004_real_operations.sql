-- Real operations: settings in the database instead of numbers in the app,
-- no payment method that charges nothing, an admin-only way to move orders
-- along, membership, and live order updates.

-- ───────────────── Payment: only cash works until a provider is wired ──────
update public.payment_methods set active = false where id in ('card', 'wallet');

-- ───────────────── Settings ─────────────────
create table public.app_settings (
  id boolean primary key default true check (id),
  delivery_fee_piasters int not null default 2000 check (delivery_fee_piasters >= 0),
  free_delivery_from_piasters int not null default 30000 check (free_delivery_from_piasters >= 0),
  eta_minutes int not null default 30 check (eta_minutes > 0),
  support_phone text not null default '',
  support_email text not null default '',
  support_whatsapp text not null default ''
);
insert into public.app_settings default values;
alter table public.app_settings enable row level security;
create policy "settings are public" on public.app_settings for select using (true);

-- ───────────────── Profile flags the user must never set ─────────────────
alter table public.profiles
  add column if not exists is_plus boolean not null default false,
  add column if not exists is_admin boolean not null default false;

-- A signed-in user edits only their own name, phone, city and photo. The
-- sign-up trigger creates the row.
revoke insert, update on public.profiles from authenticated;
grant update (full_name, phone, city, avatar_url) on public.profiles to authenticated;

-- ───────────────── place_order reads the settings, invents no rider ──────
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
  cfg public.app_settings;
  member boolean;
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

  select * into cfg from public.app_settings limit 1;
  select coalesce(is_plus, false) into member from public.profiles where id = uid;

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
    subtotal_piasters, delivery_fee_piasters, total_piasters, eta_minutes
  ) values (
    uid, addr.id, addr.street || ', ' || addr.city, method_type,
    0, 0, 0, cfg.eta_minutes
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

  fee := case
    when member or subtotal >= cfg.free_delivery_from_piasters then 0
    else cfg.delivery_fee_piasters
  end;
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

  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  values (
    uid, 'order', 'Order placed', 'تم استلام طلبك',
    'We are preparing order #' || new_order_id || '.',
    'بنجهز طلبك رقم #' || new_order_id || '.'
  );

  return new_order_id;
end;
$$;

-- ───────────────── Moving an order along (admin only) ─────────────────
create function public.set_order_status(
  order_id bigint,
  new_status text,
  rider_name text default null,
  rider_phone text default null,
  rider_rating numeric default null
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  owner uuid;
begin
  if not exists (
    select 1 from public.profiles p where p.id = auth.uid() and p.is_admin
  ) then
    raise exception 'not allowed';
  end if;
  if new_status not in ('pending', 'preparing', 'onTheWay', 'delivered', 'cancelled') then
    raise exception 'invalid status';
  end if;

  update public.orders o
  set status = new_status,
      rider_name = coalesce(set_order_status.rider_name, o.rider_name),
      rider_phone = coalesce(set_order_status.rider_phone, o.rider_phone),
      rider_rating = coalesce(set_order_status.rider_rating, o.rider_rating)
  where o.id = set_order_status.order_id
  returning o.user_id into owner;
  if owner is null then
    raise exception 'unknown order';
  end if;

  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  values (
    owner, 'order',
    case new_status
      when 'preparing' then 'Preparing your order'
      when 'onTheWay' then 'Your order is on the way'
      when 'delivered' then 'Order delivered'
      when 'cancelled' then 'Order cancelled'
      else 'Order update' end,
    case new_status
      when 'preparing' then 'بنجهز طلبك'
      when 'onTheWay' then 'طلبك في الطريق'
      when 'delivered' then 'تم توصيل طلبك'
      when 'cancelled' then 'تم إلغاء طلبك'
      else 'تحديث على طلبك' end,
    'Order #' || order_id, 'الطلب رقم #' || order_id
  );
end;
$$;

revoke all on function public.set_order_status(bigint, text, text, text, numeric) from public, anon;
grant execute on function public.set_order_status(bigint, text, text, text, numeric) to authenticated;

-- A customer may cancel their own order until it is on the way.
create function public.cancel_order(order_id bigint) returns void
language sql security definer set search_path = '' as $$
  update public.orders
  set status = 'cancelled'
  where id = cancel_order.order_id
    and user_id = auth.uid()
    and status in ('pending', 'preparing');
$$;

revoke all on function public.cancel_order(bigint) from public, anon;
grant execute on function public.cancel_order(bigint) to authenticated;

-- ───────────────── Live order updates ─────────────────
alter publication supabase_realtime add table public.orders;

-- ───────────────── Addresses: set default and delete ─────────────────
create function public.set_default_address(address_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not exists (
    select 1 from public.addresses a
    where a.id = set_default_address.address_id and a.user_id = auth.uid()
  ) then
    raise exception 'unknown address';
  end if;
  update public.addresses set is_default = (id = set_default_address.address_id)
  where user_id = auth.uid();
end;
$$;

revoke all on function public.set_default_address(uuid) from public, anon;
grant execute on function public.set_default_address(uuid) to authenticated;
