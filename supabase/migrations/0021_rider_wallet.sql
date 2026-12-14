-- Every pound a rider takes is recorded, and every record shows in the
-- order chat so the admin can review it.
--
-- rider_ledger holds:
--   collected  cash (or card) the rider took from the customer
--   transfer   an InstaPay / Vodafone Cash transfer; the customer confirms
--              it in the chat or marks it "not me", which opens a report
--   earning    what the rider earned on a delivered order
--   settlement money the rider handed to the company (recorded by admin)
--
-- On delivery the order's payment and the rider's earning are written
-- automatically if the rider has not recorded the payment already.
--
-- Chat card body: "<entry id>|<method>|<amount>|<reference>|<status>".
--
-- Safe to run more than once.

create table if not exists public.rider_ledger (
  id bigint generated always as identity primary key,
  rider_id uuid not null references public.profiles (id) on delete cascade,
  order_id bigint references public.orders (id) on delete set null,
  kind text not null check (kind in ('collected', 'transfer', 'earning', 'settlement')),
  method text not null default 'cash'
    check (method in ('cash', 'card', 'wallet', 'instapay', 'vodafone_cash')),
  amount_piasters int not null check (amount_piasters between 0 and 100000000),
  reference text not null default '',
  note text not null default '',
  status text not null default 'confirmed' check (status in ('confirmed', 'pending', 'disputed')),
  message_id bigint references public.order_messages (id) on delete set null,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);
create index if not exists rider_ledger_rider on public.rider_ledger (rider_id, created_at desc);
create index if not exists rider_ledger_order on public.rider_ledger (order_id);
create unique index if not exists rider_ledger_one_earning
  on public.rider_ledger (order_id) where kind = 'earning';
alter table public.rider_ledger enable row level security;

drop policy if exists "ledger visible to its people" on public.rider_ledger;
create policy "ledger visible to its people" on public.rider_ledger
  for select to authenticated using (
    rider_id = auth.uid() or public.is_admin()
    or exists (select 1 from public.orders o where o.id = order_id and o.user_id = auth.uid())
  );

-- Writes the payment card into the order chat; a transfer asks the
-- customer to confirm it.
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
      'Your rider recorded ' || (e.amount_piasters / 100.0)::text || ' EGP. Was it you?',
      'الطيار سجّل ' || (e.amount_piasters / 100.0)::text || ' ج.م. ده تحويلك؟'
    );
  end if;
end;
$$;
revoke all on function public.post_payment_message(bigint) from public, anon, authenticated;

