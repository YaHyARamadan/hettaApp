-- Hetta schema: catalog (public read), per-user data (row level security),
-- and an order RPC that prices the order on the server.
-- Apply with the Supabase CLI (`supabase db push`) or paste it into the SQL
-- editor of a new project.

-- ───────────────────────── Catalog (public read) ─────────────────────────

create table public.categories (
  id text primary key,
  name_en text not null,
  name_ar text not null,
  image_url text not null default '',
  sort int not null default 0
);

create table public.products (
  id text primary key,
  category_id text not null references public.categories (id),
  name_en text not null,
  name_ar text not null,
  description_en text not null default '',
  description_ar text not null default '',
  price_piasters int not null check (price_piasters >= 0),
  original_price_piasters int check (original_price_piasters >= 0),
  image_url text not null default '',
  rating numeric(2, 1),
  is_popular boolean not null default false,
  sort int not null default 0
);

-- Sizes and add-ons a product can be ordered with.
create table public.product_options (
  id text primary key,
  product_id text not null references public.products (id) on delete cascade,
  kind text not null check (kind in ('size', 'addon')),
  name_en text not null,
  name_ar text not null,
  price_delta_piasters int not null default 0 check (price_delta_piasters >= 0),
  sort int not null default 0
);

create table public.offers (
  id text primary key,
  title_en text not null,
  title_ar text not null,
  subtitle_en text not null default '',
  subtitle_ar text not null default '',
  image_url text not null default '',
  active boolean not null default true,
  sort int not null default 0
);

create table public.search_terms (
  id serial primary key,
  term_en text not null,
  term_ar text not null,
  sort int not null default 0
);

create table public.payment_methods (
  id text primary key,
  type text not null check (type in ('cash', 'card', 'wallet')),
  active boolean not null default true,
  sort int not null default 0
);

create table public.promo_codes (
  code text primary key,
  percent_off int not null check (percent_off between 1 and 100),
  active boolean not null default true
);

-- ───────────────────────── Per-user data ─────────────────────────

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '',
  phone text not null default '',
  city text not null default '',
  avatar_url text not null default '',
  created_at timestamptz not null default now()
);

create table public.addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  type text not null default 'other' check (type in ('home', 'work', 'other')),
  label text not null,
  street text not null,
  city text not null,
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.favorites (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  product_id text not null references public.products (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, product_id)
);

create table public.orders (
  id bigint generated always as identity (start with 12345) primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  status text not null default 'preparing'
    check (status in ('pending', 'preparing', 'onTheWay', 'delivered', 'cancelled')),
  address_id uuid references public.addresses (id) on delete set null,
  address_text text not null default '',
  payment_method text not null check (payment_method in ('cash', 'card', 'wallet')),
  subtotal_piasters int not null,
  delivery_fee_piasters int not null,
  discount_piasters int not null default 0,
  total_piasters int not null,
  eta_minutes int not null default 25,
  rider_name text,
  rider_phone text,
  rider_rating numeric(2, 1),
  rider_image_url text,
  rating int check (rating between 1 and 5),
  created_at timestamptz not null default now()
);

create table public.order_items (
  id bigint generated always as identity primary key,
  order_id bigint not null references public.orders (id) on delete cascade,
  product_id text references public.products (id) on delete set null,
  name text not null,
  image_url text not null default '',
  size_name text not null default '',
  add_on_names text not null default '',
  quantity int not null check (quantity > 0),
  unit_price_piasters int not null
);

-- A null user_id is a broadcast notification that every user sees.
create table public.notifications (
  id bigint generated always as identity primary key,
  user_id uuid references auth.users (id) on delete cascade,
  type text not null
    check (type in ('offer', 'order', 'reward', 'welcome', 'restaurant', 'maintenance')),
  title_en text not null,
  title_ar text not null,
  body_en text not null default '',
  body_ar text not null default '',
  created_at timestamptz not null default now()
);

-- ───────────────────────── Row level security ─────────────────────────

alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.product_options enable row level security;
alter table public.offers enable row level security;
alter table public.search_terms enable row level security;
alter table public.payment_methods enable row level security;
alter table public.promo_codes enable row level security;
alter table public.profiles enable row level security;
alter table public.addresses enable row level security;
alter table public.favorites enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.notifications enable row level security;

create policy "catalog is public" on public.categories for select using (true);
create policy "products are public" on public.products for select using (true);
create policy "options are public" on public.product_options for select using (true);
create policy "active offers are public" on public.offers for select using (active);
create policy "search terms are public" on public.search_terms for select using (true);
create policy "active payment methods are public" on public.payment_methods
  for select using (active);
