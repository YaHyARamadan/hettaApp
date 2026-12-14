-- Real photos for the catalog, clear discounts, and two sample restaurants
-- (Alexandria) with their menus and offers. Nothing is deleted: Hetta's own
-- products keep their ids and prices; only their pictures change and some
-- get an old price, so the discount shows. Running it again changes nothing.
--
-- Pictures are Unsplash photos (free to use under the Unsplash license),
-- served from images.unsplash.com.
-- The restaurants' logins are made from the admin's places tab
-- (admin_create_store_owner), which links the account to its restaurant.

-- ───────────── Hetta's own products: a real photo each
update public.products p set image_url = 'https://images.unsplash.com/photo-' || v.photo
  || '?w=800&q=80&auto=format&fit=crop'
from (values
  ('chicken-bucket-large', '1562967914-608f82629710'),
  ('fried-chicken-bucket', '1626082927389-6cd097cdc6ec'),
  ('coca-cola', '1554866585-cd94860890b7'),
  ('iced-coffee', '1517701604599-bb29b565090c'),
  ('orange-soda', '1624517452488-04869289c4ca'),
  ('paper-towels', '1584556812952-905ffd0c611a'),
  ('chicken-sandwich', '1606755962773-d324e0a13086'),
  ('classic-burger', '1568901346375-23c9450c58cd'),
  ('french-fries', '1573080496219-bb080dd4f877'),
  ('margherita-pizza', '1574071318508-1cdbab80d002'),
  ('pepperoni-pizza', '1628840042765-356cda07504e'),
  ('pizza-slice', '1594007654729-407eedc4be65'),
  ('apple-banana', '1619566636858-adf3ef46400b'),
  ('bananas', '1571771894821-ce9b6c11b08e'),
  ('chocolate-cake', '1578985545062-69928b1d9587'),
  ('donuts', '1551024601-bec78aea704b'),
  ('eggs', '1582722872445-44dc5f7e3c8f'),
  ('grocery-bag', '1542838132-92c53300491e'),
  ('lays-chips', '1566478989037-eec170784d0b'),
  ('milk', '1563636619-e9143da7973b')
) as v (id, photo)
where p.id = v.id;

-- About 20% off on a few, shown as the old price struck through. Only where
-- no old price is set yet, so a price the admin typed is kept.
update public.products
set original_price_piasters = (round(price_piasters * 1.25 / 500.0) * 500)::int
where id in ('classic-burger', 'margherita-pizza', 'pepperoni-pizza', 'chicken-bucket-large',
             'iced-coffee', 'chocolate-cake', 'donuts', 'grocery-bag')
  and store_id is null
  and original_price_piasters is null
  and price_piasters > 0;

-- ───────────── Two restaurants
insert into public.partner_places (
  id, category_id, name_en, name_ar, address, lat, lng, phone, email, active,
  description_en, description_ar, logo_url, cover_url, opens_at, closes_at,
  accepts_orders, rating, price_for_two_piasters, discount_percent,
  gallery_images, amenities
) values
(
  '5b0e7c2a-1f43-4d8e-9a61-3c2f8b7d0a11', 'food',
  'Smash Burger Station', 'سماش برجر ستيشن',
  'Army Rd, Stanley, Alexandria', 31.2353, 29.9506, '', '', true,
  'Smashed beef burgers on a hot griddle, crispy chicken and loaded fries.',
  'برجر لحمة سماش على الصاج، فراخ كريسبي وفرايز محملة.',
  'https://images.unsplash.com/photo-1571091718767-18b5b1457add?w=400&q=80&auto=format&fit=crop',
  'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=1200&q=80&auto=format&fit=crop',
  '12:00', '02:00', true, 4.6, 35000, 15,
  array[
    'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=800&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1630384060421-cb20d0e0649d?w=800&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80&auto=format&fit=crop'
  ],
  array['ac', 'family', 'wifi']
),
(
  '8d4a2e61-6c0b-4b7f-8e25-9f1d3a6c2b22', 'food',
  'Bait El Mashwiyat', 'بيت المشويات',
  'Sidi Gaber, Alexandria', 31.2185, 29.9425, '', '', true,
  'Charcoal-grilled kofta, ribs and shawarma, with fresh salads and juices.',
  'كفتة وريش وشاورما على الفحم، مع سلطات وعصاير فريش.',
  'https://images.unsplash.com/photo-1529042410759-befb1204b468?w=400&q=80&auto=format&fit=crop',
  'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=1200&q=80&auto=format&fit=crop',
  '13:00', '01:00', true, 4.7, 45000, 10,
  array[
    'https://images.unsplash.com/photo-1544025162-d76694265947?w=800&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1529006557810-274b9b2fc783?w=800&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1552566626-52f8b828add9?w=800&q=80&auto=format&fit=crop'
  ],
  array['family', 'outdoor', 'parking']
)
on conflict (id) do nothing;

