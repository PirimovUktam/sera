-- ============================================================================
-- Sera — Katalog seed ma'lumotlari (Phase 1)
--
-- 4 kategoriya, 10 realistik kosmetika mahsuloti (yuz kremlari), variantlar.
-- Qamrov: featured, discounted, new arrivals.
-- Narxlar TIYINDA (1 so'm = 100 tiyin).
--
-- Idempotent: barqaror UUID'lar bilan; qayta ishga tushirilsa upsert qiladi.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Kategoriyalar
-- ---------------------------------------------------------------------------
insert into public.categories (id, name_uz, name_ru, icon, color, sort_order, is_active) values
  ('11111111-1111-1111-1111-111111111101', 'Yuz kremlari',     'Кремы для лица',        'spa',          '#C9956B', 1, true),
  ('11111111-1111-1111-1111-111111111102', 'Namlovchi kremlar','Увлажняющие кремы',     'water_drop',   '#D4A0A6', 2, true),
  ('11111111-1111-1111-1111-111111111103', 'Tungi parvarish',  'Ночной уход',           'nightlight',   '#A87850', 3, true),
  ('11111111-1111-1111-1111-111111111104', 'Quyoshdan himoya', 'Защита от солнца',      'wb_sunny',     '#F0AD4E', 4, true)
on conflict (id) do update set
  name_uz = excluded.name_uz,
  name_ru = excluded.name_ru,
  icon = excluded.icon,
  color = excluded.color,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active;

-- ---------------------------------------------------------------------------
-- Mahsulotlar
-- ---------------------------------------------------------------------------
insert into public.products (
  id, name_uz, name_ru, description_uz, description_ru,
  short_description_uz, short_description_ru, category_id,
  images, ingredients, skin_types, rating, review_count,
  is_new, is_featured, is_active
) values
  -- 1: featured
  ('22222222-2222-2222-2222-222222222201',
   'Hydra Glow namlovchi krem', 'Увлажняющий крем Hydra Glow',
   'Terini chuqur namlaydi va yorqinlik beradi. Gialuron kislotasi bilan boyitilgan.',
   'Глубоко увлажняет кожу и придаёт сияние. Обогащён гиалуроновой кислотой.',
   'Kunlik namlovchi krem', 'Дневной увлажняющий крем',
   '11111111-1111-1111-1111-111111111102',
   '["https://images.unsplash.com/photo-1556228578-8c89e6adf883"]'::jsonb,
   '[{"uz":"Gialuron kislotasi","ru":"Гиалуроновая кислота"},{"uz":"Glitserin","ru":"Глицерин"}]'::jsonb,
   '[{"uz":"Quruq","ru":"Сухая"},{"uz":"Normal","ru":"Нормальная"}]'::jsonb,
   4.7, 128, false, true, true),

  -- 2: featured + discounted
  ('22222222-2222-2222-2222-222222222202',
   'Retinol Night yangilovchi krem', 'Ночной крем Retinol Night',
   'Tunda terini yangilaydi, ajinlarni kamaytiradi. Retinol va E vitamini.',
   'Обновляет кожу ночью, уменьшает морщины. Ретинол и витамин E.',
   'Tungi yoshartiruvchi krem', 'Ночной омолаживающий крем',
   '11111111-1111-1111-1111-111111111103',
   '["https://images.unsplash.com/photo-1612817288484-6f916006741a"]'::jsonb,
   '[{"uz":"Retinol","ru":"Ретинол"},{"uz":"E vitamini","ru":"Витамин E"}]'::jsonb,
   '[{"uz":"Normal","ru":"Нормальная"},{"uz":"Yog''li","ru":"Жирная"}]'::jsonb,
   4.8, 96, false, true, true),

  -- 3: new arrival
  ('22222222-2222-2222-2222-222222222203',
   'Vitamin C yorituvchi krem', 'Осветляющий крем Vitamin C',
   'Teri rangini tenglashtiradi va yorqinlik beradi. Antioksidantlarga boy.',
   'Выравнивает тон кожи и придаёт сияние. Богат антиоксидантами.',
   'C vitaminli krem', 'Крем с витамином C',
   '11111111-1111-1111-1111-111111111101',
   '["https://images.unsplash.com/photo-1620916566398-39f1143ab7be"]'::jsonb,
   '[{"uz":"C vitamini","ru":"Витамин C"},{"uz":"Niasinamid","ru":"Ниацинамид"}]'::jsonb,
   '[{"uz":"Barcha turlar","ru":"Все типы"}]'::jsonb,
   4.5, 54, true, false, true),

  -- 4: new arrival + featured
  ('22222222-2222-2222-2222-222222222204',
   'Aqua Fresh gel-krem', 'Гель-крем Aqua Fresh',
   'Yengil gel teksturali, yog''siz namlik. Yog''li teri uchun ideal.',
   'Лёгкая гелевая текстура, увлажнение без жирности. Идеален для жирной кожи.',
   'Yengil gel-krem', 'Лёгкий гель-крем',
   '11111111-1111-1111-1111-111111111102',
   '["https://images.unsplash.com/photo-1598440947619-2c35fc9aa908"]'::jsonb,
   '[{"uz":"Aloe vera","ru":"Алоэ вера"},{"uz":"Gialuron kislotasi","ru":"Гиалуроновая кислота"}]'::jsonb,
   '[{"uz":"Yog''li","ru":"Жирная"},{"uz":"Aralash","ru":"Комбинированная"}]'::jsonb,
   4.6, 41, true, true, true),

  -- 5: discounted
  ('22222222-2222-2222-2222-222222222205',
   'SPF 50 quyoshdan himoya krem', 'Солнцезащитный крем SPF 50',
   'UVA/UVB nurlaridan ishonchli himoya. Kunlik foydalanish uchun.',
   'Надёжная защита от UVA/UVB лучей. Для ежедневного использования.',
   'SPF 50 himoya krem', 'Защитный крем SPF 50',
   '11111111-1111-1111-1111-111111111104',
   '["https://images.unsplash.com/photo-1556227702-d1e4e7b5c232"]'::jsonb,
   '[{"uz":"Sink oksidi","ru":"Оксид цинка"},{"uz":"E vitamini","ru":"Витамин E"}]'::jsonb,
   '[{"uz":"Barcha turlar","ru":"Все типы"}]'::jsonb,
   4.4, 73, false, false, true),

  -- 6: featured
  ('22222222-2222-2222-2222-222222222206',
   'Collagen Lift tarang krem', 'Подтягивающий крем Collagen Lift',
   'Terining elastikligini oshiradi va tarang qiladi. Kollagen bilan.',
   'Повышает упругость кожи и подтягивает. С коллагеном.',
   'Tarang qiluvchi krem', 'Подтягивающий крем',
   '11111111-1111-1111-1111-111111111101',
   '["https://images.unsplash.com/photo-1570194065650-d99fb4bedf0a"]'::jsonb,
   '[{"uz":"Kollagen","ru":"Коллаген"},{"uz":"Peptidlar","ru":"Пептиды"}]'::jsonb,
   '[{"uz":"Quruq","ru":"Сухая"},{"uz":"Yetuk","ru":"Зрелая"}]'::jsonb,
   4.9, 152, false, true, true),

  -- 7: standart
  ('22222222-2222-2222-2222-222222222207',
   'Soothing Calm tinchlantiruvchi krem', 'Успокаивающий крем Soothing Calm',
   'Sezgir terini tinchlantiradi, qizarishni kamaytiradi. Pantenol bilan.',
   'Успокаивает чувствительную кожу, уменьшает покраснение. С пантенолом.',
   'Tinchlantiruvchi krem', 'Успокаивающий крем',
   '11111111-1111-1111-1111-111111111102',
   '["https://images.unsplash.com/photo-1608248543803-ba4f8c70ae0b"]'::jsonb,
   '[{"uz":"Pantenol","ru":"Пантенол"},{"uz":"Romashka","ru":"Ромашка"}]'::jsonb,
   '[{"uz":"Sezgir","ru":"Чувствительная"}]'::jsonb,
   4.3, 38, false, false, true),

  -- 8: discounted + new
  ('22222222-2222-2222-2222-222222222208',
   'Night Repair tiklovchi krem', 'Восстанавливающий крем Night Repair',
   'Tunda terini tiklaydi va oziqlantiradi. Skvalan va ceramidlar.',
   'Восстанавливает и питает кожу ночью. Сквалан и церамиды.',
   'Tungi tiklovchi krem', 'Ночной восстанавливающий крем',
   '11111111-1111-1111-1111-111111111103',
   '["https://images.unsplash.com/photo-1631730486572-226d1f595b68"]'::jsonb,
   '[{"uz":"Skvalan","ru":"Сквалан"},{"uz":"Ceramidlar","ru":"Церамиды"}]'::jsonb,
   '[{"uz":"Quruq","ru":"Сухая"},{"uz":"Normal","ru":"Нормальная"}]'::jsonb,
   4.7, 61, true, false, true),

  -- 9: standart
  ('22222222-2222-2222-2222-222222222209',
   'Matte Control krem', 'Крем Matte Control',
   'Yog'' ajralishini nazorat qiladi, matlik beradi. Yog''li teri uchun.',
   'Контролирует жирность, придаёт матовость. Для жирной кожи.',
   'Matlovchi krem', 'Матирующий крем',
   '11111111-1111-1111-1111-111111111101',
   '["https://images.unsplash.com/photo-1556228720-195a672e8a03"]'::jsonb,
   '[{"uz":"Niasinamid","ru":"Ниацинамид"},{"uz":"Sink","ru":"Цинк"}]'::jsonb,
   '[{"uz":"Yog''li","ru":"Жирная"},{"uz":"Aralash","ru":"Комбинированная"}]'::jsonb,
   4.2, 29, false, false, true),

  -- 10: featured + discounted
  ('22222222-2222-2222-2222-222222222210',
   'Mineral Glow SPF 30 krem', 'Крем Mineral Glow SPF 30',
   'Namlik, himoya va yorqinlik bir vositada. Mineral filtrlar bilan.',
   'Увлажнение, защита и сияние в одном средстве. С минеральными фильтрами.',
   'SPF 30 namlovchi krem', 'Увлажняющий крем SPF 30',
   '11111111-1111-1111-1111-111111111104',
   '["https://images.unsplash.com/photo-1601049541289-9b1b7bbbfe19"]'::jsonb,
   '[{"uz":"Titan dioksidi","ru":"Диоксид титана"},{"uz":"Gialuron kislotasi","ru":"Гиалуроновая кислота"}]'::jsonb,
   '[{"uz":"Barcha turlar","ru":"Все типы"}]'::jsonb,
   4.6, 88, false, true, true)
on conflict (id) do update set
  name_uz = excluded.name_uz, name_ru = excluded.name_ru,
  description_uz = excluded.description_uz, description_ru = excluded.description_ru,
  short_description_uz = excluded.short_description_uz, short_description_ru = excluded.short_description_ru,
  category_id = excluded.category_id, images = excluded.images,
  ingredients = excluded.ingredients, skin_types = excluded.skin_types,
  rating = excluded.rating, review_count = excluded.review_count,
  is_new = excluded.is_new, is_featured = excluded.is_featured, is_active = excluded.is_active;

-- ---------------------------------------------------------------------------
-- Variantlar (narxlar TIYINDA). Ba'zilarda discount_price_tiyin bor.
-- ---------------------------------------------------------------------------
insert into public.product_variants (id, product_id, volume_ml, price_tiyin, discount_price_tiyin, stock, sort_order) values
  -- P1 Hydra Glow
  ('33333333-3333-3333-3333-333333330101', '22222222-2222-2222-2222-222222222201', 30,  8900000,  null,     50, 1),
  ('33333333-3333-3333-3333-333333330102', '22222222-2222-2222-2222-222222222201', 50, 13500000,  null,     35, 2),
  -- P2 Retinol Night (discounted)
  ('33333333-3333-3333-3333-333333330201', '22222222-2222-2222-2222-222222222202', 30, 15000000, 11900000,  40, 1),
  ('33333333-3333-3333-3333-333333330202', '22222222-2222-2222-2222-222222222202', 50, 22000000, 17900000,  20, 2),
  -- P3 Vitamin C (new)
  ('33333333-3333-3333-3333-333333330301', '22222222-2222-2222-2222-222222222203', 30, 12500000,  null,     60, 1),
  -- P4 Aqua Fresh (new + featured)
  ('33333333-3333-3333-3333-333333330401', '22222222-2222-2222-2222-222222222204', 50,  9900000,  null,     70, 1),
  ('33333333-3333-3333-3333-333333330402', '22222222-2222-2222-2222-222222222204', 75, 13900000,  null,     45, 2),
  -- P5 SPF 50 (discounted)
  ('33333333-3333-3333-3333-333333330501', '22222222-2222-2222-2222-222222222205', 50, 10500000,  8400000,  55, 1),
  -- P6 Collagen Lift (featured)
  ('33333333-3333-3333-3333-333333330601', '22222222-2222-2222-2222-222222222206', 50, 24900000,  null,     25, 1),
  ('33333333-3333-3333-3333-333333330602', '22222222-2222-2222-2222-222222222206', 30, 17900000,  null,     30, 2),
  -- P7 Soothing Calm
  ('33333333-3333-3333-3333-333333330701', '22222222-2222-2222-2222-222222222207', 50,  9500000,  null,     48, 1),
  -- P8 Night Repair (discounted + new)
  ('33333333-3333-3333-3333-333333330801', '22222222-2222-2222-2222-222222222208', 50, 18900000, 15100000,  33, 1),
  -- P9 Matte Control
  ('33333333-3333-3333-3333-333333330901', '22222222-2222-2222-2222-222222222209', 30,  7900000,  null,     65, 1),
  -- P10 Mineral Glow (featured + discounted)
  ('33333333-3333-3333-3333-333333331001', '22222222-2222-2222-2222-222222222210', 50, 14900000, 11920000,  42, 1)
on conflict (id) do update set
  product_id = excluded.product_id, volume_ml = excluded.volume_ml,
  price_tiyin = excluded.price_tiyin, discount_price_tiyin = excluded.discount_price_tiyin,
  stock = excluded.stock, sort_order = excluded.sort_order;

-- ---------------------------------------------------------------------------
-- Bannerlar (Home karuseli uchun)
-- ---------------------------------------------------------------------------
insert into public.banners (id, title_uz, title_ru, subtitle_uz, subtitle_ru, image_url, gradient_colors, link_type, link_id, is_active, sort_order) values
  ('44444444-4444-4444-4444-444444444401',
   'Yangi kolleksiya', 'Новая коллекция',
   'Tabiiy parvarish vositalari', 'Натуральные средства ухода',
   'https://images.unsplash.com/photo-1556228453-efd6c1ff04f6',
   '["#C9956B","#A87850"]'::jsonb, 'category', '11111111-1111-1111-1111-111111111101', true, 1),
  ('44444444-4444-4444-4444-444444444402',
   'Chegirmalar', 'Скидки',
   '20% gacha tanlangan kremlarga', 'До 20% на избранные кремы',
   'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9',
   '["#D4A0A6","#B8848B"]'::jsonb, 'product', '22222222-2222-2222-2222-222222222202', true, 2)
on conflict (id) do update set
  title_uz = excluded.title_uz, title_ru = excluded.title_ru,
  subtitle_uz = excluded.subtitle_uz, subtitle_ru = excluded.subtitle_ru,
  image_url = excluded.image_url, gradient_colors = excluded.gradient_colors,
  link_type = excluded.link_type, link_id = excluded.link_id,
  is_active = excluded.is_active, sort_order = excluded.sort_order;