create policy "active promo codes are readable" on public.promo_codes
  for select to authenticated using (active);

create policy "own profile" on public.profiles
  for all to authenticated using (id = auth.uid()) with check (id = auth.uid());
create policy "own addresses" on public.addresses
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own favorites" on public.favorites
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Orders are created only through place_order, so clients can read and rate
-- their own orders but never insert or reprice one.
create policy "read own orders" on public.orders
  for select to authenticated using (user_id = auth.uid());
create policy "read own order items" on public.order_items
  for select to authenticated
  using (exists (select 1 from public.orders o where o.id = order_id and o.user_id = auth.uid()));
create policy "read own and broadcast notifications" on public.notifications
  for select to authenticated using (user_id is null or user_id = auth.uid());

-- ───────────────────────── Functions ─────────────────────────

-- A profile row for every new user, filled from the sign-up metadata.
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''));
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Places an order for the signed-in user. Prices come from the catalog, not
-- the client. items: [{product_id, size_id?, addon_ids?: [], quantity}].
create function public.place_order(
  items jsonb,
  address_id uuid,
  payment_method_id text,
  promo_code text default null
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  new_order_id bigint;
  item jsonb;
  p public.products;
  size_row public.product_options;
  unit_price int;
  addon_names text;
  addon_total int;
  subtotal int := 0;
  fee int;
  discount int := 0;
  promo_percent int;
  addr public.addresses;
  method_type text;
begin
  if uid is null then
    raise exception 'not signed in';
  end if;
  if jsonb_array_length(items) = 0 then
    raise exception 'empty order';
  end if;

  select * into addr from public.addresses a
  where a.id = place_order.address_id and a.user_id = uid;
  if not found then
    raise exception 'unknown address';
  end if;

  select type into method_type from public.payment_methods
  where id = place_order.payment_method_id and active;
  if method_type is null then
    raise exception 'unknown payment method';
  end if;

  insert into public.orders (
    user_id, address_id, address_text, payment_method,
    subtotal_piasters, delivery_fee_piasters, total_piasters,
    rider_name, rider_phone, rider_rating
  ) values (
    uid, addr.id, addr.street || ', ' || addr.city, method_type,
    0, 0, 0, 'Ahmed Mohamed', '+201000000000', 4.9
  ) returning id into new_order_id;

  for item in select * from jsonb_array_elements(items) loop
    select * into p from public.products where id = item ->> 'product_id';
    if not found then
      raise exception 'unknown product %', item ->> 'product_id';
    end if;

    unit_price := p.price_piasters;
    size_row := null;
    if item ? 'size_id' and item ->> 'size_id' is not null then
      select * into size_row from public.product_options
      where id = item ->> 'size_id' and product_id = p.id and kind = 'size';
      unit_price := unit_price + coalesce(size_row.price_delta_piasters, 0);
    end if;

    select coalesce(string_agg(o.name_en, ', '), ''), coalesce(sum(o.price_delta_piasters), 0)
    into addon_names, addon_total
    from public.product_options o
    where o.product_id = p.id and o.kind = 'addon'
      and o.id in (select jsonb_array_elements_text(coalesce(item -> 'addon_ids', '[]'::jsonb)));
    unit_price := unit_price + addon_total;

    insert into public.order_items (
      order_id, product_id, name, image_url, size_name, add_on_names,
      quantity, unit_price_piasters
    ) values (
      new_order_id, p.id, p.name_en, p.image_url, coalesce(size_row.name_en, ''),
      addon_names, (item ->> 'quantity')::int, unit_price
    );
    subtotal := subtotal + unit_price * (item ->> 'quantity')::int;
  end loop;

  -- Free delivery from EGP 300; EGP 20 otherwise.
  fee := case when subtotal >= 30000 then 0 else 2000 end;
  if promo_code is not null then
    select percent_off into promo_percent from public.promo_codes
    where code = upper(promo_code) and active;
    discount := coalesce(subtotal * promo_percent / 100, 0);
  end if;

  update public.orders
  set subtotal_piasters = subtotal,
      delivery_fee_piasters = fee,
      discount_piasters = discount,
      total_piasters = subtotal + fee - discount
  where id = new_order_id;

  return new_order_id;
end;
$$;

-- Lets the owner rate a delivered order, and nothing else.
create function public.rate_order(order_id bigint, stars int) returns void
language sql security definer set search_path = '' as $$
  update public.orders set rating = stars
  where id = rate_order.order_id and user_id = auth.uid() and status = 'delivered';
$$;

revoke all on function public.place_order(jsonb, uuid, text, text) from public, anon;
grant execute on function public.place_order(jsonb, uuid, text, text) to authenticated;
revoke all on function public.rate_order(bigint, int) from public, anon;
grant execute on function public.rate_order(bigint, int) to authenticated;

-- ───────────────────────── Seed data ─────────────────────────

insert into public.categories (id, name_en, name_ar, sort) values
  ('food', 'Food', 'أكل', 1),
  ('groceries', 'Groceries', 'بقالة', 2),
  ('drinks', 'Drinks', 'مشروبات', 3),
  ('essentials', 'Essentials', 'مستلزمات', 4);

insert into public.products
  (id, category_id, name_en, name_ar, description_en, description_ar,
   price_piasters, original_price_piasters, rating, is_popular, sort) values
  ('classic-burger', 'food', 'Classic Burger', 'برجر كلاسيك',
   'Juicy beef, fresh lettuce, cheese and special sauce.',
   'لحم بقري، خس فريش، جبنة وصوص مخصوص.', 12000, 15000, 4.8, true, 1),
  ('margherita-pizza', 'food', 'Margherita Pizza', 'بيتزا مارجريتا',
   'Fresh mozzarella and tomato sauce.', 'موتزاريلا فريش وصلصة طماطم.',
   15000, null, 4.7, true, 2),
  ('fried-chicken-bucket', 'food', 'Fried Chicken Bucket', 'باكت فراخ مقلية',
   'Crispy and tasty.', 'مقرمشة وطعمها حلو.', 18000, null, 4.6, false, 3),
  ('chicken-sandwich', 'food', 'Chicken Sandwich', 'ساندوتش فراخ',
   'Grilled chicken, special sauce.', 'فراخ مشوية وصوص مخصوص.', 11000, null, 4.5, false, 4),
  ('french-fries', 'food', 'French Fries', 'بطاطس', 'Crispy golden fries.',
   'بطاطس دهبي مقرمش.', 2500, null, 4.4, true, 5),
  ('coca-cola', 'drinks', 'Coca Cola', 'كوكا كولا', 'Ice-cold can.', 'كانز ساقع.',
   1500, null, null, true, 1),
  ('milk', 'groceries', 'Milk', 'لبن', 'Fresh full-cream milk.', 'لبن كامل الدسم.',
   2500, null, null, false, 1),
  ('eggs', 'groceries', 'Eggs', 'بيض', 'A tray of 30 eggs.', 'كرتونة 30 بيضة.',
   6000, null, null, false, 2);

insert into public.product_options
  (id, product_id, kind, name_en, name_ar, price_delta_piasters, sort) values
  ('burger-regular', 'classic-burger', 'size', 'Regular', 'عادي', 0, 1),
  ('burger-large', 'classic-burger', 'size', 'Large', 'كبير', 2000, 2),
  ('burger-xlarge', 'classic-burger', 'size', 'X-Large', 'كبير جداً', 3000, 3),
  ('burger-fries', 'classic-burger', 'addon', 'Fries', 'بطاطس', 2500, 1),
  ('burger-drink', 'classic-burger', 'addon', 'Drink', 'مشروب', 2000, 2),
  ('burger-cheese', 'classic-burger', 'addon', 'Extra Cheese', 'جبنة زيادة', 1500, 3);

insert into public.offers (id, title_en, title_ar, subtitle_en, subtitle_ar, sort) values
  ('half-off', 'Up to 50% OFF', 'خصم لحد 50%', 'Shop now', 'اطلب دلوقتي', 1),
  ('bogo', 'Buy 1 Get 1 Free', 'اشتري 1 وخد 1 ببلاش', 'Order now', 'اطلب دلوقتي', 2),
  ('food', 'Food Offer', 'عرض الأكل', 'Up to 30% OFF', 'خصم لحد 30%', 3),
  ('grocery', 'Grocery Offer', 'عرض البقالة', 'Up to 40% OFF', 'خصم لحد 40%', 4);

insert into public.search_terms (term_en, term_ar, sort) values
  ('Chicken', 'فراخ', 1), ('Groceries', 'بقالة', 2), ('Drinks', 'مشروبات', 3),
  ('Snacks', 'سناكس', 4), ('Fruits', 'فاكهة', 5), ('Essentials', 'مستلزمات', 6);

insert into public.payment_methods (id, type, sort) values
  ('cash', 'cash', 1), ('card', 'card', 2), ('wallet', 'wallet', 3);

insert into public.promo_codes (code, percent_off) values ('HETTA10', 10);

insert into public.notifications (type, title_en, title_ar, body_en, body_ar) values
  ('welcome', 'Welcome to HETTA!', 'أهلاً بيك في حتة!',
   'Thanks for joining us.', 'شكراً إنك انضميت لينا.');
