-- Three kinds of account: customers order, admins run the shop (catalog,
-- offers, orders, team), riders deliver. The role lives on the profile and
-- only an admin (or the SQL editor) can change it.

alter table public.profiles
  add column if not exists role text not null default 'customer'
    check (role in ('customer', 'admin', 'rider'));
update public.profiles set role = 'admin' where is_admin and role = 'customer';

create or replace function public.my_role() returns text
language sql stable security definer set search_path = '' as $$
  select coalesce((select p.role from public.profiles p where p.id = auth.uid()), 'customer');
$$;
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select public.my_role() = 'admin';
$$;
grant execute on function public.my_role() to authenticated;
grant execute on function public.is_admin() to authenticated;

-- Keep the old flag in step for anything that still reads it.
create or replace function public.sync_is_admin() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.is_admin := new.role = 'admin';
  return new;
end;
$$;
drop trigger if exists profiles_sync_is_admin on public.profiles;
create trigger profiles_sync_is_admin before insert or update of role on public.profiles
  for each row execute function public.sync_is_admin();

-- ───────────── Orders know their rider
alter table public.orders
  add column if not exists rider_id uuid references public.profiles (id) on delete set null;
alter table public.orders
  add column if not exists picked_up_at timestamptz,
  add column if not exists delivered_at timestamptz;

-- ───────────── Admin writes the catalog
create policy "admin writes categories" on public.categories
  for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin writes products" on public.products
  for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin writes options" on public.product_options
  for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin reads all offers" on public.offers
  for select to authenticated using (public.is_admin());
create policy "admin writes offers" on public.offers
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- ───────────── Who sees which orders
create policy "admin reads all orders" on public.orders
  for select to authenticated using (public.is_admin());
create policy "rider reads open and own orders" on public.orders
  for select to authenticated using (
    public.my_role() = 'rider'
    and (rider_id = auth.uid() or (rider_id is null and status in ('pending', 'preparing')))
  );
create policy "staff read order items" on public.order_items
  for select to authenticated using (
    exists (select 1 from public.orders o where o.id = order_items.order_id)
  );
create policy "admin reads profiles" on public.profiles
  for select to authenticated using (public.is_admin());

-- ───────────── One place that tells the customer what happened
create or replace function public.notify_order(owner uuid, order_id bigint, new_status text)
returns void language sql security definer set search_path = '' as $$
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
$$;
revoke all on function public.notify_order(uuid, bigint, text) from public, anon, authenticated;

-- Admin moves an order along (or cancels it).
create or replace function public.admin_set_order_status(order_id bigint, new_status text)
returns void language plpgsql security definer set search_path = '' as $$
declare owner uuid;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if new_status not in ('pending', 'preparing', 'onTheWay', 'delivered', 'cancelled') then
    raise exception 'invalid status';
  end if;
  update public.orders o
  set status = new_status,
      delivered_at = case when new_status = 'delivered' then now() else o.delivered_at end
  where o.id = admin_set_order_status.order_id
  returning o.user_id into owner;
  if owner is null then raise exception 'unknown order'; end if;
  perform public.notify_order(owner, admin_set_order_status.order_id, new_status);
end;
$$;
revoke all on function public.admin_set_order_status(bigint, text) from public, anon;
grant execute on function public.admin_set_order_status(bigint, text) to authenticated;

-- Admin gives an account a role, by its email.
create or replace function public.admin_set_role(email text, new_role text)
returns void language plpgsql security definer set search_path = '' as $$
declare target uuid;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if new_role not in ('customer', 'admin', 'rider') then raise exception 'invalid role'; end if;
  select u.id into target from auth.users u where lower(u.email) = lower(admin_set_role.email);
  if target is null then raise exception 'no account with this email'; end if;
  if target = auth.uid() and new_role <> 'admin' then
    raise exception 'you cannot remove your own admin role';
  end if;
  update public.profiles set role = new_role where id = target;
end;
$$;
revoke all on function public.admin_set_role(text, text) from public, anon;
grant execute on function public.admin_set_role(text, text) to authenticated;

-- The team: everyone who is not a customer, with their email.
create or replace function public.admin_team()
returns table (id uuid, email text, full_name text, phone text, role text)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  return query
    select p.id, u.email::text, p.full_name, p.phone, p.role
    from public.profiles p join auth.users u on u.id = p.id
    where p.role <> 'customer'
    order by p.role, p.full_name;
end;
$$;
revoke all on function public.admin_team() from public, anon;
grant execute on function public.admin_team() to authenticated;

-- A rider takes an open order.
create or replace function public.rider_claim_order(order_id bigint)
returns void language plpgsql security definer set search_path = '' as $$
declare me public.profiles%rowtype;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.role is distinct from 'rider' then raise exception 'not allowed'; end if;
  update public.orders o
  set rider_id = me.id,
      rider_name = nullif(me.full_name, ''),
      rider_phone = nullif(me.phone, ''),
      rider_image_url = nullif(me.avatar_url, '')
  where o.id = rider_claim_order.order_id
    and o.rider_id is null
    and o.status in ('pending', 'preparing');
  if not found then raise exception 'order is no longer available'; end if;
end;
$$;
revoke all on function public.rider_claim_order(bigint) from public, anon;
grant execute on function public.rider_claim_order(bigint) to authenticated;

-- The rider picks the order up, then delivers it.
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
    and (
      (new_status = 'onTheWay' and o.status in ('pending', 'preparing'))
      or (new_status = 'delivered' and o.status = 'onTheWay')
    )
  returning o.user_id into owner;
  if owner is null then raise exception 'not allowed'; end if;
  perform public.notify_order(owner, rider_update_order.order_id, new_status);
end;
$$;
revoke all on function public.rider_update_order(bigint, text) from public, anon;
grant execute on function public.rider_update_order(bigint, text) to authenticated;

-- ───────────── Catalog pictures uploaded by admins
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('catalog', 'catalog', true, 3145728, array['image/png', 'image/jpeg', 'image/webp'])
on conflict (id) do nothing;
create policy "catalog pictures are public" on storage.objects
  for select using (bucket_id = 'catalog');
create policy "admin uploads catalog pictures" on storage.objects
  for insert to authenticated with check (bucket_id = 'catalog' and public.is_admin());
create policy "admin replaces catalog pictures" on storage.objects
  for update to authenticated using (bucket_id = 'catalog' and public.is_admin());
create policy "admin deletes catalog pictures" on storage.objects
  for delete to authenticated using (bucket_id = 'catalog' and public.is_admin());
