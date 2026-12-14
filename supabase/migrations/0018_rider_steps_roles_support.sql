-- Rider steps, the company manager role, support alerts and live
-- notifications.
--
-- 1. After taking an order the rider marks each step: at the restaurant,
--    picked up, at the customer's door, delivered. Every step moves the
--    customer's timeline, lands in the order chat and notifies the customer.
--    On delivery the customer is asked to rate the rider.
-- 2. 'manager': an admin account for the company under the main admin. It
--    runs the shop (orders, catalog, offers, places, promo codes) but cannot
--    touch accounts, roles or the activity log; only the main admin can.
-- 3. A new support ticket notifies every customer-service account, and a
--    reply from support notifies the customer.
-- 4. Notifications are pushed live (Realtime) to the app.
--
-- Safe to run more than once.

-- ───────────── 1. Roles
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check
  check (role in ('customer', 'admin', 'manager', 'rider', 'support', 'merchant'));

-- The main admin only.
create or replace function public.is_owner_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select public.my_role() = 'admin';
$$;
grant execute on function public.is_owner_admin() to authenticated;

-- Shop management: the main admin and the company's managers.
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select public.my_role() in ('admin', 'manager');
$$;

-- Customer service sees and answers reports; managers too.
create or replace function public.is_staff_support() returns boolean
language sql stable security definer set search_path = '' as $$
  select public.my_role() in ('admin', 'manager', 'support');
$$;

-- ───────────── Accounts, roles and the activity log: main admin only
create or replace function public.admin_set_role(email text, new_role text)
returns void language plpgsql security definer set search_path = '' as $$
declare target uuid;
begin
  if not public.is_owner_admin() then raise exception 'not allowed'; end if;
  if new_role not in ('customer', 'admin', 'manager', 'rider', 'support') then
    raise exception 'invalid role';
  end if;
  select u.id into target from auth.users u where lower(u.email) = lower(admin_set_role.email);
  if target is null then raise exception 'no account with this email'; end if;
  if target = auth.uid() and new_role <> 'admin' then
    raise exception 'you cannot remove your own admin role';
  end if;
  update public.profiles set role = new_role where id = target;
end;
$$;

create or replace function public.admin_create_staff(
  email text, password text, full_name text, phone text, new_role text default 'rider'
) returns uuid
language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_owner_admin() then raise exception 'not allowed'; end if;
  if new_role not in ('admin', 'manager', 'rider', 'support') then
    raise exception 'invalid role';
  end if;
  return public.create_account(email, password, full_name, phone, new_role);
end;
$$;

create or replace function public.admin_create_store_owner(
  store uuid, email text, password text, full_name text, phone text
) returns uuid language plpgsql security definer set search_path = '' as $$
declare uid uuid;
begin
  if not public.is_owner_admin() then raise exception 'not allowed'; end if;
  uid := public.create_account(email, password, full_name, phone, 'merchant');
  insert into public.store_members (store_id, user_id, role) values (store, uid, 'owner');
  return uid;
end;
$$;

