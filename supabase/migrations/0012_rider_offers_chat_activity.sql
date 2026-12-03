-- Riders accept (optionally asking an extra fee the customer must approve)
-- or reject an order; customers and riders chat per order; every change to
-- an order is logged for the admin.

-- ───────────── Extra fee and rejections
alter table public.orders
  add column if not exists extra_fee_piasters int not null default 0 check (extra_fee_piasters >= 0),
  add column if not exists extra_fee_status text not null default 'none'
    check (extra_fee_status in ('none', 'proposed', 'accepted', 'declined'));

create table if not exists public.order_rejections (
  order_id bigint not null references public.orders (id) on delete cascade,
  rider_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (order_id, rider_id)
);
alter table public.order_rejections enable row level security;

drop function if exists public.rider_claim_order(bigint);
create or replace function public.rider_claim_order(order_id bigint, extra_fee_piasters int default 0)
returns void language plpgsql security definer set search_path = '' as $$
declare me public.profiles%rowtype;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.role is distinct from 'rider' then raise exception 'not allowed'; end if;
  if coalesce(rider_claim_order.extra_fee_piasters, 0) not between 0 and 100000 then
    raise exception 'invalid fee';
  end if;
  update public.orders o
  set rider_id = me.id,
      rider_name = nullif(me.full_name, ''),
      rider_phone = nullif(me.phone, ''),
      rider_image_url = nullif(me.avatar_url, ''),
      extra_fee_piasters = coalesce(rider_claim_order.extra_fee_piasters, 0),
      extra_fee_status = case when coalesce(rider_claim_order.extra_fee_piasters, 0) > 0
                              then 'proposed' else 'none' end
  where o.id = rider_claim_order.order_id
    and o.rider_id is null
    and o.status in ('pending', 'preparing')
    and not exists (select 1 from public.order_rejections r
                    where r.order_id = o.id and r.rider_id = me.id);
  if not found then raise exception 'order is no longer available'; end if;
end;
$$;
revoke all on function public.rider_claim_order(bigint, int) from public, anon;
grant execute on function public.rider_claim_order(bigint, int) to authenticated;

create or replace function public.rider_reject_order(order_id bigint)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if public.my_role() <> 'rider' then raise exception 'not allowed'; end if;
  insert into public.order_rejections (order_id, rider_id)
  values (rider_reject_order.order_id, auth.uid())
  on conflict do nothing;
end;
$$;
revoke all on function public.rider_reject_order(bigint) from public, anon;
grant execute on function public.rider_reject_order(bigint) to authenticated;

-- The customer answers the rider's extra fee.
create or replace function public.customer_respond_fee(order_id bigint, accept boolean)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if accept then
    update public.orders o
    set extra_fee_status = 'accepted',
        total_piasters = o.total_piasters + o.extra_fee_piasters
    where o.id = customer_respond_fee.order_id
      and o.user_id = auth.uid() and o.extra_fee_status = 'proposed';
  else
    update public.orders o
    set extra_fee_status = 'declined', extra_fee_piasters = 0,
        rider_id = null, rider_name = null, rider_phone = null, rider_image_url = null
    where o.id = customer_respond_fee.order_id
      and o.user_id = auth.uid() and o.extra_fee_status = 'proposed';
  end if;
  if not found then raise exception 'not allowed'; end if;
end;
$$;
revoke all on function public.customer_respond_fee(bigint, boolean) from public, anon;
grant execute on function public.customer_respond_fee(bigint, boolean) to authenticated;

-- A rider can't leave with an order while the customer hasn't answered.
create or replace function public.rider_update_order(order_id bigint, new_status text)
returns void language plpgsql security definer set search_path = '' as $$
declare owner uuid;
begin
  if new_status not in ('onTheWay', 'delivered') then raise exception 'invalid status'; end if;
  update public.orders o
  set status = new_status,
      picked_up_at = case when new_status = 'onTheWay' then now() else o.picked_up_at end,
      delivered_at = case when new_status = 'delivered' then now() else o.delivered_at end
  where o.id = rider_update_order.order_id
    and o.rider_id = auth.uid()
    and o.extra_fee_status <> 'proposed'
    and (
      (new_status = 'onTheWay' and o.status in ('pending', 'preparing'))
      or (new_status = 'delivered' and o.status = 'onTheWay')
    )
  returning o.user_id into owner;
  if owner is null then raise exception 'not allowed'; end if;
  perform public.notify_order(owner, rider_update_order.order_id, new_status);
end;
$$;

