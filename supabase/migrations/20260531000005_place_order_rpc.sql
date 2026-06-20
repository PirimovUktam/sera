-- ============================================================================
-- Sera — place_order() RPC (Phase 1)
--
-- Maqsad: buyurtmani XAVFSIZ va ATOMIK yaratish.
--   * Server-side total qayta hisoblash (client narxiga ISHONMAYDI)
--   * order_items narxini product_variants dan oladi (snapshot emas — haqiqiy)
--   * stok tekshirish va dekrement (race-safe)
--   * orders + order_items bitta tranzaksiyada (atomik)
--   * order_number generatsiya (sequence)
--
-- SECURITY DEFINER — RLS'ni chetlab o'tadi, lekin funksiya ichida
-- user_id = auth.uid() majburiy qilinadi.
--
-- Kirish (p_items): jsonb massiv, har element:
--   { "product_id": uuid, "variant_id": uuid, "quantity": int }
-- Client faqat NIMA va QANCHA so'raydi — NARXNI server hal qiladi.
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

  -- 7. Promo validatsiya va discount (server-side)
  if p_promo_code is not null and length(trim(p_promo_code)) > 0 then
    -- Phase 1: promo_codes jadvali hali yo'q — discount 0 qoldiriladi.
    -- Kelajakda bu yerda promo_codes jadvalidan validatsiya qilinadi.
    v_discount := 0;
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

  return v_order;
end;
$$;

-- RPC'ni authenticated foydalanuvchilarga ochamiz (anon emas).
revoke all on function public.place_order(text, text, jsonb, text, jsonb, text, text) from public;
grant execute on function public.place_order(text, text, jsonb, text, jsonb, text, text) to authenticated;
