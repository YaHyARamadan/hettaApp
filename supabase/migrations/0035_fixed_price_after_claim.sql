-- 0035: once a rider has taken an order, its price is fixed.
--
-- A rider may still ask for more before taking an order (rider_offer_price,
-- answered by the customer within 10 minutes). After taking it they can no
-- longer ask for a new total: rider_propose_price (0020) refuses, even from
-- an older app that still shows the button. Changes already waiting for the
-- customer are closed quietly and the order keeps its price.

create or replace function public.rider_propose_price(
  order_id bigint, new_total_piasters int, reason text default ''
) returns bigint
language plpgsql security definer set search_path = '' as $$
begin
  raise exception 'price is fixed';
end;
$$;
revoke all on function public.rider_propose_price(bigint, int, text) from public, anon, authenticated;

-- Close the changes still waiting: declined, and their chat card says so.
with closed as (
  update public.price_changes c
  set status = 'declined', decided_at = now()
  where c.kind = 'change' and c.status = 'pending'
  returning c.*
)
update public.order_messages m
set body = left(closed.id || '|' || closed.old_total_piasters || '|' || closed.new_total_piasters
                || '|declined|' || closed.reason, 1000)
from closed
where m.id = closed.message_id;
