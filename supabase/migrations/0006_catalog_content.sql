-- The catalog the design shows: nine categories, products with pictures, and
-- offers with pictures. Pictures are bundled with the app, so `image_url` holds
-- an `assets/...` path (the app also accepts https URLs, for Supabase Storage).

-- ───────────── Categories
update public.categories set image_url = 'assets/images/products/burger.png' where id = 'food';
update public.categories set image_url = 'assets/images/products/basket.png' where id = 'groceries';
update public.categories set image_url = 'assets/images/products/drink.png' where id = 'drinks';
update public.categories set image_url = 'assets/images/products/essentials.png' where id = 'essentials';

insert into public.categories (id, name_en, name_ar, image_url, sort) values
  ('pizza', 'Pizza', 'بيتزا', 'assets/images/products/pizza_slice.png', 5),
  ('chicken', 'Chicken', 'فراخ', 'assets/images/products/chicken_bucket.png', 6),
  ('sweets', 'Sweets', 'حلويات', 'assets/images/products/cake.png', 7),
  ('fruits', 'Fruits', 'فاكهة', 'assets/images/products/fruits.png', 8),
  ('snacks', 'Snacks', 'سناكس', 'assets/images/products/chips.png', 9)
on conflict (id) do nothing;

-- ───────────── Pictures for the products that exist
update public.products set image_url = 'assets/images/products/burger.png' where id = 'classic-burger';
update public.products set image_url = 'assets/images/products/pizza.png' where id = 'margherita-pizza';
update public.products set image_url = 'assets/images/products/chicken_bucket.png' where id = 'fried-chicken-bucket';
update public.products set image_url = 'assets/images/products/sandwich.png' where id = 'chicken-sandwich';
update public.products set image_url = 'assets/images/products/fries.png' where id = 'french-fries';
update public.products set image_url = 'assets/images/products/cola.png' where id = 'coca-cola';
update public.products set image_url = 'assets/images/products/milk.png' where id = 'milk';
update public.products set image_url = 'assets/images/products/eggs.png' where id = 'eggs';

-- ───────────── More products
insert into public.products
  (id, category_id, name_en, name_ar, description_en, description_ar,
   price_piasters, image_url, rating, is_popular, sort) values
  ('pepperoni-pizza', 'pizza', 'Pepperoni Pizza', 'بيتزا بيبروني',
   'Crispy pepperoni and melted mozzarella.', 'بيبروني مقرمش وموتزاريلا دايبة.',
   17000, 'assets/images/products/pizza.png', 4.7, false, 1),
  ('pizza-slice', 'pizza', 'Pizza Slice', 'شريحة بيتزا',
   'One hot slice, ready now.', 'شريحة سخنة وجاهزة.',
   4500, 'assets/images/products/pizza_slice.png', 4.5, false, 2),
  ('chicken-bucket-large', 'chicken', 'Family Chicken Bucket', 'باكت فراخ عائلي',
   'Twelve golden pieces for the family.', 'اتناشر قطعة دهبي للعيلة.',
   24000, 'assets/images/products/chicken_bucket.png', 4.8, false, 1),
  ('chocolate-cake', 'sweets', 'Chocolate Cake', 'تورتة شوكولاتة',
   'A rich slice with a cherry on top.', 'شريحة غنية بالشوكولاتة وعليها كرزة.',
   6500, 'assets/images/products/cake.png', 4.9, true, 1),
  ('donuts', 'sweets', 'Fresh Donuts', 'دوناتس فريش',
   'Three glazed donuts.', 'تلات دوناتس بالجلازور.',
   5500, 'assets/images/products/donuts.png', 4.6, false, 2),
  ('bananas', 'fruits', 'Bananas', 'موز',
   'A fresh bunch, sold by the kilo.', 'مجموعة موز فريش.',
   3000, 'assets/images/products/bananas.png', null, false, 1),
  ('apple-banana', 'fruits', 'Apple & Banana Pack', 'علبة تفاح وموز',
   'Fresh apples and bananas.', 'تفاح وموز فريش.',
   4000, 'assets/images/products/fruits.png', null, false, 2),
  ('lays-chips', 'snacks', 'Potato Chips', 'شيبسي',
   'Crunchy salted chips.', 'شيبسي مقرمش بالملح.',
   1500, 'assets/images/products/chips.png', 4.4, true, 1),
  ('iced-coffee', 'drinks', 'Iced Coffee', 'آيس كوفي',
   'Cold coffee over ice.', 'قهوة ساقعة على تلج.',
   3500, 'assets/images/products/drink.png', 4.6, true, 2),
  ('orange-soda', 'drinks', 'Orange Soda', 'مشروب برتقال',
   'Ice-cold can.', 'كانز ساقع.',
   1500, 'assets/images/products/orange_soda.png', null, false, 3),
  ('grocery-bag', 'groceries', 'Fresh Grocery Bag', 'شنطة خضار فريش',
   'Vegetables for the week.', 'خضار الأسبوع.',
   25000, 'assets/images/products/grocery_bag.png', null, false, 3),
  ('paper-towels', 'essentials', 'Paper Towels', 'مناديل مطبخ',
   'A roll of kitchen towels.', 'رول مناديل للمطبخ.',
   4500, 'assets/images/products/essentials.png', null, false, 1)
on conflict (id) do nothing;

-- ───────────── Offers
update public.offers set image_url = 'assets/images/home/offer_pizza.png';
