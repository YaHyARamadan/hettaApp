-- Opening a report wrote the ticket and its first message in two requests,
-- so a failed second write left an empty ticket behind. One function, one
-- transaction: both rows or neither. security invoker keeps RLS in force.
create or replace function public.open_support_ticket(
  subject text,
  body text,
  order_id bigint default null
) returns bigint
language plpgsql security invoker set search_path = '' as $$
declare
  ticket_id bigint;
begin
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
