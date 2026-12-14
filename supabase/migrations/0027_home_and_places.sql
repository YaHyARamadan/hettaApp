-- 0027: the customer home and the restaurant page (review meeting, 6 Dec 2026).
-- Adds columns only; no row is changed or removed. Safe to run more than once.

-- ───────────── Banners: paid placement
-- A higher priority shows first; banners with the same priority are shuffled
-- by the app on every refresh, as before.
alter table public.offers
  add column if not exists priority int not null default 0;
alter table public.offers drop constraint if exists offers_priority_check;
alter table public.offers add constraint offers_priority_check
  check (priority between 0 and 100);

-- ───────────── Coupons on the home page
-- The admin picks which Hetta-wide codes the home page shows. Codes stay
-- unreadable to clients; only the ones marked here are listed.
alter table public.promo_codes
  add column if not exists show_on_home boolean not null default false;

create or replace function public.home_vouchers()
returns table (code text, percent_off int, kind text, expires_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select p.code, p.percent_off, p.kind, p.expires_at
  from public.promo_codes p
  where p.show_on_home and p.active and p.store_id is null
    and (p.expires_at is null or p.expires_at > now())
    and (p.max_uses is null or p.used < p.max_uses)
  order by p.percent_off desc, p.code
  limit 10;
$$;
revoke all on function public.home_vouchers() from public;
grant execute on function public.home_vouchers() to anon, authenticated;

-- ───────────── Restaurants and shops: the page a customer opens
-- rating: typed by the admin (from Google Maps or Hetta's own), 0 to 5.
-- price_for_two_piasters: the usual bill for two people.
-- discount_percent: the discount the place offers Hetta customers.
-- menu_images / gallery_images: picture URLs in the catalog bucket.
-- amenities: keys the app knows (wifi, parking, outdoor, family, ac,
-- accessible, smoking, kids).
alter table public.partner_places
  add column if not exists cover_url text not null default '',
  add column if not exists rating numeric(2, 1),
  add column if not exists price_for_two_piasters int,
  add column if not exists discount_percent int,
  add column if not exists menu_images text[] not null default '{}',
  add column if not exists gallery_images text[] not null default '{}',
  add column if not exists amenities text[] not null default '{}';
alter table public.partner_places drop constraint if exists partner_places_rating_check;
alter table public.partner_places add constraint partner_places_rating_check
  check (rating is null or rating between 0 and 5);
alter table public.partner_places drop constraint if exists partner_places_price_for_two_check;
alter table public.partner_places add constraint partner_places_price_for_two_check
  check (price_for_two_piasters is null or price_for_two_piasters between 0 and 10000000);
alter table public.partner_places drop constraint if exists partner_places_discount_check;
alter table public.partner_places add constraint partner_places_discount_check
  check (discount_percent is null or discount_percent between 1 and 90);
alter table public.partner_places drop constraint if exists partner_places_pictures_check;
alter table public.partner_places add constraint partner_places_pictures_check
  check (cardinality(menu_images) <= 30 and cardinality(gallery_images) <= 30
         and cardinality(amenities) <= 12);
