-- Lets a customer clear their finished orders (delivered or cancelled).
-- Orders still in progress are never touched. Items go with them (cascade).
create or replace function public.clear_order_history() returns integer
language sql security definer set search_path = '' as $$
  with gone as (
    delete from public.orders
    where user_id = auth.uid()
      and status in ('delivered', 'cancelled')
    returning 1
  )
  select count(*)::integer from gone;
$$;

revoke all on function public.clear_order_history() from public, anon;
grant execute on function public.clear_order_history() to authenticated;
