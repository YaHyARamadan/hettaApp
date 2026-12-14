-- The rider's wallet (December 2026).
--
-- Every rider starts at 0. Each line of rider_ledger now carries
-- wallet_piasters: what it does to the wallet, plus or minus. Older lines
-- carry 0, so the past never moves the balance. The balance is the sum.
--
--   earning (written on delivery)
--     cash order   the rider took the cash and paid the store, so they keep
--                  the delivery money; the company's part of it leaves the
--                  wallet:  wallet += earning - (total - subtotal)
--                  (a free or discounted delivery can make it a plus)
--     paid online  card, InstaPay, Vodafone Cash or the Hetta wallet: the
--                  money reached the company; the rider's share goes in:
--                  wallet += earning
--   settlement     the rider paid the company:     wallet += amount
--   penalty        after a fraud report:            wallet -= amount
--   withdrawal     the admin paid the rider out:    wallet -= amount
--
-- At or below the admin's limit (app_settings.rider_min_balance_piasters,
-- -100 EGP by default) the rider goes offline, cannot go online and is told
-- to pay. Once the admin records the payment they can go online again.
--
-- Withdrawals: the rider asks for some or all of a positive balance, at
-- most once every withdrawal_days days (0: any time); an admin pays and
-- approves (the money leaves the wallet) or refuses.
--
-- Safe to run more than once.

-- ───────────── What each line does to the wallet
alter table public.rider_ledger
  add column if not exists wallet_piasters int not null default 0;

alter table public.rider_ledger drop constraint if exists rider_ledger_kind_check;
alter table public.rider_ledger add constraint rider_ledger_kind_check
  check (kind in ('collected', 'transfer', 'earning', 'settlement', 'penalty', 'withdrawal'));

create or replace function public.ledger_wallet_effect() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  o public.orders%rowtype;
begin
  new.wallet_piasters := case new.kind
    when 'earning' then new.amount_piasters
    when 'settlement' then new.amount_piasters
    when 'penalty' then -new.amount_piasters
    when 'withdrawal' then -new.amount_piasters
    else 0
  end;
  if new.kind = 'earning' and new.order_id is not null then
    select * into o from public.orders x where x.id = new.order_id;
    if o.payment_method = 'cash' then
      new.wallet_piasters := new.amount_piasters
        - (coalesce(o.total_piasters, 0) - coalesce(o.subtotal_piasters, 0));
    end if;
  end if;
  return new;
end;
$$;
revoke all on function public.ledger_wallet_effect() from public, anon, authenticated;
drop trigger if exists rider_ledger_wallet_effect on public.rider_ledger;
create trigger rider_ledger_wallet_effect before insert on public.rider_ledger
  for each row execute function public.ledger_wallet_effect();

-- The balance and the limit, for the checks below.
create or replace function public.rider_balance(rider uuid) returns int
language sql stable security definer set search_path = '' as $$
  select coalesce(sum(l.wallet_piasters), 0)::int
  from public.rider_ledger l where l.rider_id = rider_balance.rider;
$$;
revoke all on function public.rider_balance(uuid) from public, anon, authenticated;

create or replace function public.rider_min_balance() returns int
language sql stable security definer set search_path = '' as $$
  select coalesce((select s.rider_min_balance_piasters from public.app_settings s limit 1), -10000);
$$;
revoke all on function public.rider_min_balance() from public, anon, authenticated;

-- ───────────── At the limit: offline, and told to pay
alter table public.notifications drop constraint if exists notifications_type_check;
alter table public.notifications add constraint notifications_type_check
  check (type in ('offer', 'order', 'reward', 'welcome', 'restaurant', 'maintenance', 'rate',
                  'support', 'partner', 'review', 'wallet'));

create or replace function public.ledger_wallet_gate() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  balance int;
  floor_ int := public.rider_min_balance();
begin
  if new.wallet_piasters = 0 then return new; end if;
  balance := public.rider_balance(new.rider_id);
  -- Only when this line crossed the limit, so the rider is told once.
  if balance <= floor_ and balance - new.wallet_piasters > floor_ then
    update public.profiles set is_online = false where id = new.rider_id;
    insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
    values (
      new.rider_id, 'wallet',
      'Pay to receive orders', 'ادفع عشان توصلك طلبات',
      'Your wallet is at ' || public.egp(balance) || ' EGP. Pay the company to go online again.',
      'محفظتك وصلت ' || public.egp(balance) || ' ج.م. ادفع للشركة عشان تقدر تعمل أونلاين تاني.'
    );
  end if;
  return new;
