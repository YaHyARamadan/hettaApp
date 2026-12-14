-- Trust between customers, riders and the company.
--
-- 1. Everything about money stays in the order chat (transfers, payments,
--    price changes, pickup photos), and customer service reads every chat
--    as well as the admin, so a dispute always has its evidence.
-- 2. A fraud report names the rider and the amount. Only the admin decides
--    it: a refund to the customer's Hetta credit, a penalty the rider owes
--    the company, and the rider's account suspended or banned. Every step
--    is posted in the report thread and written to the admin audit log.
-- 3. Hetta credit: refunds and cashback the admin grants go to the
--    customer's credit, which pays (part of) a next order. Cancelling an
--    order gives the credit it used back.
-- 4. Accounts: the admin finds any account (email, name, phone), suspends,
--    bans, restores or deletes it. A suspended or banned account cannot
--    order, take orders or send offers; the app signs it out.
--
-- Safe to run more than once.

-- ───────────── Money as people read it: 2500 piasters -> "25", 1250 -> "12.5".
create or replace function public.egp(piasters int) returns text
language sql immutable set search_path = '' as $$
  select trim_scale(round(coalesce(piasters, 0) / 100.0, 2))::text;
$$;

-- ───────────── Account status
alter table public.profiles
  add column if not exists account_status text not null default 'active'
    check (account_status in ('active', 'suspended', 'banned')),
  add column if not exists status_reason text not null default '',
  add column if not exists status_changed_at timestamptz;

create or replace function public.my_account_status()
returns table (status text, reason text)
language sql stable security definer set search_path = '' as $$
  select coalesce(p.account_status, 'active'), coalesce(p.status_reason, '')
  from (select 1) one
  left join public.profiles p on p.id = auth.uid();
$$;
revoke all on function public.my_account_status() from public, anon;
grant execute on function public.my_account_status() to authenticated;

-- Refuses the change when the person making it is suspended or banned.
create or replace function public.assert_active_actor() returns trigger
language plpgsql security definer set search_path = '' as $$
declare s text;
begin
  if auth.uid() is null then return new; end if;
  select p.account_status into s from public.profiles p where p.id = auth.uid();
  if coalesce(s, 'active') <> 'active' then
    raise exception 'account suspended';
  end if;
  return new;
end;
$$;
drop trigger if exists orders_active_actor on public.orders;
create trigger orders_active_actor before insert or update of rider_id on public.orders
  for each row execute function public.assert_active_actor();
drop trigger if exists custom_requests_active_actor on public.custom_requests;
create trigger custom_requests_active_actor before insert on public.custom_requests
  for each row execute function public.assert_active_actor();
drop trigger if exists request_offers_active_actor on public.request_offers;
create trigger request_offers_active_actor before insert or update on public.request_offers
  for each row execute function public.assert_active_actor();
drop trigger if exists order_messages_active_actor on public.order_messages;
create trigger order_messages_active_actor before insert on public.order_messages
  for each row execute function public.assert_active_actor();

-- ───────────── Customer service reads every order chat
drop policy if exists "support reads order chats" on public.order_messages;
create policy "support reads order chats" on public.order_messages
  for select to authenticated using (public.is_staff_support());

