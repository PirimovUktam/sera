-- ============================================================================
-- Sera — Promo Codes (Sprint 2)
--
-- Jadvallar:
--   promo_codes        — promo kod qoidalari
--   promo_redemptions  — foydalanuvchi/buyurtma bo'yicha ishlatish tarixi
--
-- RPC:
--   validate_promo(p_code, p_subtotal_tiyin) — typed composite qaytaradi
--
-- place_order() yangilanishi:
--   promo_codes jadvalidan server-side validatsiya + FOR UPDATE lock
--   promo_redemptions yozuvi
--   yakuniy discount hisoblash
-- ============================================================================

-- ============================================================================
-- 1. promo_codes
-- ============================================================================

create table if not exists public.promo_codes (
  id                 uuid        primary key default gen_random_uuid(),
  code               text        not null unique,
  discount_type      text        not null check (discount_type in ('percentage', 'fixed')),
  -- percentage: 0-100 (foiz), fixed: tiyin
  discount_value     bigint      not null check (discount_value > 0),
  min_order_tiyin    bigint      not null default 0,
  max_discount_tiyin bigint,          -- percentage uchun chegara (null = cheksiz)
  usage_limit        int         not null default 0, -- 0 = cheksiz
  used_count         int         not null default 0,
  starts_at          timestamptz,
  expires_at         timestamptz,
  is_active          boolean     not null default true,
  created_at         timestamptz not null default now()
);

create index if not exists idx_promo_codes_code
  on public.promo_codes (upper(code));

create index if not exists idx_promo_codes_active
  on public.promo_codes (is_active, expires_at)
  where is_active = true;

-- ============================================================================
-- 2. promo_redemptions — foydalanuvchi/buyurtma bo'yicha tarix
-- ============================================================================

create table if not exists public.promo_redemptions (
  id            uuid        primary key default gen_random_uuid(),
  promo_id      uuid        not null references public.promo_codes(id),
  user_id       uuid        not null references auth.users(id),
  order_id      uuid        not null references public.orders(id),
  discount_tiyin bigint     not null,
  redeemed_at   timestamptz not null default now()
);

create index if not exists idx_promo_redemptions_promo
  on public.promo_redemptions (promo_id);

create index if not exists idx_promo_redemptions_user
  on public.promo_redemptions (user_id);

create index if not exists idx_promo_redemptions_order
  on public.promo_redemptions (order_id);

-- ============================================================================
-- 3. RLS
-- ============================================================================

alter table public.promo_codes enable row level security;

-- Authenticated foydalanuvchi faqat aktiv promo'larni ko'ra oladi
create policy "promo_codes_select"
  on public.promo_codes
  for select
  to authenticated
  using (is_active = true);

-- Foydalanuvchi promo kodlarni o'zgartira olmaydi — faqat service_role
-- (admin panel alohida service_role key bilan ishlaydi)

alter table public.promo_redemptions enable row level security;

-- Foydalanuvchi faqat o'z redemption'larini ko'radi
create policy "promo_redemptions_select_own"
  on public.promo_redemptions
  for select
  to authenticated
  using (user_id = auth.uid());

-- Insert faqat service_role (place_order SECURITY DEFINER orqali)
-- Foydalanuvchi to'g'ridan-to'g'ri redemption qo'sha olmaydi

