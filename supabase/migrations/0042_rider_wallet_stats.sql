-- The rider's wallet dashboard: everything about their money over the last
-- 7, 30 or 90 days in one call, by Cairo days.
--
--   earnings      what they earned on delivered orders (earning lines)
--   commission    the company's part they kept from cash orders: the minus
--                 an earning line put on the wallet (as the statement shows)
--   collected     cash (and card) taken from customers
--   transfers     InstaPay / Vodafone Cash recorded, disputed ones left out
--   withdrawn, penalties, settled: the other lines of the ledger
--   wallet_in, wallet_out: everything that went in and out of the wallet
--   previous_*    the same numbers for the period before, to compare
--   lifetime_*    since the first order
--   series        one row per day (per week for 90 days is left to the app),
--                 days without lines included
--
-- The work is in rider_wallet_stats_for(rider, days), closed to the app, so
-- it can be checked from the SQL editor; the app calls rider_wallet_stats
-- for the signed-in rider. It reads rider_ledger through its
-- (rider_id, created_at) index: the dates are worked out once, never per row.
--
-- rider_wallet() counts "today" by Cairo days too now, so the home card and
-- the dashboard agree after midnight. Safe to run more than once.

create or replace function public.rider_wallet_stats_for(rider uuid, days int)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  tz constant text := 'Africa/Cairo';
  today date := (now() at time zone tz)::date;
  first_day date;
  since timestamptz;
  before_since timestamptz;
  result jsonb;
begin
  if rider_wallet_stats_for.days is null or rider_wallet_stats_for.days not in (7, 30, 90) then
    raise exception 'invalid period';
  end if;
  first_day := today - (rider_wallet_stats_for.days - 1);
  since := first_day::timestamp at time zone tz;
  before_since := (first_day - rider_wallet_stats_for.days)::timestamp at time zone tz;

  with lines as (
    select l.kind, l.amount_piasters as amount, l.wallet_piasters as wallet,
           l.status, l.created_at
    from public.rider_ledger l
    where l.rider_id = rider_wallet_stats_for.rider and l.created_at >= before_since
  ),
  now_lines as (
    select * from lines where created_at >= since
  ),
  totals as (
    select
      coalesce(sum(amount) filter (where kind = 'earning'), 0)::int as earnings,
      count(*) filter (where kind = 'earning')::int as orders,
      coalesce(sum(-wallet) filter (where kind = 'earning' and wallet < 0), 0)::int as commission,
      coalesce(sum(amount) filter (where kind = 'collected'), 0)::int as collected,
      coalesce(sum(amount) filter (where kind = 'transfer' and status <> 'disputed'), 0)::int as transfers,
      coalesce(sum(amount) filter (where kind = 'withdrawal'), 0)::int as withdrawn,
      coalesce(sum(amount) filter (where kind = 'penalty'), 0)::int as penalties,
      coalesce(sum(amount) filter (where kind = 'settlement'), 0)::int as settled,
      coalesce(sum(wallet) filter (where wallet > 0), 0)::int as wallet_in,
      coalesce(sum(-wallet) filter (where wallet < 0), 0)::int as wallet_out
    from now_lines
  ),
  earlier as (
    select
      coalesce(sum(amount) filter (where kind = 'earning'), 0)::int as earnings,
      count(*) filter (where kind = 'earning')::int as orders
    from lines where created_at < since
  ),
  lifetime as (
    select
      coalesce(sum(l.amount_piasters) filter (where l.kind = 'earning'), 0)::int as earnings,
      count(*) filter (where l.kind = 'earning')::int as orders
    from public.rider_ledger l
    where l.rider_id = rider_wallet_stats_for.rider
  ),
  per_day as (
    select (created_at at time zone tz)::date as day,
           coalesce(sum(amount) filter (where kind = 'earning'), 0)::int as earnings,
           count(*) filter (where kind = 'earning')::int as orders
    from now_lines group by 1
  ),
  series as (
    select coalesce(jsonb_agg(jsonb_build_object(
             'day', to_char(d.day, 'YYYY-MM-DD'),
             'earnings', coalesce(p.earnings, 0),
             'orders', coalesce(p.orders, 0)) order by d.day), '[]'::jsonb) as rows
    from (select g::date as day
          from generate_series(first_day::timestamp, today::timestamp, interval '1 day') g) d
    left join per_day p on p.day = d.day
  )
  select jsonb_build_object(
    'days', rider_wallet_stats_for.days,
    'earnings', t.earnings, 'orders', t.orders, 'commission', t.commission,
    'collected', t.collected, 'transfers', t.transfers, 'withdrawn', t.withdrawn,
    'penalties', t.penalties, 'settled', t.settled,
    'wallet_in', t.wallet_in, 'wallet_out', t.wallet_out,
    'previous_earnings', b.earnings, 'previous_orders', b.orders,
    'lifetime_earnings', lt.earnings, 'lifetime_orders', lt.orders,
    'series', s.rows)
  into result
  from totals t, earlier b, lifetime lt, series s;
  return result;
end;
$$;
revoke all on function public.rider_wallet_stats_for(uuid, int) from public, anon, authenticated;

create or replace function public.rider_wallet_stats(days int default 7)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  return public.rider_wallet_stats_for(auth.uid(), rider_wallet_stats.days);
end;
$$;
revoke all on function public.rider_wallet_stats(int) from public, anon;
grant execute on function public.rider_wallet_stats(int) to authenticated;

-- As in 0033, with "today" starting at midnight in Cairo.
create or replace function public.rider_wallet()
returns table (
  today_collected int, today_transfers int, today_earnings int,
  today_orders int, balance_due int, settled_total int,
  balance int, min_balance int, blocked boolean, withdrawal_days int,
  pending_withdrawal int, next_withdrawal_at timestamptz
)
language sql stable security definer set search_path = '' as $$
  with day_start as (
    select (date_trunc('day', now() at time zone 'Africa/Cairo') at time zone 'Africa/Cairo') as at
  )
  select
    coalesce(sum(l.amount_piasters) filter (where l.kind = 'collected'
      and l.created_at >= d.at), 0)::int,
    coalesce(sum(l.amount_piasters) filter (where l.kind = 'transfer' and l.status <> 'disputed'
      and l.created_at >= d.at), 0)::int,
    coalesce(sum(l.amount_piasters) filter (where l.kind = 'earning'
      and l.created_at >= d.at), 0)::int,
    count(*) filter (where l.kind = 'earning'
      and l.created_at >= d.at)::int,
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
  from day_start d
  left join public.rider_ledger l on l.rider_id = auth.uid()
  group by d.at;
$$;
revoke all on function public.rider_wallet() from public, anon;
grant execute on function public.rider_wallet() to authenticated;