-- The rider records money taken for an order they carry.
create or replace function public.rider_record_payment(
  order_id bigint, method text, amount_piasters int, reference text default ''
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
  ref text := left(trim(coalesce(rider_record_payment.reference, '')), 100);
  is_transfer boolean := rider_record_payment.method in ('instapay', 'vodafone_cash');
  new_id bigint;
begin
  select * into o from public.orders x where x.id = rider_record_payment.order_id;
  if o.id is null or o.rider_id is distinct from auth.uid() then raise exception 'not allowed'; end if;
  if o.status = 'cancelled' then raise exception 'order is closed'; end if;
  if rider_record_payment.method not in ('cash', 'card', 'instapay', 'vodafone_cash') then
    raise exception 'unknown payment method';
  end if;
  if coalesce(rider_record_payment.amount_piasters, 0) not between 1 and 100000000 then
    raise exception 'invalid amount';
  end if;
  if is_transfer and length(ref) < 4 then raise exception 'payment reference required'; end if;

  insert into public.rider_ledger (rider_id, order_id, kind, method, amount_piasters, reference, status)
  values (o.rider_id, o.id,
          case when is_transfer then 'transfer' else 'collected' end,
          rider_record_payment.method, rider_record_payment.amount_piasters, ref,
          case when is_transfer then 'pending' else 'confirmed' end)
  returning id into new_id;
  perform public.post_payment_message(new_id);
  return new_id;
end;
$$;
revoke all on function public.rider_record_payment(bigint, text, int, text) from public, anon;
grant execute on function public.rider_record_payment(bigint, text, int, text) to authenticated;

-- The customer confirms a payment or says it was not them. "Not me" opens
-- a report that reaches every customer-service account.
create or replace function public.customer_answer_payment(entry_id bigint, ok boolean)
returns void language plpgsql security definer set search_path = '' as $$
declare
  e public.rider_ledger%rowtype;
  o public.orders%rowtype;
  answer text := case when customer_answer_payment.ok then 'confirmed' else 'disputed' end;
  ticket bigint;
begin
  select * into e from public.rider_ledger where id = customer_answer_payment.entry_id for update;
  select * into o from public.orders where id = e.order_id;
  if e.id is null or o.user_id is distinct from auth.uid()
     or e.kind not in ('collected', 'transfer') or e.status = 'disputed' then
    raise exception 'not allowed';
  end if;
  update public.rider_ledger set status = answer where id = e.id;
  update public.order_messages
  set body = left(e.id || '|' || e.method || '|' || e.amount_piasters || '|'
                  || replace(e.reference, '|', '/') || '|' || answer, 1000)
  where id = e.message_id;

  if not ok then
    insert into public.support_tickets (user_id, order_id, subject)
    values (auth.uid(), o.id, left('Payment dispute #' || o.id || ' · ' || (e.amount_piasters / 100.0)::text, 120))
    returning id into ticket;
    insert into public.ticket_messages (ticket_id, body)
    values (ticket, left('Payment ' || e.method || ' ' || (e.amount_piasters / 100.0)::text
                         || ' EGP, reference "' || e.reference || '" was not made by me.', 2000));
  end if;
end;
$$;
revoke all on function public.customer_answer_payment(bigint, boolean) from public, anon;
grant execute on function public.customer_answer_payment(bigint, boolean) to authenticated;

-- On delivery: the payment (unless already recorded) and the earning.
create or replace function public.ledger_on_delivery() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  is_transfer boolean := new.payment_method in ('instapay', 'vodafone_cash');
  new_id bigint;
  earned int;
begin
  if new.status <> 'delivered' or old.status = 'delivered' or new.rider_id is null then
    return new;
  end if;
  if not exists (select 1 from public.rider_ledger l
                 where l.order_id = new.id and l.kind in ('collected', 'transfer')) then
    insert into public.rider_ledger (rider_id, order_id, kind, method, amount_piasters, reference, status, created_by)
    values (new.rider_id, new.id,
            case when is_transfer then 'transfer' else 'collected' end,
            new.payment_method, new.total_piasters, coalesce(new.payment_reference, ''),
            case when is_transfer then 'pending' else 'confirmed' end, new.rider_id)
    returning id into new_id;
    perform public.post_payment_message(new_id);
  end if;

  earned := coalesce(new.delivery_fee_piasters, 0)
          + case when new.extra_fee_status = 'accepted' then coalesce(new.extra_fee_piasters, 0) else 0 end;
  insert into public.rider_ledger (rider_id, order_id, kind, method, amount_piasters, created_by)
  values (new.rider_id, new.id, 'earning', 'cash', earned, new.rider_id)
  on conflict do nothing;
  return new;
end;
$$;
drop trigger if exists orders_ledger_on_delivery on public.orders;
create trigger orders_ledger_on_delivery after update of status on public.orders
  for each row execute function public.ledger_on_delivery();

-- The rider's money: today and what they owe the company.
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
    (coalesce(sum(l.amount_piasters) filter (where l.kind = 'collected'), 0)
     - coalesce(sum(l.amount_piasters) filter (where l.kind = 'earning'), 0)
     - coalesce(sum(l.amount_piasters) filter (where l.kind = 'settlement'), 0))::int,
    coalesce(sum(l.amount_piasters) filter (where l.kind = 'settlement'), 0)::int
  from public.rider_ledger l
  where l.rider_id = auth.uid();
$$;
revoke all on function public.rider_wallet() from public, anon;
grant execute on function public.rider_wallet() to authenticated;

-- The admin's review: every record with what to look at.
create or replace function public.admin_ledger(flagged_only boolean default false)
returns table (
  id bigint, created_at timestamptz, rider_id uuid, rider_name text, order_id bigint,
  customer_name text, kind text, method text, amount_piasters int, reference text,
  status text, order_total_piasters int, flagged boolean
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  return query
    select * from (
      select l.id, l.created_at, l.rider_id, coalesce(rp.full_name, ''), l.order_id,
             coalesce(cp.full_name, ''), l.kind, l.method, l.amount_piasters, l.reference,
             l.status, o.total_piasters,
             (l.status = 'disputed'
              or (l.kind in ('collected', 'transfer') and o.id is not null
                  and l.amount_piasters <> o.total_piasters)
              or (l.status = 'pending' and l.created_at < now() - interval '1 day')) as flagged
      from public.rider_ledger l
      left join public.profiles rp on rp.id = l.rider_id
      left join public.orders o on o.id = l.order_id
      left join public.profiles cp on cp.id = o.user_id
    ) x
    where not admin_ledger.flagged_only or x.flagged
    order by x.created_at desc
    limit 300;
end;
$$;
revoke all on function public.admin_ledger(boolean) from public, anon;
grant execute on function public.admin_ledger(boolean) to authenticated;

-- The admin records money a rider handed in.
create or replace function public.admin_record_settlement(rider uuid, amount_piasters int, note text default '')
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if not exists (select 1 from public.profiles p where p.id = admin_record_settlement.rider and p.role = 'rider') then
    raise exception 'no such rider';
  end if;
  if coalesce(admin_record_settlement.amount_piasters, 0) not between 1 and 100000000 then
    raise exception 'invalid amount';
  end if;
  insert into public.rider_ledger (rider_id, kind, method, amount_piasters, note)
  values (admin_record_settlement.rider, 'settlement', 'cash',
          admin_record_settlement.amount_piasters, left(coalesce(admin_record_settlement.note, ''), 300));
end;
$$;
revoke all on function public.admin_record_settlement(uuid, int, text) from public, anon;
grant execute on function public.admin_record_settlement(uuid, int, text) to authenticated;