drop function if exists public.admin_team();
create or replace function public.admin_team()
returns table (
  id uuid, email text, full_name text, phone text, role text,
  active_orders int, delivered_today int, delivered_total int, extra_fees_piasters int
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_owner_admin() then raise exception 'not allowed'; end if;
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
    order by p.role, p.full_name;
end;
$$;
revoke all on function public.admin_team() from public, anon;
grant execute on function public.admin_team() to authenticated;

create or replace function public.admin_activity()
returns table (id bigint, order_id bigint, actor_name text, actor_role text, kind text, detail text, created_at timestamptz)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_owner_admin() then raise exception 'not allowed'; end if;
  return query
    select e.id, e.order_id, coalesce(p.full_name, ''), coalesce(p.role, ''), e.kind, e.detail, e.created_at
    from public.order_events e left join public.profiles p on p.id = e.actor_id
    order by e.created_at desc limit 200;
end;
$$;

drop policy if exists "admin reads events" on public.order_events;
create policy "admin reads events" on public.order_events
  for select to authenticated using (public.is_owner_admin());

-- ───────────── 2. Rider steps
alter table public.orders add column if not exists rider_step text;
alter table public.orders drop constraint if exists orders_rider_step_check;
alter table public.orders add constraint orders_rider_step_check
  check (rider_step is null or rider_step in ('accepted', 'at_store', 'picked_up', 'arrived', 'delivered'));

-- Orders already on the road before this migration.
update public.orders set rider_step = 'picked_up'
  where rider_step is null and rider_id is not null and status = 'onTheWay';
update public.orders set rider_step = 'delivered'
  where rider_step is null and rider_id is not null and status = 'delivered';
update public.orders set rider_step = 'accepted'
  where rider_step is null and rider_id is not null and status in ('pending', 'preparing');

-- Chat rows are either what someone typed or a rider step.
alter table public.order_messages add column if not exists kind text not null default 'text';
alter table public.order_messages drop constraint if exists order_messages_kind_check;
alter table public.order_messages add constraint order_messages_kind_check
  check (kind in ('text', 'step'));
drop policy if exists "chat members write" on public.order_messages;
create policy "chat members write" on public.order_messages
  for insert to authenticated
  with check (sender_id = auth.uid() and kind = 'text' and public.can_chat(order_id));

-- Notifications can point at an order, and two new kinds.
alter table public.notifications add column if not exists order_id bigint
  references public.orders (id) on delete cascade;
alter table public.notifications drop constraint if exists notifications_type_check;
alter table public.notifications add constraint notifications_type_check
  check (type in ('offer', 'order', 'reward', 'welcome', 'restaurant', 'maintenance', 'rate', 'support'));

-- The rider's real average, for the card the customer sees.
create or replace function public.rider_average(rider uuid) returns numeric
language sql stable security definer set search_path = '' as $$
  select round(avg(o.rating)::numeric, 1) from public.orders o
  where o.rider_id = rider_average.rider and o.rating is not null;
$$;
revoke all on function public.rider_average(uuid) from public, anon, authenticated;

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
      rider_rating = public.rider_average(me.id),
      rider_step = 'accepted',
      extra_fee_piasters = coalesce(rider_claim_order.extra_fee_piasters, 0),
      extra_fee_status = case when coalesce(rider_claim_order.extra_fee_piasters, 0) > 0
                              then 'proposed' else 'none' end
  where o.id = rider_claim_order.order_id
    and o.rider_id is null
    and o.status in ('pending', 'preparing')
    and not exists (select 1 from public.order_rejections r
                    where r.order_id = o.id and r.rider_id = me.id);
  if not found then raise exception 'order is no longer available'; end if;
  insert into public.order_messages (order_id, body, kind)
  values (rider_claim_order.order_id, 'accepted', 'step');
end;
$$;

-- The rider marks the next step. Steps go in order, one at a time.
create or replace function public.rider_mark_step(order_id bigint, step text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
  steps constant text[] := array['accepted', 'at_store', 'picked_up', 'arrived', 'delivered'];
  next_rank int := array_position(steps, rider_mark_step.step);
  current_rank int;
  new_status text;
begin
  if next_rank is null or next_rank = 1 then raise exception 'invalid step'; end if;
  select * into o from public.orders x where x.id = rider_mark_step.order_id for update;
  if o.id is null or o.rider_id is distinct from auth.uid() then raise exception 'not allowed'; end if;
  if o.status in ('delivered', 'cancelled') then raise exception 'order is closed'; end if;
  if o.extra_fee_status = 'proposed' then raise exception 'waiting for the customer'; end if;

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
      picked_up_at = case when rider_mark_step.step = 'picked_up' then now() else x.picked_up_at end,
      delivered_at = case when rider_mark_step.step = 'delivered' then now() else x.delivered_at end
  where x.id = o.id;

  insert into public.order_messages (order_id, body, kind)
  values (o.id, rider_mark_step.step, 'step');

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
revoke all on function public.rider_mark_step(bigint, text) from public, anon;
grant execute on function public.rider_mark_step(bigint, text) to authenticated;

-- The old two-step call keeps working for older app versions.
create or replace function public.rider_update_order(order_id bigint, new_status text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if new_status = 'onTheWay' then
    perform public.rider_mark_step(rider_update_order.order_id, 'at_store')
      where (select coalesce(o.rider_step, 'accepted') from public.orders o
             where o.id = rider_update_order.order_id) = 'accepted';
    perform public.rider_mark_step(rider_update_order.order_id, 'picked_up');
  elsif new_status = 'delivered' then
    perform public.rider_mark_step(rider_update_order.order_id, 'arrived')
      where (select o.rider_step from public.orders o
             where o.id = rider_update_order.order_id) = 'picked_up';
    perform public.rider_mark_step(rider_update_order.order_id, 'delivered');
  else
    raise exception 'invalid status';
  end if;
end;
$$;

-- The rider's own record: their rating and deliveries.
create or replace function public.rider_stats()
returns table (average_rating numeric, ratings int, delivered int, delivered_today int)
language sql stable security definer set search_path = '' as $$
  select
    coalesce(round(avg(o.rating)::numeric, 1), 0),
    count(o.rating)::int,
    count(*) filter (where o.status = 'delivered')::int,
    count(*) filter (where o.status = 'delivered'
                       and o.delivered_at >= date_trunc('day', now()))::int
  from public.orders o
  where o.rider_id = auth.uid();
$$;
revoke all on function public.rider_stats() from public, anon;
grant execute on function public.rider_stats() to authenticated;

-- Staff orders now carry the rider's step; managers see every order.
drop function if exists public.staff_orders();
create or replace function public.staff_orders()
returns table (
  id bigint, status text, created_at timestamptz, total_piasters int,
  payment_method text, address_text text, lat double precision, lng double precision,
  customer_name text, customer_phone text, item_count int, rider_id uuid, rider_name text,
  pickup_lat double precision, pickup_lng double precision, pickup_label text,
  extra_fee_piasters int, extra_fee_status text, rider_step text
)
language plpgsql stable security definer set search_path = '' as $$
declare r text := public.my_role();
begin
  if r not in ('admin', 'manager', 'rider') then raise exception 'not allowed'; end if;
  return query
    select o.id, o.status, o.created_at, o.total_piasters, o.payment_method,
           o.address_text, a.lat, a.lng,
           coalesce(p.full_name, ''), coalesce(p.phone, ''),
           coalesce((select sum(i.quantity)::int from public.order_items i where i.order_id = o.id), 0),
           o.rider_id, o.rider_name, o.pickup_lat, o.pickup_lng, o.pickup_label,
           o.extra_fee_piasters, o.extra_fee_status, o.rider_step
    from public.orders o
    left join public.addresses a on a.id = o.address_id
    left join public.profiles p on p.id = o.user_id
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

-- ───────────── 3. Support alerts
create or replace function public.notify_support_ticket() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  select p.id, 'support', new.order_id,
         'New report #' || new.id, 'بلاغ جديد رقم #' || new.id,
         new.subject, new.subject
  from public.profiles p
  where p.role in ('support', 'admin');
  return new;
end;
$$;
drop trigger if exists support_tickets_notify on public.support_tickets;
create trigger support_tickets_notify after insert on public.support_tickets
  for each row execute function public.notify_support_ticket();

create or replace function public.notify_ticket_reply() returns trigger
language plpgsql security definer set search_path = '' as $$
declare t public.support_tickets%rowtype;
begin
  if not new.from_staff then return new; end if;
  select * into t from public.support_tickets where id = new.ticket_id;
  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (t.user_id, 'support', t.order_id,
          'Customer service replied', 'خدمة العملاء ردت عليك',
          left(new.body, 140), left(new.body, 140));
  return new;
end;
$$;
drop trigger if exists ticket_messages_notify on public.ticket_messages;
create trigger ticket_messages_notify after insert on public.ticket_messages
  for each row execute function public.notify_ticket_reply();

-- ───────────── 4. Live notifications
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'notifications'
  ) then
    alter publication supabase_realtime add table public.notifications;
  end if;
end;
$$;