-- Staff list: hide orders this rider rejected; show the fee.
drop function if exists public.staff_orders();
create or replace function public.staff_orders()
returns table (
  id bigint, status text, created_at timestamptz, total_piasters int,
  payment_method text, address_text text, lat double precision, lng double precision,
  customer_name text, customer_phone text, item_count int, rider_id uuid, rider_name text,
  pickup_lat double precision, pickup_lng double precision, pickup_label text,
  extra_fee_piasters int, extra_fee_status text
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
           o.rider_id, o.rider_name, o.pickup_lat, o.pickup_lng, o.pickup_label,
           o.extra_fee_piasters, o.extra_fee_status
    from public.orders o
    left join public.addresses a on a.id = o.address_id
    left join public.profiles p on p.id = o.user_id
    where r = 'admin'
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

-- ───────────── Chat between the customer and the rider of an order
create table if not exists public.order_messages (
  id bigint generated always as identity primary key,
  order_id bigint not null references public.orders (id) on delete cascade,
  sender_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  body text not null check (length(trim(body)) between 1 and 1000),
  created_at timestamptz not null default now()
);
create index if not exists order_messages_order on public.order_messages (order_id, created_at);
alter table public.order_messages enable row level security;

create or replace function public.can_chat(order_id bigint) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.orders o
    where o.id = can_chat.order_id
      and o.rider_id is not null
      and (o.user_id = auth.uid() or o.rider_id = auth.uid())
  );
$$;
grant execute on function public.can_chat(bigint) to authenticated;

create policy "chat members read" on public.order_messages
  for select to authenticated using (public.can_chat(order_id) or public.is_admin());
create policy "chat members write" on public.order_messages
  for insert to authenticated with check (sender_id = auth.uid() and public.can_chat(order_id));
alter publication supabase_realtime add table public.order_messages;

-- ───────────── Activity log for the admin
create table if not exists public.order_events (
  id bigint generated always as identity primary key,
  order_id bigint not null references public.orders (id) on delete cascade,
  actor_id uuid references public.profiles (id) on delete set null,
  kind text not null,
  detail text not null default '',
  created_at timestamptz not null default now()
);
create index if not exists order_events_time on public.order_events (created_at desc);
alter table public.order_events enable row level security;
create policy "admin reads events" on public.order_events
  for select to authenticated using (public.is_admin());

create or replace function public.log_order_change() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    insert into public.order_events (order_id, actor_id, kind, detail)
    values (new.id, auth.uid(), 'placed', new.total_piasters::text);
    return new;
  end if;
  if new.status is distinct from old.status then
    insert into public.order_events (order_id, actor_id, kind, detail)
    values (new.id, auth.uid(), 'status', new.status);
  end if;
  if new.rider_id is distinct from old.rider_id then
    insert into public.order_events (order_id, actor_id, kind, detail)
    values (new.id, auth.uid(), case when new.rider_id is null then 'released' else 'claimed' end,
            coalesce(new.rider_name, ''));
  end if;
  if new.extra_fee_status is distinct from old.extra_fee_status then
    insert into public.order_events (order_id, actor_id, kind, detail)
    values (new.id, auth.uid(), 'fee_' || new.extra_fee_status, new.extra_fee_piasters::text);
  end if;
  return new;
end;
$$;
drop trigger if exists orders_log on public.orders;
create trigger orders_log after insert or update on public.orders
  for each row execute function public.log_order_change();

create or replace function public.admin_activity()
returns table (id bigint, order_id bigint, actor_name text, actor_role text, kind text, detail text, created_at timestamptz)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  return query
    select e.id, e.order_id, coalesce(p.full_name, ''), coalesce(p.role, ''), e.kind, e.detail, e.created_at
    from public.order_events e left join public.profiles p on p.id = e.actor_id
    order by e.created_at desc limit 200;
end;
$$;
revoke all on function public.admin_activity() from public, anon;
grant execute on function public.admin_activity() to authenticated;

-- Team with each rider's full record.
drop function if exists public.admin_team();
create or replace function public.admin_team()
returns table (
  id uuid, email text, full_name text, phone text, role text,
  active_orders int, delivered_today int, delivered_total int, extra_fees_piasters int
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  return query
    select p.id, u.email::text, p.full_name, p.phone, p.role,
      (select count(*)::int from public.orders o
         where o.rider_id = p.id and o.status in ('pending', 'preparing', 'onTheWay')),
      (select count(*)::int from public.orders o
         where o.rider_id = p.id and o.status = 'delivered'
           and o.delivered_at >= date_trunc('day', now())),
      (select count(*)::int from public.orders o
         where o.rider_id = p.id and o.status = 'delivered'),
      (select coalesce(sum(o.extra_fee_piasters), 0)::int from public.orders o
         where o.rider_id = p.id and o.status = 'delivered' and o.extra_fee_status = 'accepted')
    from public.profiles p join auth.users u on u.id = p.id
    where p.role <> 'customer'
    order by p.role desc, p.full_name;
end;
$$;
revoke all on function public.admin_team() from public, anon;
grant execute on function public.admin_team() to authenticated;