end;
$$;
revoke all on function public.ledger_wallet_gate() from public, anon, authenticated;
drop trigger if exists rider_ledger_wallet_gate on public.rider_ledger;
create trigger rider_ledger_wallet_gate after insert on public.rider_ledger
  for each row execute function public.ledger_wallet_gate();

-- Going online needs a wallet above the limit.
create or replace function public.rider_set_online(online boolean) returns boolean
language plpgsql security definer set search_path = '' as $$
declare me public.profiles%rowtype;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.role is distinct from 'rider' then raise exception 'not allowed'; end if;
  if rider_set_online.online and coalesce(me.account_status, 'active') <> 'active' then
    raise exception 'account suspended';
  end if;
  if rider_set_online.online and public.rider_balance(me.id) <= public.rider_min_balance() then
    raise exception 'wallet below limit';
  end if;
  update public.profiles set is_online = coalesce(rider_set_online.online, false) where id = me.id;
  return coalesce(rider_set_online.online, false);
end;
$$;
revoke all on function public.rider_set_online(boolean) from public, anon;
grant execute on function public.rider_set_online(boolean) to authenticated;

-- ───────────── Withdrawals
create table if not exists public.withdrawal_requests (
  id bigint generated always as identity primary key,
  rider_id uuid not null references public.profiles (id) on delete cascade,
  amount_piasters int not null check (amount_piasters between 100 and 100000000),
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'refused', 'cancelled')),
  note text not null default '',
  created_at timestamptz not null default now(),
  decided_at timestamptz,
  decided_by uuid references public.profiles (id) on delete set null,
  ledger_id bigint references public.rider_ledger (id) on delete set null
);
create index if not exists withdrawal_requests_rider
  on public.withdrawal_requests (rider_id, created_at desc);
create unique index if not exists withdrawal_requests_one_pending
  on public.withdrawal_requests (rider_id) where status = 'pending';
alter table public.withdrawal_requests enable row level security;
drop policy if exists "withdrawals visible to the rider and admins" on public.withdrawal_requests;
create policy "withdrawals visible to the rider and admins" on public.withdrawal_requests
  for select to authenticated using (rider_id = auth.uid() or public.is_admin());

-- When the rider may ask next: withdrawal_days after their last request
-- that was not refused or cancelled.
create or replace function public.rider_next_withdrawal(rider uuid) returns timestamptz
language sql stable security definer set search_path = '' as $$
  select max(w.created_at) + make_interval(days => coalesce(
           (select s.withdrawal_days from public.app_settings s limit 1), 7))
  from public.withdrawal_requests w
  where w.rider_id = rider_next_withdrawal.rider and w.status in ('pending', 'approved');
$$;
revoke all on function public.rider_next_withdrawal(uuid) from public, anon, authenticated;

create or replace function public.rider_request_withdrawal(amount_piasters int) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  me public.profiles%rowtype;
  next_at timestamptz;
  new_id bigint;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.role is distinct from 'rider' then raise exception 'not allowed'; end if;
  if coalesce(rider_request_withdrawal.amount_piasters, 0) < 100 then
    raise exception 'invalid amount';
  end if;
  if rider_request_withdrawal.amount_piasters > public.rider_balance(me.id) then
    raise exception 'more than the balance';
  end if;
  if exists (select 1 from public.withdrawal_requests w
             where w.rider_id = me.id and w.status = 'pending') then
    raise exception 'a withdrawal is waiting';
  end if;
  next_at := public.rider_next_withdrawal(me.id);
  if next_at is not null and next_at > now() then raise exception 'too soon'; end if;

  insert into public.withdrawal_requests (rider_id, amount_piasters)
  values (me.id, rider_request_withdrawal.amount_piasters)
  returning id into new_id;

  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  select p.id, 'wallet',
         'Withdrawal request', 'طلب سحب',
         coalesce(nullif(me.full_name, ''), 'A rider') || ' asks to withdraw '
           || public.egp(rider_request_withdrawal.amount_piasters) || ' EGP.',
         coalesce(nullif(me.full_name, ''), 'مندوب') || ' عايز يسحب '
           || public.egp(rider_request_withdrawal.amount_piasters) || ' ج.م.'
  from public.profiles p
  where p.role in ('admin', 'manager') and coalesce(p.account_status, 'active') = 'active';
  return new_id;
end;
$$;
revoke all on function public.rider_request_withdrawal(int) from public, anon;
grant execute on function public.rider_request_withdrawal(int) to authenticated;

