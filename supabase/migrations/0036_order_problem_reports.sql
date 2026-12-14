-- 0036: "Problem with my order" reports, and making it right.
--
-- 1. The customer reports a problem on one of their own orders: what
--    happened and, if they like, a screenshot. The server writes the first
--    message with everything customer service needs (the customer's name,
--    phone and email, and the order's number, total, items, address and
--    payment), so the order number is fixed and the details can't be faked.
--    An open report on the same order is reused instead of a second one.
-- 2. Screenshots go to a private bucket, each customer in their own folder;
--    the customer and customer service read them through signed links.
-- 3. Customer service makes it right: Hetta credit for the next order, or a
--    discount code only that customer can use, once. Each report gets one
--    of each at most, and every one is posted in the thread, sent to the
--    customer and written to the audit log.
-- 4. The money report against a rider is closed to new reports. The ones
--    already open stay readable.

-- ───────────── Screenshots: a private bucket
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('report-photos', 'report-photos', false, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
  set public = false, file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "users add their own report photos" on storage.objects;
create policy "users add their own report photos" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'report-photos' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "own report photos or customer service" on storage.objects;
create policy "own report photos or customer service" on storage.objects
  for select to authenticated
  using (bucket_id = 'report-photos'
         and ((storage.foldername(name))[1] = auth.uid()::text or public.is_staff_support()));

alter table public.ticket_messages
  add column if not exists attachment_path text;

-- A discount code may belong to one customer and the report it made right.
alter table public.promo_codes
  add column if not exists user_id uuid references auth.users (id) on delete cascade,
  add column if not exists ticket_id bigint references public.support_tickets (id) on delete set null;

alter table public.support_tickets drop constraint if exists support_tickets_kind_check;
alter table public.support_tickets add constraint support_tickets_kind_check
  check (kind in ('general', 'fraud', 'order'));

-- ───────────── The report
create or replace function public.open_order_report(
  order_id bigint, body text, photo_path text default null
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
  who public.profiles%rowtype;
  mail text;
  ticket bigint;
  lines text;
  details text;
  photo text := nullif(trim(coalesce(open_order_report.photo_path, '')), '');
  told text := trim(coalesce(open_order_report.body, ''));
begin
  if auth.uid() is null then raise exception 'not allowed'; end if;
  select * into o from public.orders x where x.id = open_order_report.order_id;
  if o.id is null or o.user_id <> auth.uid() then raise exception 'unknown order'; end if;
  if length(told) < 5 then raise exception 'describe what happened'; end if;
  if photo is not null and (
       left(photo, 37) <> auth.uid()::text || '/'
       or not exists (select 1 from storage.objects s
                      where s.bucket_id = 'report-photos' and s.name = photo)) then
    raise exception 'unknown photo';
  end if;

  -- One open report per order: a second message joins the first.
  perform pg_advisory_xact_lock(hashtext('order-report:' || o.id));
  select t.id into ticket from public.support_tickets t
  where t.order_id = o.id and t.user_id = auth.uid() and t.kind = 'order' and t.status <> 'resolved'
  order by t.id desc limit 1;
  if ticket is not null then
    insert into public.ticket_messages (ticket_id, body, from_staff, attachment_path)
    values (ticket, left(told, 2000), false, photo);
    return ticket;
  end if;

  select * into who from public.profiles p where p.id = auth.uid();
  select u.email::text into mail from auth.users u where u.id = auth.uid();
  select string_agg(i.quantity || '× ' || i.name, E'\n' order by i.id) into lines
  from public.order_items i where i.order_id = o.id;

  details := 'Order #' || o.id || ' · ' || o.status || E'\n'
    || 'Customer: ' || coalesce(nullif(who.full_name, ''), '-') || E'\n'
    || 'Phone: ' || coalesce(nullif(who.phone, ''), '-') || E'\n'
    || 'Email: ' || coalesce(mail, '-') || E'\n'
    || 'Total: ' || public.egp(o.total_piasters) || ' EGP · ' || coalesce(o.payment_method, 'cash') || E'\n'
    || 'Address: ' || coalesce(nullif(o.address_text, ''), '-') || E'\n'
    || coalesce(lines, '') || E'\n\n'
    || told;

  insert into public.support_tickets (user_id, order_id, subject, kind)
  values (auth.uid(), o.id, 'Order #' || o.id || ' · ' || left(told, 80), 'order')
  returning id into ticket;
  insert into public.ticket_messages (ticket_id, body, from_staff, attachment_path)
  values (ticket, left(details, 2000), false, photo);
  return ticket;
end;
$$;
revoke all on function public.open_order_report(bigint, text, text) from public, anon;
grant execute on function public.open_order_report(bigint, text, text) to authenticated;

-- ───────────── Reports with the customer's phone for customer service
drop function if exists public.list_tickets();
create function public.list_tickets()
returns table (id bigint, order_id bigint, subject text, status text, created_at timestamptz,
               updated_at timestamptz, customer_name text, customer_email text,
               kind text, rider_id uuid, rider_name text, rider_phone text,
               claimed_piasters int, refund_piasters int, decided boolean,
               customer_phone text, credit_given int, code_given text)
language sql stable security definer set search_path = '' as $$
  select t.id, t.order_id, t.subject, t.status, t.created_at, t.updated_at,
         coalesce(p.full_name, ''), coalesce(u.email::text, ''),
         t.kind, t.rider_id, coalesce(rp.full_name, ''),
         case when public.is_staff_support() then coalesce(rp.phone, '') else '' end,
         t.claimed_piasters, t.refund_piasters, t.resolved_at is not null,
         case when public.is_staff_support() then coalesce(p.phone, '') else '' end,
         coalesce((select sum(c.amount_piasters) from public.customer_credits c
                   where c.ticket_id = t.id and c.amount_piasters > 0), 0)::int,
         coalesce((select pc.code from public.promo_codes pc where pc.ticket_id = t.id limit 1), '')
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

-- ───────────── Making it right: Hetta credit
create or replace function public.support_give_credit(
  ticket_id bigint, amount_piasters int, note text default ''
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  t public.support_tickets%rowtype;
  amount int := coalesce(support_give_credit.amount_piasters, 0);
  cap int := 50000;
  order_total int;
begin
  if not public.is_staff_support() then raise exception 'not allowed'; end if;
  select * into t from public.support_tickets x where x.id = support_give_credit.ticket_id for update;
  if t.id is null then raise exception 'unknown report'; end if;
  if t.order_id is not null then
    select o.total_piasters + o.credit_piasters into order_total from public.orders o where o.id = t.order_id;
    cap := least(cap, greatest(coalesce(order_total, cap), 100));
  end if;
  if amount < 100 or amount > cap then raise exception 'invalid amount'; end if;
  if exists (select 1 from public.customer_credits c
             where c.ticket_id = t.id and c.amount_piasters > 0) then
    raise exception 'already compensated';
  end if;

  insert into public.customer_credits (user_id, amount_piasters, kind, ticket_id, order_id, note)
  values (t.user_id, amount, 'refund', t.id, t.order_id,
          left(coalesce(nullif(trim(support_give_credit.note), ''), 'Report #' || t.id), 300));
  -- A staff message: the customer is told by the reply trigger.
  insert into public.ticket_messages (ticket_id, body, from_staff)
  values (t.id, 'We added ' || public.egp(amount) || ' EGP to your Hetta credit for your next order. '
                || 'ضفنا ' || public.egp(amount) || ' ج.م لرصيدك في حتة تقدر تطلب بيهم.', true);
  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (t.user_id, 'reward', t.order_id, 'You got Hetta credit', 'وصلك رصيد في حتة',
          public.egp(amount) || ' EGP to spend on your next order',
          public.egp(amount) || ' ج.م تقدر تطلب بيهم');
  insert into public.admin_audit (action, target_user, details)
  values ('report_credit', t.user_id,
          jsonb_build_object('ticket', t.id, 'amount', amount, 'note', support_give_credit.note));
end;
$$;
revoke all on function public.support_give_credit(bigint, int, text) from public, anon;
grant execute on function public.support_give_credit(bigint, int, text) to authenticated;

-- ───────────── Making it right: a discount code for that customer only
create or replace function public.valid_promo(code text)
returns public.promo_codes language sql stable security definer set search_path = '' as $$
  select * from public.promo_codes p
  where p.code = upper(trim(valid_promo.code)) and p.active
    and (p.expires_at is null or p.expires_at > now())
    and (p.max_uses is null or p.used < p.max_uses)
    and (p.user_id is null or p.user_id = auth.uid())
  limit 1;
$$;
revoke all on function public.valid_promo(text) from public, anon, authenticated;

create or replace function public.support_send_code(ticket_id bigint, percent_off int)
returns text
language plpgsql security definer set search_path = '' as $$
declare
  t public.support_tickets%rowtype;
  new_code text;
begin
  if not public.is_staff_support() then raise exception 'not allowed'; end if;
  if coalesce(support_send_code.percent_off, 0) not between 5 and 50 then
    raise exception 'invalid percent';
  end if;
  select * into t from public.support_tickets x where x.id = support_send_code.ticket_id for update;
  if t.id is null then raise exception 'unknown report'; end if;
  if exists (select 1 from public.promo_codes p where p.ticket_id = t.id) then
    raise exception 'already compensated';
  end if;

  loop
    new_code := 'SORRY' || upper(substr(md5(gen_random_uuid()::text), 1, 6));
    exit when not exists (select 1 from public.promo_codes p where p.code = new_code);
  end loop;
  insert into public.promo_codes (code, percent_off, active, kind, expires_at, max_uses, user_id, ticket_id)
  values (new_code, support_send_code.percent_off, true, 'order', now() + interval '30 days', 1,
          t.user_id, t.id);

  insert into public.ticket_messages (ticket_id, body, from_staff)
  values (t.id, 'Your code ' || new_code || ' takes ' || support_send_code.percent_off
                || '% off your next order (30 days). '
                || 'كود ' || new_code || ' بخصم ' || support_send_code.percent_off
                || '% على طلبك الجاي (30 يوم).', true);
  insert into public.notifications (user_id, type, order_id, title_en, title_ar, body_en, body_ar)
  values (t.user_id, 'reward', t.order_id, 'A discount code for you', 'وصلك كود خصم',
          new_code || ' · ' || support_send_code.percent_off || '% off',
          new_code || ' · خصم ' || support_send_code.percent_off || '%');
  insert into public.admin_audit (action, target_user, details)
  values ('report_code', t.user_id,
          jsonb_build_object('ticket', t.id, 'code', new_code, 'percent', support_send_code.percent_off));
  return new_code;
end;
$$;
revoke all on function public.support_send_code(bigint, int) from public, anon;
grant execute on function public.support_send_code(bigint, int) to authenticated;

-- ───────────── No new money reports against riders
revoke all on function public.open_fraud_report(bigint, int, text) from public, anon, authenticated;

-- ───────────── A general report names only the customer's own orders
create or replace function public.open_support_ticket(
  subject text,
  body text,
  order_id bigint default null
) returns bigint
language plpgsql security invoker set search_path = '' as $$
declare
  ticket_id bigint;
begin
  if open_support_ticket.order_id is not null and not public.is_staff_support()
     and not exists (select 1 from public.orders o
                     where o.id = open_support_ticket.order_id and o.user_id = auth.uid()) then
    raise exception 'unknown order';
  end if;

  insert into public.support_tickets (subject, order_id)
  values (open_support_ticket.subject, open_support_ticket.order_id)
  returning id into ticket_id;

  insert into public.ticket_messages (ticket_id, body, from_staff)
  values (ticket_id, open_support_ticket.body, public.is_staff_support());

  return ticket_id;
end;
$$;
revoke all on function public.open_support_ticket(text, text, bigint) from public, anon;
grant execute on function public.open_support_ticket(text, text, bigint) to authenticated;
