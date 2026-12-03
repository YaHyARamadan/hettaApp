-- The orders a staff member works on, with what they need to do the job:
-- the customer's name and phone, the drop-off point and the item count.
-- Admins get every order; riders get the open ones and their own.
create or replace function public.staff_orders()
returns table (
  id bigint,
  status text,
  created_at timestamptz,
  total_piasters int,
  payment_method text,
  address_text text,
  lat double precision,
  lng double precision,
  customer_name text,
  customer_phone text,
  item_count int,
  rider_id uuid,
  rider_name text
)
language plpgsql stable security definer set search_path = '' as $$
declare r text := public.my_role();
begin
  if r not in ('admin', 'rider') then raise exception 'not allowed'; end if;
  return query
    select o.id, o.status, o.created_at, o.total_piasters, o.payment_method,
           o.address_text, a.lat, a.lng,
           coalesce(p.full_name, ''), coalesce(p.phone, ''),
           coalesce((select sum(i.quantity)::int from public.order_items i where i.order_id = o.id), 0),
           o.rider_id, o.rider_name
    from public.orders o
    left join public.addresses a on a.id = o.address_id
    left join public.profiles p on p.id = o.user_id
    where r = 'admin'
       or o.rider_id = auth.uid()
       or (o.rider_id is null and o.status in ('pending', 'preparing'))
    order by o.created_at desc
    limit 200;
end;
$$;
revoke all on function public.staff_orders() from public, anon;
grant execute on function public.staff_orders() to authenticated;