-- ───────────── Their menus
insert into public.products (
  id, category_id, store_id, name_en, name_ar, description_en, description_ar,
  price_piasters, original_price_piasters, image_url, rating, is_popular, sort
)
select v.id, 'food', v.store::uuid, v.name_en, v.name_ar, v.desc_en, v.desc_ar,
       v.price, v.old_price,
       'https://images.unsplash.com/photo-' || v.photo || '?w=800&q=80&auto=format&fit=crop',
       v.rating, false, v.sort
from (values
  ('sbs-classic', '5b0e7c2a-1f43-4d8e-9a61-3c2f8b7d0a11', 'Classic Smash Burger', 'سماش برجر كلاسيك',
   'Two smashed beef patties, cheddar, pickles and house sauce.', 'قطعتين لحمة سماش، شيدر، مخلل وصوص البيت.',
   14500, 17000, '1568901346375-23c9450c58cd', 4.7, 1),
  ('sbs-double', '5b0e7c2a-1f43-4d8e-9a61-3c2f8b7d0a11', 'Double Trouble Burger', 'دبل تربل برجر',
   'Four patties, double cheese and caramelised onions.', 'أربع قطع لحمة، جبنة دبل وبصل مكرمل.',
   19500, null, '1553979459-d2229ba7433b', 4.8, 2),
  ('sbs-chicken', '5b0e7c2a-1f43-4d8e-9a61-3c2f8b7d0a11', 'Crispy Chicken Burger', 'كريسبي تشيكن برجر',
   'Crispy fried chicken, lettuce and garlic mayo.', 'فراخ كريسبي، خس ومايونيز بالتوم.',
   13500, 15500, '1606755962773-d324e0a13086', 4.5, 3),
  ('sbs-fries', '5b0e7c2a-1f43-4d8e-9a61-3c2f8b7d0a11', 'Loaded Fries', 'فرايز محملة',
   'Fries with cheese sauce and jalapeños.', 'بطاطس بصوص الجبنة والهالبينو.',
   6500, null, '1630384060421-cb20d0e0649d', 4.4, 4),
  ('sbs-combo', '5b0e7c2a-1f43-4d8e-9a61-3c2f8b7d0a11', 'Combo for Two', 'كومبو لاتنين',
   'Two classic burgers, two fries and two drinks.', 'اتنين برجر كلاسيك، اتنين فرايز واتنين كانز.',
   34000, 41000, '1550547660-d9450f859349', 4.7, 5),
  ('sbs-cola', '5b0e7c2a-1f43-4d8e-9a61-3c2f8b7d0a11', 'Coca-Cola Can', 'كوكاكولا كانز',
   'Cold 330 ml can.', 'كانز ٣٣٠ مل ساقع.',
   2000, null, '1622483767028-3f66f32aef97', null, 6),
  ('bem-kofta', '8d4a2e61-6c0b-4b7f-8e25-9f1d3a6c2b22', 'Kofta Plate', 'طبق كفتة مشوية',
   'Half a kilo of charcoal kofta with rice, tahini and salad.', 'نص كيلو كفتة على الفحم مع رز وطحينة وسلطة.',
   16000, 18500, '1529042410759-befb1204b468', 4.8, 1),
  ('bem-ribs', '8d4a2e61-6c0b-4b7f-8e25-9f1d3a6c2b22', 'Grilled Lamb Ribs', 'ريش ضاني مشوية',
   'Marinated lamb ribs off the grill, served with bread.', 'ريش ضاني متبلة على الشواية مع عيش.',
   32000, 36000, '1544025162-d76694265947', 4.9, 2),
  ('bem-shawarma', '8d4a2e61-6c0b-4b7f-8e25-9f1d3a6c2b22', 'Chicken Shawarma Wrap', 'ساندوتش شاورما فراخ',
   'Chicken shawarma, garlic sauce and pickles in saj bread.', 'شاورما فراخ، تومية ومخلل في عيش صاج.',
   7500, null, '1529006557810-274b9b2fc783', 4.6, 3),
  ('bem-sambousek', '8d4a2e61-6c0b-4b7f-8e25-9f1d3a6c2b22', 'Sambousek (6 pcs)', 'سمبوسك ٦ قطع',
   'Crispy pastries filled with cheese and minced meat.', 'سمبوسك مقرمش بالجبنة واللحمة المفرومة.',
   5500, null, '1601050690597-df0568f70950', 4.5, 4),
  ('bem-salad', '8d4a2e61-6c0b-4b7f-8e25-9f1d3a6c2b22', 'Green Salad', 'سلطة خضرا',
   'Fresh vegetables with lemon and olive oil.', 'خضار فريش بالليمون وزيت الزيتون.',
   3500, null, '1512621776951-a57141f2eefd', null, 5),
  ('bem-juice', '8d4a2e61-6c0b-4b7f-8e25-9f1d3a6c2b22', 'Fresh Orange Juice', 'عصير برتقال فريش',
   'Squeezed to order.', 'معصور طازة.',
   3000, null, '1600271886742-f049cd451bba', null, 6)
) as v (id, store, name_en, name_ar, desc_en, desc_ar, price, old_price, photo, rating, sort)
on conflict (id) do nothing;

