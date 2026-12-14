-- The admin's controls, as reviewed on 6 Dec 2026:
--
-- 1. One protected super admin (the app's owner). Every other admin still
--    runs everything, but nobody can change, suspend, remove or replace the
--    super admin from the app, and nobody can hand out the flag. Naming or
--    moving the super admin is done here, in the SQL editor (no signed-in
--    user), with one update:
--      update public.profiles set is_super_admin = true where id = '<uid>';
-- 2. Wallet settings: the balance under which a rider takes no new orders
--    (-100 EGP by default) and how often a rider may ask to withdraw. The
--    company's commission stays where it is: the rider share and the app
--    fee of the delivery pricing (0025).
-- 3. The order file for the admin: the order, the customer, the rider and
--    their rating, the items with their notes, the request text, the whole
--    chat and the timeline, in one call.
-- 4. Cancelling with a reason: both sides are told, an open price question
--    is closed, the Hetta credit comes back (the 0026 trigger) and the
--    audit log keeps who did it.
--
-- Safe to run more than once.

-- ───────────── 1. The super admin
alter table public.profiles
  add column if not exists is_super_admin boolean not null default false;
-- One at most.
create unique index if not exists profiles_one_super_admin
  on public.profiles (is_super_admin) where is_super_admin;
-- The app may update only the name, phone, city and photo (0004), so the
-- flag can't be set from the app.

-- Who the super admin is, for the admin screens.
create or replace function public.super_admin_id() returns uuid
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then return null; end if;
  return (select p.id from public.profiles p where p.is_super_admin limit 1);
end;
$$;
revoke all on function public.super_admin_id() from public, anon;
grant execute on function public.super_admin_id() to authenticated;

-- The backstop under every function, today's and tomorrow's: from the app
-- the flag never moves, and the super admin keeps the admin role and an
-- active account. Their own name, phone and photo stay editable.
create or replace function public.guard_super_admin() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  -- The SQL editor and the server's own jobs have no signed-in user.
  if auth.uid() is null then return new; end if;
  if new.is_super_admin is distinct from old.is_super_admin then
    raise exception 'the super admin account is protected';
  end if;
  if old.is_super_admin and (new.role is distinct from old.role
      or new.account_status is distinct from old.account_status) then
    raise exception 'the super admin account is protected';
  end if;
  return new;
end;
$$;
drop trigger if exists profiles_guard_super_admin on public.profiles;
create trigger profiles_guard_super_admin before update on public.profiles
  for each row execute function public.guard_super_admin();

-- As in 0018, refusing the super admin up front (with a clear message)
-- and keeping each change in the audit log.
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
  if exists (select 1 from public.profiles p where p.id = target and p.is_super_admin) then
    raise exception 'the super admin account is protected';
  end if;
  update public.profiles set role = new_role where id = target;
  insert into public.admin_audit (action, target_user, details)
  values ('set_role', target, jsonb_build_object('role', new_role));
end;
$$;
revoke all on function public.admin_set_role(text, text) from public, anon;
grant execute on function public.admin_set_role(text, text) to authenticated;

-- ───────────── 2. Wallet settings
alter table public.app_settings
  add column if not exists rider_min_balance_piasters int not null default -10000
    check (rider_min_balance_piasters between -10000000 and 0),
  add column if not exists withdrawal_days int not null default 7
    check (withdrawal_days between 0 and 90);

create or replace function public.admin_update_wallet_settings(
  min_balance_piasters int, withdrawal_days int
) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if min_balance_piasters is null or min_balance_piasters not between -10000000 and 0
     or admin_update_wallet_settings.withdrawal_days is null
     or admin_update_wallet_settings.withdrawal_days not between 0 and 90 then
    raise exception 'invalid wallet settings';
  end if;
  update public.app_settings s
  set rider_min_balance_piasters = min_balance_piasters,
      withdrawal_days = admin_update_wallet_settings.withdrawal_days
  where s.id;
  insert into public.admin_audit (action, details)
  values ('wallet_settings', jsonb_build_object(
    'min_balance_piasters', min_balance_piasters,
    'withdrawal_days', admin_update_wallet_settings.withdrawal_days));
end;
$$;
revoke all on function public.admin_update_wallet_settings(int, int) from public, anon;
grant execute on function public.admin_update_wallet_settings(int, int) to authenticated;

-- ───────────── 3. The order file
-- Managers see everything but the timeline, which names the staff who
-- acted: like the activity log, it is the main admin's (0018).
create or replace function public.admin_order_details(order_id bigint) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  select * into o from public.orders x where x.id = admin_order_details.order_id;
  if o.id is null then raise exception 'unknown order'; end if;
  return jsonb_build_object(
    'order', to_jsonb(o),
    'store', (select jsonb_build_object('name_en', s.name_en, 'name_ar', s.name_ar)
              from public.partner_places s where s.id = o.store_id),
    'customer', (select jsonb_build_object(
                   'id', u.id, 'name', coalesce(p.full_name, ''),
                   'phone', coalesce(p.phone, ''), 'email', coalesce(u.email::text, ''))
                 from auth.users u left join public.profiles p on p.id = u.id
                 where u.id = o.user_id),
    'rider', (select jsonb_build_object(
                'id', p.id, 'name', coalesce(nullif(p.full_name, ''), o.rider_name, ''),
                'phone', coalesce(nullif(p.phone, ''), o.rider_phone, ''),
                'average', public.rider_average(p.id),
                'ratings', (select count(*) from public.orders r
                            where r.rider_id = p.id and r.rating is not null))
              from public.profiles p where p.id = o.rider_id),
    'items', coalesce((select jsonb_agg(jsonb_build_object(
                         'name', i.name, 'quantity', i.quantity,
                         'unit_price_piasters', i.unit_price_piasters,
                         'size_name', i.size_name, 'add_on_names', i.add_on_names,
                         'note', i.note, 'image_url', i.image_url) order by i.id)
                       from public.order_items i where i.order_id = o.id), '[]'::jsonb),
    'request', (select jsonb_build_object('description', r.description, 'kind', r.kind,
                                          'pickup_label', r.pickup_label)
                from public.custom_requests r where r.order_id = o.id
                order by r.id desc limit 1),
    'messages', coalesce((select jsonb_agg(jsonb_build_object(
                            'id', m.id,
                            'sender', case when m.sender_id = o.user_id then 'customer'
                                           when sp.role = 'rider' then 'rider'
                                           else 'staff' end,
                            'sender_name', coalesce(sp.full_name, ''),
                            'kind', coalesce(m.kind, 'text'), 'body', m.body,
                            'created_at', m.created_at) order by m.created_at, m.id)
                          from public.order_messages m
                          left join public.profiles sp on sp.id = m.sender_id
                          where m.order_id = o.id), '[]'::jsonb),
    'events', case when public.is_owner_admin() then
                coalesce((select jsonb_agg(jsonb_build_object(
                            'kind', e.kind, 'detail', e.detail,
                            'actor_name', coalesce(ep.full_name, ''),
                            'actor_role', coalesce(ep.role, ''),
                            'created_at', e.created_at) order by e.created_at, e.id)
                          from public.order_events e
                          left join public.profiles ep on ep.id = e.actor_id
                          where e.order_id = o.id), '[]'::jsonb)
              end
  );
end;
$$;
revoke all on function public.admin_order_details(bigint) from public, anon;
grant execute on function public.admin_order_details(bigint) to authenticated;

-- ───────────── 4. Cancelling with a reason
create or replace function public.admin_cancel_order(order_id bigint, reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
  why text := left(trim(coalesce(reason, '')), 300);
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if length(why) < 3 then raise exception 'reason required'; end if;
  select * into o from public.orders x where x.id = admin_cancel_order.order_id for update;
  if o.id is null then raise exception 'unknown order'; end if;
  if o.status in ('delivered', 'cancelled') then raise exception 'order is closed'; end if;

  update public.orders x set status = 'cancelled' where x.id = o.id;
  update public.price_changes c set status = 'declined', decided_at = now()
  where c.order_id = o.id and c.status = 'pending';
  insert into public.order_events (order_id, actor_id, kind, detail)
  values (o.id, auth.uid(), 'admin_cancel', why);
  insert into public.admin_audit (action, target_user, details)
  values ('cancel_order', o.user_id, jsonb_build_object('order', o.id, 'reason', why));

  perform public.notify_order(o.user_id, o.id, 'cancelled');
  if o.rider_id is not null then
    insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
    values (o.rider_id, 'order',
            'Order #' || o.id || ' was cancelled', 'الطلب رقم #' || o.id || ' اتلغى',
            'Hetta cancelled it: ' || why, 'حتة لغت الطلب: ' || why);
  end if;
end;
$$;
revoke all on function public.admin_cancel_order(bigint, text) from public, anon;
grant execute on function public.admin_cancel_order(bigint, text) to authenticated;
