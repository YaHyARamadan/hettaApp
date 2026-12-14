-- Real photos for the categories too (Unsplash, free to use), in place of
-- the drawn pictures. Only a category still on a bundled picture changes,
-- so one the admin set is kept.
update public.categories c set image_url = 'https://images.unsplash.com/photo-' || v.photo
  || '?w=600&q=80&auto=format&fit=crop'
from (values
  ('food', '1568901346375-23c9450c58cd'),
  ('groceries', '1542838132-92c53300491e'),
  ('drinks', '1600271886742-f049cd451bba'),
  ('essentials', '1584556812952-905ffd0c611a'),
  ('pizza', '1513104890138-7c749659a591'),
  ('chicken', '1626082927389-6cd097cdc6ec'),
  ('sweets', '1578985545062-69928b1d9587'),
  ('fruits', '1610832958506-aa56368176cf'),
  ('snacks', '1566478989037-eec170784d0b')
) as v (id, photo)
where c.id = v.id and c.image_url like 'assets/%';

-- The offers still on the bundled drawn pizza get a real one.
update public.offers set image_url =
  'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=1200&q=80&auto=format&fit=crop'
where image_url like 'assets/%';
