-- ============================================================================
-- Sera — Buyurtma bekor qilinganda promo used_count ni qaytarish (HIGH fix)
--
-- Muammo: place_order `used_count++` qiladi va promo_redemptions yozadi.
-- Eski cancelOrder faqat status='cancelled' qilardi — used_count qaytarilmas,
-- redemption qolardi. Cheklangan promo (usage_limit > 0) sun'iy tugaydi.
--
-- QAROR: used_count QAYTARILADI (revert), redemption O'CHIRILADI.
--   Sabab: tugallanmagan buyurtma promo limitini "yoqib yubormasligi" kerak.
--   Invariant: used_count == aktiv (bekor qilinmagan) redemptions soni.
--
-- Xavfsizlik:
--   * SECURITY DEFINER + auth.uid() egalik tekshiruvi
--   * Faqat pending/confirmed → cancelled (mavjud xulq saqlanadi)
--   * Idempotent: allaqachon cancelled bo'lsa NO-OP (double-revert yo'q)
--   * FOR UPDATE lock (order + promo qatorlari) — race-safe
--   * used_count >= 0 himoyasi (greatest(0, ...))
-- ============================================================================

create or replace function public.cancel_order(p_order_id uuid)
returns public.orders
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id    uuid := auth.uid();
  v_order      public.orders;
  v_redemption public.promo_redemptions;
begin
  -- 1. Autentifikatsiya
  if v_user_id is null then
    raise exception 'Avtorizatsiya talab qilinadi';
  end if;

  -- 2. Buyurtmani qulflaymiz (race-safe)
  select * into v_order
  from public.orders
  where id = p_order_id
  for update;

  if not found then
    raise exception 'Buyurtma topilmadi';
  end if;

  -- 3. Egalik tekshiruvi — faqat o'z buyurtmasini bekor qila oladi
  if v_order.user_id <> v_user_id then
    raise exception 'Bu buyurtmani bekor qilish huquqi yo''q';
  end if;

  -- 4. Idempotentlik: allaqachon cancelled bo'lsa — NO-OP, double-revert yo'q
  if v_order.status = 'cancelled' then
    return v_order;
  end if;

  -- 5. Faqat pending/confirmed bekor qilinadi (mavjud biznes qoidasi)
  if v_order.status not in ('pending', 'confirmed') then
    raise exception 'Bu holatdagi buyurtmani bekor qilib bo''lmaydi';
  end if;

  -- 6. Statusni cancelled ga o'tkazamiz
  update public.orders
  set status = 'cancelled'
  where id = p_order_id
  returning * into v_order;

  -- 7. Promo redemption mavjud bo'lsa — used_count qaytaramiz + redemption o'chiramiz
  --    Bitta order uchun ko'pi bilan bitta redemption (place_order shunday yozadi).
  select * into v_redemption
  from public.promo_redemptions
  where order_id = p_order_id
  for update;

  if found then
    -- used_count ni qaytarish (greatest(0,...) — manfiy bo'lib ketmasin)
    update public.promo_codes
    set used_count = greatest(0, used_count - 1)
    where id = v_redemption.promo_id;

    -- Redemption yozuvini o'chiramiz (invariant saqlanadi)
    delete from public.promo_redemptions
    where id = v_redemption.id;
  end if;

  return v_order;
end;
$$;

-- Ruxsat: authenticated foydalanuvchilar
revoke all on function public.cancel_order(uuid) from public;
grant execute on function public.cancel_order(uuid) to authenticated;