insert into public.product_options (id, product_id, kind, name_en, name_ar, price_delta_piasters, sort) values
  ('sbs-classic-single', 'sbs-classic', 'size', 'Single', 'سينجل', 0, 1),
  ('sbs-classic-double', 'sbs-classic', 'size', 'Double', 'دبل', 5000, 2),
  ('sbs-classic-cheese', 'sbs-classic', 'addon', 'Extra cheese', 'جبنة زيادة', 1000, 3),
  ('sbs-classic-bacon', 'sbs-classic', 'addon', 'Beef bacon', 'بيف بيكون', 2000, 4),
  ('sbs-fries-large', 'sbs-fries', 'addon', 'Large size', 'حجم كبير', 2000, 1),
  ('bem-kofta-half', 'bem-kofta', 'size', 'Half kilo', 'نص كيلو', 0, 1),
  ('bem-kofta-kilo', 'bem-kofta', 'size', 'One kilo', 'كيلو', 14000, 2),
  ('bem-shawarma-cheese', 'bem-shawarma', 'addon', 'Cheese', 'جبنة', 1000, 1)
on conflict (id) do nothing;

-- ───────────── Offers: real pictures, and one from each restaurant
update public.offers set image_url =
  'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=1200&q=80&auto=format&fit=crop'
where id = 'bogo' and image_url like 'assets/%';
update public.offers set image_url =
  'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=1200&q=80&auto=format&fit=crop'
where id = 'food' and image_url like 'assets/%';

insert into public.offers (
  id, title_en, title_ar, subtitle_en, subtitle_ar, image_url, active, sort,
  featured, theme, store_id, priority
) values
(
  'sbs-15-off', '15% off every burger', 'خصم ١٥٪ على كل البرجر',
  'Smash Burger Station, this week', 'من سماش برجر ستيشن، الأسبوع ده',
  'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=1200&q=80&auto=format&fit=crop',
  true, 3, true, 'dark', '5b0e7c2a-1f43-4d8e-9a61-3c2f8b7d0a11', 20
),
(
  'bem-ribs-deal', 'Lamb ribs for 320 EGP instead of 360', 'الريش الضاني بـ ٣٢٠ بدل ٣٦٠',
  'Bait El Mashwiyat', 'من بيت المشويات',
  'https://images.unsplash.com/photo-1544025162-d76694265947?w=1200&q=80&auto=format&fit=crop',
  true, 4, false, 'red', '8d4a2e61-6c0b-4b7f-8e25-9f1d3a6c2b22', 10
)
on conflict (id) do nothing;

-- The welcome code shows on the home page.
update public.promo_codes set show_on_home = true where code = 'HETTA10' and store_id is null;
