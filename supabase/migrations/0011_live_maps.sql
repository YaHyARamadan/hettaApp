-- Maps for delivery: where the rider is right now, and an optional place the
-- customer wants the order bought from.

alter table public.orders
  add column if not exists pickup_lat double precision check (pickup_lat between -90 and 90),
  add column if not exists pickup_lng double precision check (pickup_lng between -180 and 180),
  add column if not exists pickup_label text not null default '';

create table if not exists public.rider_locations (
  rider_id uuid primary key references public.profiles (id) on delete cascade,
  lat double precision not null check (lat between -90 and 90),
  lng double precision not null check (lng between -180 and 180),
  updated_at timestamptz not null default now()
);
-- Only the functions below touch it.
alter table public.rider_locations enable row level security;

-- The rider's phone reports where it is while delivering.
create or replace function public.rider_update_location(lat double precision, lng double precision)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if public.my_role() <> 'rider' then raise exception 'not allowed'; end if;
  insert into public.rider_locations (rider_id, lat, lng, updated_at)
  values (auth.uid(), rider_update_location.lat, rider_update_location.lng, now())
  on conflict (rider_id) do update
    set lat = excluded.lat, lng = excluded.lng, updated_at = now();
end;
$$;
revoke all on function public.rider_update_location(double precision, double precision) from public, anon;
grant execute on function public.rider_update_location(double precision, double precision) to authenticated;

-- The customer chooses where the order should be bought, before it leaves.
create or replace function public.set_order_pickup(
  order_id bigint, lat double precision, lng double precision, label text
) returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.orders o
  set pickup_lat = set_order_pickup.lat,
      pickup_lng = set_order_pickup.lng,
      pickup_label = left(coalesce(set_order_pickup.label, ''), 200)
  where o.id = set_order_pickup.order_id
    and o.user_id = auth.uid()
    and o.status in ('pending', 'preparing');
  if not found then raise exception 'not allowed'; end if;
end;
$$;
revoke all on function public.set_order_pickup(bigint, double precision, double precision, text) from public, anon;
grant execute on function public.set_order_pickup(bigint, double precision, double precision, text) to authenticated;

-- The map of one order: drop-off, optional pickup and the rider's last
-- position (only while they carry it, and only if fresh). For the customer
-- who ordered, the rider carrying it and admins.
create or replace function public.order_live_map(order_id bigint)
returns table (
  dest_lat double precision, dest_lng double precision,
  pickup_lat double precision, pickup_lng double precision, pickup_label text,
  rider_lat double precision, rider_lng double precision, rider_seen_at timestamptz
)
language plpgsql stable security definer set search_path = '' as $$
declare o public.orders%rowtype;
begin
  select * into o from public.orders where id = order_live_map.order_id;
  if o.id is null then raise exception 'unknown order'; end if;
  if not (o.user_id = auth.uid() or o.rider_id = auth.uid() or public.is_admin()) then
    raise exception 'not allowed';
  end if;
  return query
    select a.lat, a.lng, o.pickup_lat, o.pickup_lng, o.pickup_label,
           l.lat, l.lng, l.updated_at
    from (select 1) one
    left join public.addresses a on a.id = o.address_id
    left join public.rider_locations l
      on l.rider_id = o.rider_id
     and o.status in ('pending', 'preparing', 'onTheWay')
     and l.updated_at > now() - interval '10 minutes';
end;
$$;
revoke all on function public.order_live_map(bigint) from public, anon;
grant execute on function public.order_live_map(bigint) to authenticated;

-- Staff see the pickup point too.
drop function if exists public.staff_orders();
create or replace function public.staff_orders()
returns table (
  id bigint, status text, created_at timestamptz, total_piasters int,
  payment_method text, address_text text, lat double precision, lng double precision,
  customer_name text, customer_phone text, item_count int, rider_id uuid, rider_name text,
  pickup_lat double precision, pickup_lng double precision, pickup_label text
)
language plpgsql stable security definer set search_path = '' as $$
declare r text := public.my_role();
begin
  if r not in ('admin', 'rider') then raise exception 'not allowed'; end if;
  return query
    select o.id, o.status, o.created_at, o.total_piasters, o.payment_method,
           o.address_text, a.lat, a.lng,
           coalesce(p.full_name, ''), coalesce(p.phone, ''),
           coalesce((select sum(i.quantity)::int from public.order_items i where i.order_id = o.id), 0),
           o.rider_id, o.rider_name, o.pickup_lat, o.pickup_lng, o.pickup_label
    from public.orders o
    left join public.addresses a on a.id = o.address_id
    left join public.profiles p on p.id = o.user_id
    where r = 'admin'
       or o.rider_id = auth.uid()
       or (o.rider_id is null and o.status in ('pending', 'preparing'))
    order by o.created_at desc
    limit 200;
end;
$$;
revoke all on function public.staff_orders() from public, anon;
grant execute on function public.staff_orders() to authenticated;
