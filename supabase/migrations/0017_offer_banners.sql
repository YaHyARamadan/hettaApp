-- Offers as designed banners: the owner (the admin for Hetta-wide offers,
-- a restaurant for its own) picks a picture, a color style and whether it
-- is a big full-width banner. Every active offer, Hetta's and every
-- restaurant's, shows on the offers page.

alter table public.offers
  add column if not exists featured boolean not null default false,
  add column if not exists theme text not null default 'yellow';
alter table public.offers drop constraint if exists offers_theme_check;
alter table public.offers add constraint offers_theme_check
  check (theme in ('yellow', 'cream', 'dark', 'red', 'green'));

-- Restaurants upload their offer and product pictures into their own folder
-- of the catalog bucket: catalog/stores/<store id>/...
drop policy if exists "store members upload catalog pictures" on storage.objects;
create policy "store members upload catalog pictures" on storage.objects
  for insert to authenticated with check (
    bucket_id = 'catalog'
    and (storage.foldername(name))[1] = 'stores'
    and public.is_store_member(((storage.foldername(name))[2])::uuid)
  );
drop policy if exists "store members replace catalog pictures" on storage.objects;
create policy "store members replace catalog pictures" on storage.objects
  for update to authenticated using (
    bucket_id = 'catalog'
    and (storage.foldername(name))[1] = 'stores'
    and public.is_store_member(((storage.foldername(name))[2])::uuid)
  );
