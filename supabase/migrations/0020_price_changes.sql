-- The customer approves every higher price.
--
-- A rider who wants more than the order's price (on a normal order from the
-- menu or a private request) proposes a new total with a reason. It lands
-- in the order chat as a card with the old and the new price and the
-- customer's answer, and the customer is notified. The order waits: the
-- rider cannot mark another step until the customer answers.
--
-- The extra fee a rider asks for when taking an order uses the same path,
-- so it shows in the chat too. Declining that one frees the order for
-- another rider, as before.
--
-- Chat card body: "<change id>|<old total>|<new total>|<status>|<reason>".
--
-- Safe to run more than once.

create table if not exists public.price_changes (
  id bigint generated always as identity primary key,
  order_id bigint not null references public.orders (id) on delete cascade,
  rider_id uuid not null references public.profiles (id) on delete cascade,
  kind text not null default 'change' check (kind in ('change', 'claim_fee')),
  old_total_piasters int not null check (old_total_piasters >= 0),
  new_total_piasters int not null check (new_total_piasters >= 0),
  reason text not null default '',
  status text not null default 'pending' check (status in ('pending', 'accepted', 'declined')),
  message_id bigint references public.order_messages (id) on delete set null,
  created_at timestamptz not null default now(),
  decided_at timestamptz
);
create index if not exists price_changes_order on public.price_changes (order_id, created_at);
-- One open question per order at a time.
create unique index if not exists price_changes_one_pending
  on public.price_changes (order_id) where status = 'pending';
alter table public.price_changes enable row level security;

drop policy if exists "price changes visible to the order" on public.price_changes;
create policy "price changes visible to the order" on public.price_changes
  for select to authenticated using (
    rider_id = auth.uid() or public.is_admin()
    or exists (select 1 from public.orders o where o.id = order_id and o.user_id = auth.uid())
  );

-- Writes the card into the chat and notifies the customer.
create or replace function public.post_price_change(change_id bigint)
returns void language plpgsql security definer set search_path = '' as $$
declare
  c public.price_changes%rowtype;
  o public.orders%rowtype;
  msg bigint;
begin
  select * into c from public.price_changes where id = post_price_change.change_id;
  select * into o from public.orders where id = c.order_id;
  insert into public.order_messages (order_id, sender_id, body, kind)
  values (
    c.order_id, c.rider_id,
    left(c.id || '|' || c.old_total_piasters || '|' || c.new_total_piasters || '|pending|' || c.reason, 1000),
    'price'
  ) returning id into msg;
  update public.price_changes set message_id = msg where id = c.id;

  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (
    o.user_id, 'order', o.id,
    'Your rider asks for a new price', 'الطيار طالب سعر جديد',
    (c.old_total_piasters / 100.0)::text || ' → ' || (c.new_total_piasters / 100.0)::text || ' EGP. Accept or decline.',
    (c.old_total_piasters / 100.0)::text || ' ← ' || (c.new_total_piasters / 100.0)::text || ' ج.م. وافق أو ارفض.'
  );
end;
$$;
revoke all on function public.post_price_change(bigint) from public, anon, authenticated;

