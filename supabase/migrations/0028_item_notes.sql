-- 0028: notes on each product of an order, and the rating only the admin sets
-- (review meeting, 6 Dec 2026). Adds a column and replaces three functions with
-- the same signatures; no row is changed or removed. Safe to run more than once.

-- ───────────── A note per product ("no onions")
alter table public.order_items
  add column if not exists note text not null default '';
alter table public.order_items drop constraint if exists order_items_note_check;
alter table public.order_items add constraint order_items_note_check
  check (char_length(note) <= 200);

-- Placing an order: as in 0026, then each item's note is saved.
create or replace function public.place_order_v4(
  items jsonb,
  address_id uuid,
  payment_method_id text,
  promo_code text default null,
  payment_reference text default null,
  pickup_lat double precision default null,
  pickup_lng double precision default null,
  pickup_label text default null,
  use_credit boolean default false
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  new_id bigint;
  o public.orders%rowtype;
  available int;
  used int;
begin
  new_id := public.place_order_v3(items, address_id, payment_method_id, promo_code,
                                  payment_reference, pickup_lat, pickup_lng, pickup_label);

  -- Each item's note ("no onions"), matched to its line by position: the
  -- lines were written in the order of the items.
  update public.order_items oi
  set note = left(trim(x.item ->> 'note'), 200)
  from (select item, ord from jsonb_array_elements(items) with ordinality as t(item, ord)) x,
       (select i.id, row_number() over (order by i.id) as rn
        from public.order_items i where i.order_id = new_id) r
  where oi.id = r.id and r.rn = x.ord
    and coalesce(trim(x.item ->> 'note'), '') <> '';
  if not coalesce(place_order_v4.use_credit, false) then return new_id; end if;

  -- One spender at a time per customer.
  perform pg_advisory_xact_lock(hashtext('credit:' || auth.uid()::text));
  available := public.credit_balance(auth.uid());
  select * into o from public.orders x where x.id = new_id for update;
  used := least(greatest(available, 0), o.total_piasters);
  if used <= 0 then return new_id; end if;

  update public.orders x
  set credit_piasters = used, total_piasters = x.total_piasters - used
  where x.id = new_id;
  insert into public.customer_credits (user_id, amount_piasters, kind, order_id, note)
  values (auth.uid(), -used, 'spent', new_id, 'Order #' || new_id);
  -- A plain line like the InstaPay one: 'payment' messages are ledger rows.
  insert into public.order_messages (order_id, body)
  values (new_id, 'Hetta credit · ' || public.egp(used) || ' EGP');
  return new_id;
end;
$$;
revoke all on function public.place_order_v4(jsonb, uuid, text, text, text, double precision, double precision, text, boolean) from public, anon;
grant execute on function public.place_order_v4(jsonb, uuid, text, text, text, double precision, double precision, text, boolean) to authenticated;

-- What the rider and the admin see: as in 0025, each item now with its note.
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
                        'add_ons', i.add_on_names, 'unit_piasters', i.unit_price_piasters,
                        'note', i.note)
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

-- ───────────── Only the admin sets a place's rating
-- A store's owner may edit their page (0014), but not their own stars.
create or replace function public.keep_place_rating() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  -- auth.uid() is null in the SQL editor and for the server itself.
  if new.rating is distinct from old.rating
     and auth.uid() is not null and not public.is_admin() then
    new.rating := old.rating;
  end if;
  return new;
end;
$$;
drop trigger if exists partner_places_keep_rating on public.partner_places;
create trigger partner_places_keep_rating before update on public.partner_places
  for each row execute function public.keep_place_rating();
