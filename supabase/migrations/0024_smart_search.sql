-- A search that forgives how people type.
--
-- * Arabic letters are folded before matching: أ إ آ -> ا, ة -> ه,
--   ى -> ي, ؤ -> و, ئ -> ي, and the short vowels and tatweel are dropped.
--   "بيتزا" finds "بيتزآ", "شاورمة" finds "شاورمه".
-- * Both languages are searched at once, with the description and the
--   category name, so "pizza" works in the Arabic app too.
-- * Typos are forgiven with trigram similarity (pg_trgm).
-- * Results are ranked: name starts with the query, then the name contains
--   it, then the closest spelling, then popular items. Filters: a category
--   and a price order.
--
-- Safe to run more than once.

create extension if not exists pg_trgm with schema extensions;

create or replace function public.search_fold(t text)
returns text language sql immutable parallel safe set search_path = '' as $$
  select regexp_replace(
           translate(lower(coalesce(t, '')), 'أإآٱةىؤئ', 'ااااهيوي'),
           '[ًٌٍَُِّْـ]', '', 'g');
$$;

create or replace function public.search_products(
  q text,
  lang text default 'ar',
  category text default null,
  sort_by text default 'relevance',
  max_rows int default 40
) returns table (
  id text, name text, description text, price_piasters int,
  original_price_piasters int, image_url text, category_id text,
  rating numeric, store_id uuid, score real
)
language sql stable security definer set search_path = '' as $$
  with input as (
    select public.search_fold(trim(coalesce(q, ''))) as f
  ),
  scored as (
    select p.*,
           public.search_fold(p.name_ar) as fa,
           public.search_fold(p.name_en) as fe,
           public.search_fold(p.description_ar || ' ' || p.description_en
                              || ' ' || coalesce(c.name_ar, '') || ' ' || coalesce(c.name_en, '')) as fx,
           i.f
    from public.products p
    left join public.categories c on c.id = p.category_id
    cross join input i
    where search_products.category is null or p.category_id = search_products.category
  ),
  ranked as (
    select s.*,
      case
        when s.f = '' then (case when s.is_popular then 1 else 0 end)::real
        else greatest(
          case when s.fa like s.f || '%' or s.fe like s.f || '%' then 3 else 0 end,
          case when s.fa like '%' || s.f || '%' or s.fe like '%' || s.f || '%' then 2 else 0 end,
          case when s.fx like '%' || s.f || '%' then 1 else 0 end,
          greatest(extensions.word_similarity(s.f, s.fa), extensions.word_similarity(s.f, s.fe)) * 1.5
        )::real + case when s.is_popular then 0.1 else 0 end
      end as score
    from scored s
  )
  select r.id,
         case when lang = 'en' then r.name_en else r.name_ar end,
         case when lang = 'en' then r.description_en else r.description_ar end,
         r.price_piasters, r.original_price_piasters, r.image_url, r.category_id,
         r.rating, r.store_id, r.score
  from ranked r
  where r.f = '' or r.score >= 0.7
  order by
    case when sort_by = 'price_asc' then r.price_piasters end asc nulls last,
    case when sort_by = 'price_desc' then r.price_piasters end desc nulls last,
    r.score desc, r.sort asc
  limit least(greatest(coalesce(max_rows, 40), 1), 100);
$$;
grant execute on function public.search_products(text, text, text, text, int) to anon, authenticated;