-- ───────────── The admin's audit log
create table if not exists public.admin_audit (
  id bigint generated always as identity primary key,
  actor_id uuid default auth.uid(),
  action text not null,
  target_user uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
alter table public.admin_audit enable row level security;
drop policy if exists "admin reads audit" on public.admin_audit;
create policy "admin reads audit" on public.admin_audit
  for select to authenticated using (public.is_admin());

-- ───────────── Hetta credit
create table if not exists public.customer_credits (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  amount_piasters int not null check (amount_piasters <> 0 and abs(amount_piasters) <= 100000000),
  kind text not null check (kind in ('refund', 'cashback', 'spent', 'returned', 'adjust')),
  ticket_id bigint references public.support_tickets (id) on delete set null,
  order_id bigint references public.orders (id) on delete set null,
  note text not null default '',
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);
create index if not exists customer_credits_user on public.customer_credits (user_id, created_at desc);
alter table public.customer_credits enable row level security;
drop policy if exists "own credit or staff" on public.customer_credits;
create policy "own credit or staff" on public.customer_credits
  for select to authenticated using (user_id = auth.uid() or public.is_staff_support());

create or replace function public.credit_balance(who uuid)
returns int language sql stable security definer set search_path = '' as $$
  select coalesce(sum(c.amount_piasters), 0)::int from public.customer_credits c where c.user_id = who;
$$;
revoke all on function public.credit_balance(uuid) from public, anon, authenticated;

create or replace function public.my_credit() returns int
language sql stable security definer set search_path = '' as $$
  select public.credit_balance(auth.uid());
$$;
revoke all on function public.my_credit() from public, anon;
grant execute on function public.my_credit() to authenticated;

alter table public.orders
  add column if not exists credit_piasters int not null default 0 check (credit_piasters >= 0);

-- Places the order like place_order_v3, then pays what it can from the
-- customer's credit, in the same transaction.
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

-- A cancelled order gives its credit back, once.
create or replace function public.return_credit_on_cancel() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.status = 'cancelled' and old.status <> 'cancelled' and new.credit_piasters > 0
     and not exists (select 1 from public.customer_credits c
                     where c.order_id = new.id and c.kind = 'returned') then
    insert into public.customer_credits (user_id, amount_piasters, kind, order_id, note)
    values (new.user_id, new.credit_piasters, 'returned', new.id, 'Order #' || new.id || ' cancelled');
  end if;
  return new;
end;
$$;
drop trigger if exists orders_return_credit on public.orders;
create trigger orders_return_credit after update of status on public.orders
  for each row execute function public.return_credit_on_cancel();

-- ───────────── Rider penalties (money a rider owes after a fraud report)
alter table public.rider_ledger drop constraint if exists rider_ledger_kind_check;
alter table public.rider_ledger add constraint rider_ledger_kind_check
  check (kind in ('collected', 'transfer', 'earning', 'settlement', 'penalty'));

create or replace function public.rider_wallet()
returns table (
  today_collected int, today_transfers int, today_earnings int,
  today_orders int, balance_due int, settled_total int
)
language sql stable security definer set search_path = '' as $$
  select
    coalesce(sum(l.amount_piasters) filter (where l.kind = 'collected'
      and l.created_at >= date_trunc('day', now())), 0)::int,
    coalesce(sum(l.amount_piasters) filter (where l.kind = 'transfer' and l.status <> 'disputed'
      and l.created_at >= date_trunc('day', now())), 0)::int,
    coalesce(sum(l.amount_piasters) filter (where l.kind = 'earning'
      and l.created_at >= date_trunc('day', now())), 0)::int,
    count(*) filter (where l.kind = 'earning'
      and l.created_at >= date_trunc('day', now()))::int,
    (coalesce(sum(l.amount_piasters) filter (where l.kind in ('collected', 'penalty')), 0)
     - coalesce(sum(l.amount_piasters) filter (where l.kind = 'earning'), 0)
     - coalesce(sum(l.amount_piasters) filter (where l.kind = 'settlement'), 0))::int,
    coalesce(sum(l.amount_piasters) filter (where l.kind = 'settlement'), 0)::int
  from public.rider_ledger l
  where l.rider_id = auth.uid();
$$;

-- ───────────── Fraud reports
alter table public.support_tickets
  add column if not exists kind text not null default 'general'
    check (kind in ('general', 'fraud')),
  add column if not exists rider_id uuid references public.profiles (id) on delete set null,
  add column if not exists claimed_piasters int check (claimed_piasters is null or claimed_piasters >= 0),
  add column if not exists refund_piasters int,
  add column if not exists resolution text,
  add column if not exists resolved_by uuid,
  add column if not exists resolved_at timestamptz;

-- The customer reports money lost on an order: the rider on the order is
-- named automatically, and the order chat is the evidence.
create or replace function public.open_fraud_report(
  order_id bigint, claimed_piasters int, body text
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
  ticket bigint;
begin
  select * into o from public.orders x where x.id = open_fraud_report.order_id;
  if o.id is null or o.user_id is distinct from auth.uid() then raise exception 'not allowed'; end if;
  if o.rider_id is null then raise exception 'no rider on this order'; end if;
  if coalesce(open_fraud_report.claimed_piasters, 0) not between 1 and 100000000 then
    raise exception 'invalid amount';
  end if;
  if length(trim(coalesce(open_fraud_report.body, ''))) < 10 then raise exception 'describe what happened'; end if;
  if exists (select 1 from public.support_tickets t
             where t.order_id = o.id and t.kind = 'fraud' and t.status <> 'resolved') then
    raise exception 'already reported';
  end if;

  insert into public.support_tickets (user_id, order_id, subject, kind, rider_id, claimed_piasters)
  values (auth.uid(), o.id, left('Money report · order #' || o.id, 120), 'fraud', o.rider_id,
          open_fraud_report.claimed_piasters)
  returning id into ticket;
  insert into public.ticket_messages (ticket_id, body, from_staff)
  values (ticket, left(trim(open_fraud_report.body), 2000), false);

  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  select p.id, 'support', 'Money report on order #' || o.id, 'بلاغ فلوس على الطلب رقم #' || o.id,
         public.egp(open_fraud_report.claimed_piasters) || ' EGP',
         public.egp(open_fraud_report.claimed_piasters) || ' ج.م'
  from public.profiles p where p.role in ('admin', 'support');
  return ticket;
end;
$$;
revoke all on function public.open_fraud_report(bigint, int, text) from public, anon;
grant execute on function public.open_fraud_report(bigint, int, text) to authenticated;

-- Reports with who opened them and, for money reports, the rider and the
-- amounts. Customers see their own; customer service and admins see all.
drop function if exists public.list_tickets();
create function public.list_tickets()
returns table (id bigint, order_id bigint, subject text, status text, created_at timestamptz,
               updated_at timestamptz, customer_name text, customer_email text,
               kind text, rider_id uuid, rider_name text, rider_phone text,
               claimed_piasters int, refund_piasters int, decided boolean)
language sql stable security definer set search_path = '' as $$
  select t.id, t.order_id, t.subject, t.status, t.created_at, t.updated_at,
         coalesce(p.full_name, ''), coalesce(u.email::text, ''),
         t.kind, t.rider_id, coalesce(rp.full_name, ''),
         case when public.is_staff_support() then coalesce(rp.phone, '') else '' end,
         t.claimed_piasters, t.refund_piasters, t.resolved_at is not null
  from public.support_tickets t
  left join public.profiles p on p.id = t.user_id
  left join auth.users u on u.id = t.user_id
  left join public.profiles rp on rp.id = t.rider_id
  where t.user_id = auth.uid() or public.is_staff_support()
  order by (t.status = 'resolved'), t.updated_at desc
  limit 300;
$$;
revoke all on function public.list_tickets() from public, anon;
grant execute on function public.list_tickets() to authenticated;

-- The admin's decision on a report.
--   refund_piasters  credit given to the customer (0 for none)
--   charge_rider     the refund becomes a penalty the rider owes
--   rider_action     'none', 'suspend' or 'ban'
create or replace function public.admin_resolve_report(
  ticket_id bigint, refund_piasters int, charge_rider boolean, rider_action text, note text
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  t public.support_tickets%rowtype;
  refund int := coalesce(admin_resolve_report.refund_piasters, 0);
  message text;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if admin_resolve_report.rider_action not in ('none', 'suspend', 'ban') then raise exception 'invalid action'; end if;
  if refund < 0 or refund > 100000000 then raise exception 'invalid amount'; end if;
  select * into t from public.support_tickets x where x.id = admin_resolve_report.ticket_id for update;
  if t.id is null then raise exception 'unknown report'; end if;
  if t.resolved_at is not null then raise exception 'already resolved'; end if;

  if refund > 0 then
    insert into public.customer_credits (user_id, amount_piasters, kind, ticket_id, order_id, note)
    values (t.user_id, refund, 'refund', t.id, t.order_id, left(coalesce(admin_resolve_report.note, ''), 300));
    if admin_resolve_report.charge_rider and t.rider_id is not null then
      insert into public.rider_ledger (rider_id, order_id, kind, method, amount_piasters, note)
      values (t.rider_id, t.order_id, 'penalty', 'cash', refund, 'Report #' || t.id);
    end if;
  end if;

  if t.rider_id is not null and admin_resolve_report.rider_action <> 'none' then
    update public.profiles p
    set account_status = case admin_resolve_report.rider_action when 'ban' then 'banned' else 'suspended' end,
        status_reason = left('Report #' || t.id || ': ' || coalesce(admin_resolve_report.note, ''), 300),
        status_changed_at = now()
    where p.id = t.rider_id and p.role <> 'admin';
  end if;

  message := 'Decision: ' || case when refund > 0
               then public.egp(refund) || ' EGP added to your Hetta credit. '
               else 'no refund. ' end
             || coalesce(nullif(trim(admin_resolve_report.note), ''), '');
  insert into public.ticket_messages (ticket_id, body, from_staff)
  values (t.id, left(message, 2000), true);
  update public.support_tickets x
  set status = 'resolved', refund_piasters = refund, resolution = left(coalesce(admin_resolve_report.note, ''), 1000),
      resolved_by = auth.uid(), resolved_at = now(), updated_at = now()
  where x.id = t.id;

  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  values (t.user_id, 'order',
          'Your report was decided', 'بلاغك اتحسم',
          case when refund > 0 then public.egp(refund) || ' EGP added to your Hetta credit' else 'Open the report to read the decision' end,
          case when refund > 0 then 'اتضاف ' || public.egp(refund) || ' ج.م لرصيدك في حتة' else 'افتح البلاغ وشوف القرار' end);

  insert into public.admin_audit (action, target_user, details)
  values ('resolve_report', t.rider_id, jsonb_build_object(
    'ticket', t.id, 'customer', t.user_id, 'refund', refund,
    'charge_rider', admin_resolve_report.charge_rider, 'rider_action', admin_resolve_report.rider_action));
end;
$$;
revoke all on function public.admin_resolve_report(bigint, int, boolean, text, text) from public, anon;
grant execute on function public.admin_resolve_report(bigint, int, boolean, text, text) to authenticated;

-- Cashback or a correction to a customer's credit, outside a report.
create or replace function public.admin_grant_credit(target uuid, amount_piasters int, note text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if coalesce(admin_grant_credit.amount_piasters, 0) = 0
     or abs(admin_grant_credit.amount_piasters) > 100000000 then
    raise exception 'invalid amount';
  end if;
  if not exists (select 1 from auth.users u where u.id = admin_grant_credit.target) then
    raise exception 'no such account';
  end if;
  if public.credit_balance(admin_grant_credit.target) + admin_grant_credit.amount_piasters < 0 then
    raise exception 'credit cannot go below zero';
  end if;
  insert into public.customer_credits (user_id, amount_piasters, kind, note)
  values (admin_grant_credit.target, admin_grant_credit.amount_piasters,
          case when admin_grant_credit.amount_piasters > 0 then 'cashback' else 'adjust' end,
          left(coalesce(admin_grant_credit.note, ''), 300));
  if admin_grant_credit.amount_piasters > 0 then
    insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
    values (admin_grant_credit.target, 'reward', 'You got Hetta credit', 'وصلك رصيد في حتة',
            public.egp(admin_grant_credit.amount_piasters) || ' EGP to spend on your next order',
            public.egp(admin_grant_credit.amount_piasters) || ' ج.م تقدر تطلب بيهم');
  end if;
  insert into public.admin_audit (action, target_user, details)
  values ('grant_credit', admin_grant_credit.target,
          jsonb_build_object('amount', admin_grant_credit.amount_piasters, 'note', admin_grant_credit.note));
end;
$$;
revoke all on function public.admin_grant_credit(uuid, int, text) from public, anon;
grant execute on function public.admin_grant_credit(uuid, int, text) to authenticated;

-- ───────────── Accounts
-- Every account, searched by email, name or phone (accents and case
-- ignored, Arabic letters folded like the product search).
create or replace function public.admin_accounts(q text default '', max_rows int default 100)
returns table (
  id uuid, email text, full_name text, phone text, role text, account_status text,
  status_reason text, created_at timestamptz, orders int, credit_piasters int, reports int
)
language plpgsql stable security definer set search_path = '' as $$
declare f text := public.search_fold(trim(coalesce(q, '')));
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  return query
    select u.id, u.email::text, coalesce(p.full_name, ''), coalesce(p.phone, ''),
           coalesce(p.role, 'customer'), coalesce(p.account_status, 'active'),
           coalesce(p.status_reason, ''), u.created_at,
           (select count(*)::int from public.orders o where o.user_id = u.id or o.rider_id = u.id),
           public.credit_balance(u.id),
           (select count(*)::int from public.support_tickets t where t.rider_id = u.id and t.kind = 'fraud')
    from auth.users u
    left join public.profiles p on p.id = u.id
    where f = ''
       or public.search_fold(u.email) like '%' || f || '%'
       or public.search_fold(coalesce(p.full_name, '')) like '%' || f || '%'
       or regexp_replace(coalesce(p.phone, ''), '\D', '', 'g') like '%' || regexp_replace(f, '\D', '', 'g') || '%'
          and regexp_replace(f, '\D', '', 'g') <> ''
    order by u.created_at desc
    limit least(greatest(coalesce(max_rows, 100), 1), 300);
end;
$$;
revoke all on function public.admin_accounts(text, int) from public, anon;
grant execute on function public.admin_accounts(text, int) to authenticated;

create or replace function public.admin_set_account_status(target uuid, new_status text, reason text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if new_status not in ('active', 'suspended', 'banned') then raise exception 'invalid status'; end if;
  if target = auth.uid() then raise exception 'not on your own account'; end if;
  update public.profiles p
  set account_status = new_status, status_reason = left(coalesce(reason, ''), 300), status_changed_at = now()
  where p.id = target and p.role <> 'admin';
  if not found then raise exception 'no such account'; end if;
  insert into public.admin_audit (action, target_user, details)
  values ('set_status', target, jsonb_build_object('status', new_status, 'reason', reason));
end;
$$;
revoke all on function public.admin_set_account_status(uuid, text, text) from public, anon;
grant execute on function public.admin_set_account_status(uuid, text, text) to authenticated;

-- Deletes the account. Its orders, chats, ledger and reports stay as the
-- evidence a dispute or a police report needs (the foreign keys would
-- otherwise erase them), so the account is erased instead: personal data
-- cleared, the email freed, sign-in blocked for good and every session
-- ended. The audit log keeps who deleted whom.
create or replace function public.admin_delete_account(target uuid, reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  who text;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if target = auth.uid() then raise exception 'not on your own account'; end if;
  if exists (select 1 from public.profiles p where p.id = target and p.role = 'admin') then
    raise exception 'admins cannot be deleted';
  end if;
  if exists (select 1 from public.orders o
             where (o.rider_id = target or o.user_id = target)
               and o.status in ('pending', 'preparing', 'onTheWay')) then
    raise exception 'account has open orders';
  end if;
  select u.email into who from auth.users u where u.id = target;
  if who is null then raise exception 'no such account'; end if;

  insert into public.admin_audit (action, target_user, details)
  values ('delete_account', target, jsonb_build_object('email', who, 'reason', reason));

  update public.profiles p
  set full_name = 'Deleted account', phone = '', city = '', avatar_url = '',
      account_status = 'banned', status_reason = left('Deleted: ' || coalesce(reason, ''), 300),
      status_changed_at = now()
  where p.id = target;
  delete from public.addresses a where a.user_id = target;
  delete from auth.sessions s where s.user_id = target;
  delete from auth.identities i where i.user_id = target;
  update auth.users u
  set email = 'deleted+' || u.id || '@hetta.invalid', phone = null,
      encrypted_password = '', banned_until = 'infinity',
      raw_user_meta_data = '{}'::jsonb
  where u.id = target;
end;
$$;
revoke all on function public.admin_delete_account(uuid, text) from public, anon;
grant execute on function public.admin_delete_account(uuid, text) to authenticated;

-- The account's owner deletes it from the app (Google Play requires it).
-- Same erase as the admin's: personal data goes, orders and payments stay.
create or replace function public.delete_my_account(reason text default '')
returns void language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
begin
  if me is null then raise exception 'not signed in'; end if;
  if exists (select 1 from public.profiles p where p.id = me and p.role = 'admin') then
    raise exception 'admins cannot be deleted';
  end if;
  if exists (select 1 from public.orders o
             where (o.rider_id = me or o.user_id = me)
               and o.status in ('pending', 'preparing', 'onTheWay')) then
    raise exception 'account has open orders';
  end if;
  insert into public.admin_audit (actor_id, action, target_user, details)
  values (me, 'delete_own_account', me, jsonb_build_object(
    'email', (select u.email from auth.users u where u.id = me), 'reason', left(coalesce(reason, ''), 300)));
  update public.profiles p
  set full_name = 'Deleted account', phone = '', city = '', avatar_url = '',
      account_status = 'banned', status_reason = 'Deleted by the owner', status_changed_at = now()
  where p.id = me;
  delete from public.addresses a where a.user_id = me;
  delete from auth.sessions s where s.user_id = me;
  delete from auth.identities i where i.user_id = me;
  update auth.users u
  set email = 'deleted+' || u.id || '@hetta.invalid', phone = null,
      encrypted_password = '', banned_until = 'infinity',
      raw_user_meta_data = '{}'::jsonb
  where u.id = me;
end;
$$;
revoke all on function public.delete_my_account(text) from public, anon;
grant execute on function public.delete_my_account(text) to authenticated;

-- ───────────── Evidence for a police report
-- One plain-text record of a money report for customer service and the
-- admin: who, which order, every payment with its reference, the pickup
-- photo and the order chat with times (Cairo time).
create or replace function public.admin_evidence_report(ticket_id bigint)
returns text language plpgsql stable security definer set search_path = '' as $$
declare
  t public.support_tickets%rowtype;
  o public.orders%rowtype;
  out text := '';
  line record;
  tz text := 'Africa/Cairo';
begin
  if not public.is_staff_support() then raise exception 'not allowed'; end if;
  select * into t from public.support_tickets x where x.id = admin_evidence_report.ticket_id;
  if t.id is null then raise exception 'unknown report'; end if;
  select * into o from public.orders x where x.id = t.order_id;

  out := 'HETTA - MONEY REPORT #' || t.id || E'\n'
      || 'Generated: ' || to_char(now() at time zone tz, 'YYYY-MM-DD HH24:MI') || ' (Cairo)' || E'\n\n'
      || 'CUSTOMER' || E'\n'
      || (select '  ' || coalesce(nullif(p.full_name, ''), '-') || ' | ' || coalesce(u.email, '-')
                 || ' | ' || coalesce(nullif(p.phone, ''), '-')
          from auth.users u left join public.profiles p on p.id = u.id where u.id = t.user_id) || E'\n'
      || 'RIDER' || E'\n'
      || coalesce((select '  ' || coalesce(nullif(p.full_name, ''), '-') || ' | ' || coalesce(u.email, '-')
                          || ' | ' || coalesce(nullif(p.phone, ''), '-') || ' | id ' || u.id
                   from auth.users u left join public.profiles p on p.id = u.id where u.id = t.rider_id), '  -') || E'\n\n'
      || 'CLAIM: ' || coalesce(public.egp(t.claimed_piasters), '-') || ' EGP' || E'\n'
      || 'STATUS: ' || t.status || case when t.resolved_at is null then '' else ' | refunded ' || public.egp(t.refund_piasters) || ' EGP' end || E'\n\n';

  if o.id is not null then
    out := out || 'ORDER #' || o.id || E'\n'
        || '  Placed: ' || to_char(o.created_at at time zone tz, 'YYYY-MM-DD HH24:MI') || E'\n'
        || '  Status: ' || o.status || coalesce(' | delivered ' || to_char(o.delivered_at at time zone tz, 'YYYY-MM-DD HH24:MI'), '') || E'\n'
        || '  Address: ' || coalesce(o.address_text, '-') || E'\n'
        || '  Pickup: ' || coalesce(nullif(o.pickup_label, ''), '-') || E'\n'
        || '  Goods ' || public.egp(o.subtotal_piasters) || ' + delivery ' || public.egp(o.delivery_fee_piasters)
        || ' - discount ' || public.egp(coalesce(o.discount_piasters, 0))
        || ' - credit ' || public.egp(o.credit_piasters) || ' = to pay ' || public.egp(o.total_piasters) || ' EGP' || E'\n'
        || '  Payment: ' || o.payment_method || coalesce(' | ref ' || nullif(o.payment_reference, ''), '') || E'\n'
        || '  Pickup photo: ' || coalesce(o.pickup_photo_url, '-') || E'\n\n'
        || 'PAYMENTS RECORDED' || E'\n';
    for line in
      select l.created_at, l.kind, l.method, l.amount_piasters, l.reference, l.status
      from public.rider_ledger l where l.order_id = o.id order by l.created_at
    loop
      out := out || '  ' || to_char(line.created_at at time zone tz, 'YYYY-MM-DD HH24:MI') || ' | ' || line.kind
          || ' | ' || line.method || ' | ' || public.egp(line.amount_piasters) || ' EGP'
          || coalesce(' | ref ' || nullif(line.reference, ''), '') || ' | ' || line.status || E'\n';
    end loop;
    out := out || E'\nORDER CHAT' || E'\n';
    for line in
      select m.created_at, m.kind, m.body, coalesce(nullif(p.full_name, ''), 'system') as who
      from public.order_messages m left join public.profiles p on p.id = m.sender_id
      where m.order_id = o.id order by m.created_at
    loop
      out := out || '  ' || to_char(line.created_at at time zone tz, 'YYYY-MM-DD HH24:MI') || ' | ' || line.who
          || ' | ' || line.kind || ' | ' || replace(line.body, E'\n', ' ') || E'\n';
    end loop;
  end if;

  out := out || E'\nREPORT THREAD' || E'\n';
  for line in
    select m.created_at, m.from_staff, m.body from public.ticket_messages m
    where m.ticket_id = t.id order by m.created_at
  loop
    out := out || '  ' || to_char(line.created_at at time zone tz, 'YYYY-MM-DD HH24:MI') || ' | '
        || case when line.from_staff then 'Hetta' else 'Customer' end || ' | ' || replace(line.body, E'\n', ' ') || E'\n';
  end loop;
  return out;
end;
$$;
revoke all on function public.admin_evidence_report(bigint) from public, anon;
grant execute on function public.admin_evidence_report(bigint) to authenticated;

-- ───────────── Readable amounts in the older money messages
create or replace function public.post_payment_message(entry_id bigint)
returns void language plpgsql security definer set search_path = '' as $$
declare
  e public.rider_ledger%rowtype;
  o public.orders%rowtype;
  msg bigint;
begin
  select * into e from public.rider_ledger where id = post_payment_message.entry_id;
  select * into o from public.orders where id = e.order_id;
  if o.id is null then return; end if;
  insert into public.order_messages (order_id, sender_id, body, kind)
  values (o.id, e.rider_id,
          left(e.id || '|' || e.method || '|' || e.amount_piasters || '|'
               || replace(e.reference, '|', '/') || '|' || e.status, 1000),
          'payment')
  returning id into msg;
  update public.rider_ledger set message_id = msg where id = e.id;

  if e.status = 'pending' then
    insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
    values (
      o.user_id, 'order', o.id,
      'Confirm your transfer', 'أكد التحويل',
      'Your rider recorded ' || public.egp(e.amount_piasters) || ' EGP. Was it you?',
      'الطيار سجّل ' || public.egp(e.amount_piasters) || ' ج.م. ده تحويلك؟'
    );
  end if;
end;
$$;
revoke all on function public.post_payment_message(bigint) from public, anon, authenticated;

create or replace function public.notify_request_offer() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  r public.custom_requests%rowtype;
  total text := public.egp(new.items_piasters + new.delivery_piasters + new.extra_piasters);
begin
  select * into r from public.custom_requests where id = new.request_id;
  if r.id is null then return new; end if;
  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  values (
    r.user_id, 'order',
    'A rider sent you a price', 'طيار بعتلك سعر',
    left(r.description, 80) || ' · ' || total || ' EGP',
    left(r.description, 80) || ' · ' || total || ' ج.م'
  );
  return new;
end;
$$;
