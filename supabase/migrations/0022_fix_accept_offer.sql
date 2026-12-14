-- 0014 left accept_request_offer(bigint, text) next to the 0019 version,
-- so a call with only offer_id was ambiguous. The app never sends a promo
-- code for private orders, so the old overload goes.
drop function if exists public.accept_request_offer(bigint, text);