-- The rider asks for a new total.
create or replace function public.rider_propose_price(
  order_id bigint, new_total_piasters int, reason text default ''
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
  new_id bigint;
begin
  select * into o from public.orders x where x.id = rider_propose_price.order_id for update;
  if o.id is null or o.rider_id is distinct from auth.uid() then raise exception 'not allowed'; end if;
  if o.status in ('delivered', 'cancelled') then raise exception 'order is closed'; end if;
  if rider_propose_price.new_total_piasters is null
     or rider_propose_price.new_total_piasters <= o.total_piasters
     or rider_propose_price.new_total_piasters > o.total_piasters + 1000000 then
    raise exception 'invalid price';
  end if;
  if exists (select 1 from public.price_changes c
             where c.order_id = o.id and c.status = 'pending') then
    raise exception 'waiting for the customer';
  end if;
  insert into public.price_changes (order_id, rider_id, kind, old_total_piasters, new_total_piasters, reason)
  values (o.id, o.rider_id, 'change', o.total_piasters, rider_propose_price.new_total_piasters,
          left(trim(coalesce(rider_propose_price.reason, '')), 300))
  returning id into new_id;
  perform public.post_price_change(new_id);
  return new_id;
end;
$$;
revoke all on function public.rider_propose_price(bigint, int, text) from public, anon;
grant execute on function public.rider_propose_price(bigint, int, text) to authenticated;

-- The customer answers. Accepting sets the order's total; declining a claim
-- fee frees the order for another rider, declining a later change keeps the
-- old price.
create or replace function public.customer_respond_price(change_id bigint, accept boolean)
returns void language plpgsql security definer set search_path = '' as $$
declare
  c public.price_changes%rowtype;
  o public.orders%rowtype;
  answer text := case when customer_respond_price.accept then 'accepted' else 'declined' end;
begin
  select * into c from public.price_changes where id = customer_respond_price.change_id for update;
  select * into o from public.orders where id = c.order_id for update;
  if c.id is null or o.user_id is distinct from auth.uid() or c.status <> 'pending' then
    raise exception 'not allowed';
  end if;

  update public.price_changes set status = answer, decided_at = now() where id = c.id;
  update public.order_messages
  set body = left(c.id || '|' || c.old_total_piasters || '|' || c.new_total_piasters || '|' || answer || '|' || c.reason, 1000)
  where id = c.message_id;

  if c.kind = 'claim_fee' then
    if accept then
      update public.orders x
      set extra_fee_status = 'accepted', total_piasters = c.new_total_piasters
      where x.id = o.id;
    else
      update public.orders x
      set extra_fee_status = 'declined', extra_fee_piasters = 0, rider_step = null,
          rider_id = null, rider_name = null, rider_phone = null, rider_image_url = null
      where x.id = o.id;
    end if;
  elsif accept then
    update public.orders x set total_piasters = c.new_total_piasters where x.id = o.id;
  end if;

  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (
    c.rider_id, 'order', o.id,
    case when accept then 'The customer accepted your price' else 'The customer declined your price' end,
    case when accept then 'العميل وافق على السعر' else 'العميل رفض السعر' end,
    'Order #' || o.id || ': ' || (c.new_total_piasters / 100.0)::text || ' EGP',
    'الطلب رقم #' || o.id || ': ' || (c.new_total_piasters / 100.0)::text || ' ج.م'
  );
end;
$$;
revoke all on function public.customer_respond_price(bigint, boolean) from public, anon;
grant execute on function public.customer_respond_price(bigint, boolean) to authenticated;

-- Taking an order with an extra fee asks the customer the same way.
create or replace function public.rider_claim_order(order_id bigint, extra_fee_piasters int default 0)
returns void language plpgsql security definer set search_path = '' as $$
declare
  me public.profiles%rowtype;
  fee int := coalesce(rider_claim_order.extra_fee_piasters, 0);
  total int;
  new_change bigint;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.role is distinct from 'rider' then raise exception 'not allowed'; end if;
  if fee not between 0 and 100000 then raise exception 'invalid fee'; end if;
  update public.orders o
  set rider_id = me.id,
      rider_name = nullif(me.full_name, ''),
      rider_phone = nullif(me.phone, ''),
      rider_image_url = nullif(me.avatar_url, ''),
      rider_rating = public.rider_average(me.id),
      rider_step = 'accepted',
      extra_fee_piasters = fee,
      extra_fee_status = case when fee > 0 then 'proposed' else 'none' end
  where o.id = rider_claim_order.order_id
    and o.rider_id is null
    and o.status in ('pending', 'preparing')
    and not exists (select 1 from public.order_rejections r
                    where r.order_id = o.id and r.rider_id = me.id)
  returning o.total_piasters into total;
  if not found then raise exception 'order is no longer available'; end if;
  insert into public.order_messages (order_id, body, kind)
  values (rider_claim_order.order_id, 'accepted', 'step');
  if fee > 0 then
    -- An old claim fee nobody answered can never block the new one.
    update public.price_changes set status = 'declined', decided_at = now()
    where price_changes.order_id = rider_claim_order.order_id and status = 'pending';
    insert into public.price_changes (order_id, rider_id, kind, old_total_piasters, new_total_piasters)
    values (rider_claim_order.order_id, me.id, 'claim_fee', total, total + fee)
    returning id into new_change;
    perform public.post_price_change(new_change);
  end if;
end;
$$;

-- The old fee answer (older app versions) goes through the same path.
create or replace function public.customer_respond_fee(order_id bigint, accept boolean)
returns void language plpgsql security definer set search_path = '' as $$
declare pending_change bigint;
begin
  select c.id into pending_change from public.price_changes c
  where c.order_id = customer_respond_fee.order_id and c.status = 'pending' and c.kind = 'claim_fee';
  if pending_change is not null then
    perform public.customer_respond_price(pending_change, customer_respond_fee.accept);
    return;
  end if;
  if accept then
    update public.orders o
    set extra_fee_status = 'accepted', total_piasters = o.total_piasters + o.extra_fee_piasters
    where o.id = customer_respond_fee.order_id
      and o.user_id = auth.uid() and o.extra_fee_status = 'proposed';
  else
    update public.orders o
    set extra_fee_status = 'declined', extra_fee_piasters = 0, rider_step = null,
        rider_id = null, rider_name = null, rider_phone = null, rider_image_url = null
    where o.id = customer_respond_fee.order_id
      and o.user_id = auth.uid() and o.extra_fee_status = 'proposed';
  end if;
  if not found then raise exception 'not allowed'; end if;
end;
$$;

-- A step waits while the customer has a price to answer.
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
  if o.extra_fee_status = 'proposed'
     or exists (select 1 from public.price_changes c where c.order_id = o.id and c.status = 'pending') then
    raise exception 'waiting for the customer';
  end if;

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

-- Staff orders say when the customer still has a price to answer.
drop function if exists public.staff_orders();
create or replace function public.staff_orders()
returns table (
  id bigint, status text, created_at timestamptz, total_piasters int,
  payment_method text, address_text text, lat double precision, lng double precision,
  customer_name text, customer_phone text, item_count int, rider_id uuid, rider_name text,
  pickup_lat double precision, pickup_lng double precision, pickup_label text,
  extra_fee_piasters int, extra_fee_status text, rider_step text, price_pending boolean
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
           o.extra_fee_piasters, o.extra_fee_status, o.rider_step,
           exists (select 1 from public.price_changes c where c.order_id = o.id and c.status = 'pending')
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