-- ============================================================================
-- 4. Typed composite type — validate_promo qaytaradi
--    (JSONB emas — typed, IDE'da aniq, mapper sodda)
-- ============================================================================

drop type if exists public.promo_validation_result cascade;

create type public.promo_validation_result as (
  is_valid          boolean,
  reason            text,     -- 'ok','not_found','disabled','not_started',
                              -- 'expired','usage_limit_reached',
                              -- 'min_order_not_reached'
  promo_id          uuid,
  code              text,
  discount_type     text,
  discount_value    bigint,
  discount_tiyin    bigint,   -- hisoblangan chegirma
  min_order_tiyin   bigint,
  max_discount_tiyin bigint,
  expires_at        timestamptz
);

-- ============================================================================
-- 5. validate_promo RPC
--    READ-ONLY — used_count o'zgarmaydi
--    Typed composite qaytaradi
-- ============================================================================

create or replace function public.validate_promo(
  p_code           text,
  p_subtotal_tiyin bigint
)
returns public.promo_validation_result
language plpgsql
security definer
set search_path = public
as $$
declare
  v_promo  public.promo_codes%rowtype;
  v_result public.promo_validation_result;
  v_discount bigint;
begin
  -- Asosiy holat: hamma maydonlar null (is_valid = false default)
  v_result.is_valid := false;
  v_result.discount_tiyin := 0;

  -- Kodni topish (case-insensitive)
  select * into v_promo
  from public.promo_codes
  where upper(trim(code)) = upper(trim(p_code))
  for share; -- concurrent read lock, race condition uchun xavfsiz

  if not found then
    v_result.reason := 'not_found';
    return v_result;
  end if;

  -- is_active tekshiruvi
  if not v_promo.is_active then
    v_result.reason := 'disabled';
    return v_result;
  end if;

  -- starts_at tekshiruvi
  if v_promo.starts_at is not null and v_promo.starts_at > now() then
    v_result.reason := 'not_started';
    return v_result;
  end if;

  -- expires_at tekshiruvi
  if v_promo.expires_at is not null and v_promo.expires_at < now() then
    v_result.reason := 'expired';
    return v_result;
  end if;

  -- usage_limit tekshiruvi
  if v_promo.usage_limit > 0 and v_promo.used_count >= v_promo.usage_limit then
    v_result.reason := 'usage_limit_reached';
    return v_result;
  end if;

  -- min_order_tiyin tekshiruvi
  if p_subtotal_tiyin < v_promo.min_order_tiyin then
    v_result.reason := 'min_order_not_reached';
    v_result.min_order_tiyin := v_promo.min_order_tiyin;
    return v_result;
  end if;

  -- Chegirma hisoblash
  if v_promo.discount_type = 'percentage' then
    v_discount := (p_subtotal_tiyin * v_promo.discount_value) / 100;
    if v_promo.max_discount_tiyin is not null then
      v_discount := least(v_discount, v_promo.max_discount_tiyin);
    end if;
  else
    -- fixed
    v_discount := v_promo.discount_value;
  end if;

  -- Chegirma subtotaldan oshmasin
  v_discount := least(v_discount, p_subtotal_tiyin);

  -- Muvaffaqiyatli natija
  v_result.is_valid          := true;
  v_result.reason            := 'ok';
  v_result.promo_id          := v_promo.id;
  v_result.code              := v_promo.code;
  v_result.discount_type     := v_promo.discount_type;
  v_result.discount_value    := v_promo.discount_value;
  v_result.discount_tiyin    := v_discount;
  v_result.min_order_tiyin   := v_promo.min_order_tiyin;
  v_result.max_discount_tiyin := v_promo.max_discount_tiyin;
  v_result.expires_at        := v_promo.expires_at;

  return v_result;
end;
$$;

-- validate_promo: authenticated foydalanuvchilarga ruxsat
revoke all on function public.validate_promo(text, bigint) from public;
grant execute on function public.validate_promo(text, bigint) to authenticated;

-- ============================================================================
-- 6. place_order() yangilanishi — promo validatsiya + redemption
--    Eski funksiya REPLACE qilinadi
-- ============================================================================

create or replace function public.place_order(
  p_user_name      text,
  p_user_phone     text,
  p_address        jsonb,
  p_payment_method text,
  p_items          jsonb,
  p_promo_code     text default null,
  p_notes          text default null
)
returns public.orders
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id        uuid := auth.uid();
  v_order          public.orders;
  v_order_id       uuid := gen_random_uuid();
  v_order_number   text;
  v_subtotal       bigint := 0;
  v_delivery_fee   bigint := 2500000; -- 25 000 so'm (TIYINDA)
  v_discount       bigint := 0;
  v_total          bigint := 0;
  v_item           jsonb;
  v_product_id     uuid;
  v_variant_id     uuid;
  v_quantity       int;
  v_variant        public.product_variants;
  v_product        public.products;
  v_unit_price     bigint;
  -- promo
  v_promo          public.promo_codes;
  v_promo_id       uuid := null;
begin
  -- 1. Autentifikatsiya tekshiruvi
  if v_user_id is null then
    raise exception 'Avtorizatsiya talab qilinadi';
  end if;

  -- 2. To'lov usuli validatsiyasi
  if p_payment_method not in ('cash','payme','click','card_transfer') then
    raise exception 'Noto''g''ri to''lov usuli: %', p_payment_method;
  end if;

  -- 3. Bo'sh savat tekshiruvi
  if p_items is null or jsonb_array_length(p_items) = 0 then
    raise exception 'Savat bo''sh';
  end if;

  -- 4. order_number generatsiya (sequence — race-safe)
  v_order_number := 'SR-' || lpad(nextval('public.orders_number_seq')::text, 6, '0');

  -- 5. Buyurtmani avval yaratamiz (order_items FK uchun)
  insert into public.orders (
    id, order_number, user_id, user_name, user_phone,
    subtotal_tiyin, delivery_fee_tiyin, discount_tiyin, total_tiyin,
    status, address, payment_method, promo_code, notes
  ) values (
    v_order_id, v_order_number, v_user_id, p_user_name, p_user_phone,
    0, v_delivery_fee, 0, 0,
    'pending', p_address, p_payment_method, p_promo_code, p_notes
  )
  returning * into v_order;

  -- 6. Har bir element bo'yicha: narx server'dan, stok tekshirish + dekrement
  for v_item in select * from jsonb_array_elements(p_items)
  loop
    v_product_id := (v_item->>'product_id')::uuid;
    v_variant_id := (v_item->>'variant_id')::uuid;
    v_quantity   := (v_item->>'quantity')::int;

    if v_quantity is null or v_quantity <= 0 then
      raise exception 'Noto''g''ri miqdor';
    end if;

    -- Variant satrini qulflaymiz (race-safe stok dekrement uchun)
    select * into v_variant
    from public.product_variants
    where id = v_variant_id and product_id = v_product_id
    for update;

    if not found then
      raise exception 'Variant topilmadi: %', v_variant_id;
    end if;

    -- Stok tekshiruvi
    if v_variant.stock < v_quantity then
      raise exception 'Yetarli stok yo''q (mahsulot: %)', v_product_id;
    end if;

    -- Mahsulot (snapshot uchun nom/rasm)
    select * into v_product
    from public.products
    where id = v_product_id and is_active = true;

    if not found then
      raise exception 'Mahsulot mavjud emas: %', v_product_id;
    end if;

    -- Narx SERVER'dan (chegirma bo'lsa chegirma narxi)
    v_unit_price := coalesce(v_variant.discount_price_tiyin, v_variant.price_tiyin);
    v_subtotal := v_subtotal + (v_unit_price * v_quantity);

    -- Stokni kamaytirish
    update public.product_variants
    set stock = stock - v_quantity
    where id = v_variant_id;

    -- order_items snapshot
    insert into public.order_items (
      order_id, product_id, product_name, product_image,
      variant_id, variant_name, unit_price_tiyin, quantity, category_id
    ) values (
      v_order_id,
      v_product_id,
      v_product.name_uz,
      coalesce((v_product.images->>0), ''),
      v_variant_id,
      v_variant.volume_ml::text || ' ml',
      v_unit_price,
      v_quantity,
      v_product.category_id
    );
  end loop;

  -- 7. Promo validatsiya va discount — SERVER-SIDE, FOR UPDATE lock
  if p_promo_code is not null and length(trim(p_promo_code)) > 0 then

    -- FOR UPDATE: concurrent buyurtmalarda race condition oldini oladi
    -- Bir vaqtda faqat bitta tranzaksiya bu qatorni o'zgartira oladi
    select * into v_promo
    from public.promo_codes
    where upper(trim(code)) = upper(trim(p_promo_code))
    for update;

    -- Barcha validatsiyalar qayta (client validatsiyasiga ISHONMAYMIZ)
    if not found then
      raise exception 'Promo kod topilmadi: %', p_promo_code;
    end if;

    if not v_promo.is_active then
      raise exception 'Promo kod faol emas: %', p_promo_code;
    end if;

    if v_promo.starts_at is not null and v_promo.starts_at > now() then
      raise exception 'Promo kod hali kuchga kirmagan';
    end if;

    if v_promo.expires_at is not null and v_promo.expires_at < now() then
      raise exception 'Promo kodning muddati o''tgan';
    end if;

    if v_promo.usage_limit > 0 and v_promo.used_count >= v_promo.usage_limit then
      raise exception 'Promo koddan foydalanish limiti tugagan';
    end if;

    if v_subtotal < v_promo.min_order_tiyin then
      raise exception 'Promo uchun minimal buyurtma: % tiyin', v_promo.min_order_tiyin;
    end if;

    -- Chegirma hisoblash (server formulasi)
    if v_promo.discount_type = 'percentage' then
      v_discount := (v_subtotal * v_promo.discount_value) / 100;
      if v_promo.max_discount_tiyin is not null then
        v_discount := least(v_discount, v_promo.max_discount_tiyin);
      end if;
    else
      v_discount := v_promo.discount_value;
    end if;

    v_discount := least(v_discount, v_subtotal);

    -- Atomik used_count increment
    update public.promo_codes
    set used_count = used_count + 1
    where id = v_promo.id;

    v_promo_id := v_promo.id;
  end if;

  -- 8. Yakuniy total (server hisoblaydi — client'ga ishonmaymiz)
  v_total := v_subtotal + v_delivery_fee - v_discount;
  if v_total < 0 then
    v_total := 0;
  end if;

  -- 9. Buyurtma summalarini yangilash
  update public.orders
  set subtotal_tiyin = v_subtotal,
      discount_tiyin = v_discount,
      total_tiyin    = v_total
  where id = v_order_id
  returning * into v_order;

  -- 10. promo_redemptions yozuvi (promo ishlatilgan bo'lsa)
  if v_promo_id is not null then
    insert into public.promo_redemptions (
      promo_id, user_id, order_id, discount_tiyin
    ) values (
      v_promo_id, v_user_id, v_order_id, v_discount
    );
  end if;

  return v_order;
end;
$$;

-- Ruxsatlar o'zgarmaydi
revoke all on function public.place_order(text, text, jsonb, text, jsonb, text, text) from public;
grant execute on function public.place_order(text, text, jsonb, text, jsonb, text, text) to authenticated;

-- ============================================================================
-- 7. Test seed ma'lumotlari
-- ============================================================================

insert into public.promo_codes (
  code, discount_type, discount_value, min_order_tiyin, usage_limit, is_active
) values
  -- 10% chegirma, minimal buyurtma 50 000 so'm, cheksiz foydalanish
  ('SERA10', 'percentage', 10, 5000000, 0, true),
  -- 20 000 so'm qat'iy chegirma, minimal 100 000 so'm, 100 marta
  ('WELCOME20', 'fixed', 2000000, 10000000, 100, true),
  -- Muddati o'tgan (test uchun)
  ('EXPIRED', 'percentage', 15, 0, 0, true)
on conflict (code) do nothing;

-- EXPIRED promo'ni muddati o'tgan qilamiz
update public.promo_codes
set expires_at = now() - interval '1 day'
where code = 'EXPIRED';