create or replace function public.rider_cancel_withdrawal() returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.withdrawal_requests
  set status = 'cancelled', decided_at = now()
  where rider_id = auth.uid() and status = 'pending';
  if not found then raise exception 'no withdrawal is waiting'; end if;
end;
$$;
revoke all on function public.rider_cancel_withdrawal() from public, anon;
grant execute on function public.rider_cancel_withdrawal() to authenticated;

create or replace function public.admin_withdrawals(pending_only boolean default true)
returns table (
  id bigint, rider_id uuid, rider_name text, rider_phone text, amount_piasters int,
  status text, note text, created_at timestamptz, decided_at timestamptz, balance int
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  return query
    select w.id, w.rider_id, coalesce(p.full_name, ''), coalesce(p.phone, ''),
           w.amount_piasters, w.status, w.note, w.created_at, w.decided_at,
           public.rider_balance(w.rider_id)
    from public.withdrawal_requests w
    left join public.profiles p on p.id = w.rider_id
    where not admin_withdrawals.pending_only or w.status = 'pending'
    order by (w.status = 'pending') desc, w.created_at desc
    limit 200;
end;
$$;
revoke all on function public.admin_withdrawals(boolean) from public, anon;
grant execute on function public.admin_withdrawals(boolean) to authenticated;

-- The admin pays the rider, then approves: the money leaves the wallet.
-- Or refuses, with a reason the rider reads.
create or replace function public.admin_decide_withdrawal(
  request_id bigint, approve boolean, note text default ''
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  w public.withdrawal_requests%rowtype;
  why text := left(trim(coalesce(admin_decide_withdrawal.note, '')), 300);
  entry bigint;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  select * into w from public.withdrawal_requests x
  where x.id = admin_decide_withdrawal.request_id for update;
  if w.id is null or w.status <> 'pending' then raise exception 'no withdrawal is waiting'; end if;

  if approve then
    if public.rider_balance(w.rider_id) < w.amount_piasters then
      raise exception 'more than the balance';
    end if;
    insert into public.rider_ledger (rider_id, kind, method, amount_piasters, note)
    values (w.rider_id, 'withdrawal', 'cash', w.amount_piasters,
            left('Withdrawal #' || w.id || case when why = '' then '' else ' · ' || why end, 300))
    returning id into entry;
  end if;

  update public.withdrawal_requests
  set status = case when approve then 'approved' else 'refused' end,
      note = why, decided_at = now(), decided_by = auth.uid(), ledger_id = entry
  where id = w.id;

  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  values (
    w.rider_id, 'wallet',
    case when approve then 'Withdrawal paid' else 'Withdrawal refused' end,
    case when approve then 'السحب اتصرف' else 'طلب السحب اترفض' end,
    case when approve then public.egp(w.amount_piasters) || ' EGP was paid to you.'
         else 'Your request for ' || public.egp(w.amount_piasters) || ' EGP was refused. '
              || why end,
    case when approve then 'اتصرف لك ' || public.egp(w.amount_piasters) || ' ج.م.'
         else 'طلبك بـ ' || public.egp(w.amount_piasters) || ' ج.م اترفض. ' || why end
  );
end;
$$;
revoke all on function public.admin_decide_withdrawal(bigint, boolean, text) from public, anon;
grant execute on function public.admin_decide_withdrawal(bigint, boolean, text) to authenticated;

-- ───────────── The rider's wallet, with the balance and the limit
drop function if exists public.rider_wallet();
create or replace function public.rider_wallet()
returns table (
  today_collected int, today_transfers int, today_earnings int,
  today_orders int, balance_due int, settled_total int,
  balance int, min_balance int, blocked boolean, withdrawal_days int,
  pending_withdrawal int, next_withdrawal_at timestamptz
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
    coalesce(sum(l.amount_piasters) filter (where l.kind = 'settlement'), 0)::int,
    coalesce(sum(l.wallet_piasters), 0)::int,
    public.rider_min_balance(),
    coalesce(sum(l.wallet_piasters), 0) <= public.rider_min_balance(),
    coalesce((select s.withdrawal_days from public.app_settings s limit 1), 7),
    coalesce((select w.amount_piasters from public.withdrawal_requests w
              where w.rider_id = auth.uid() and w.status = 'pending' limit 1), 0),
    public.rider_next_withdrawal(auth.uid())
  from public.rider_ledger l
  where l.rider_id = auth.uid();
$$;
revoke all on function public.rider_wallet() from public, anon;
grant execute on function public.rider_wallet() to authenticated;
