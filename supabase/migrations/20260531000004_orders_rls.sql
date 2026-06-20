-- ============================================================================
-- Sera — Orders RLS siyosatlari (Phase 1)
--
-- Tamoyil:
--   * CREATE — authenticated foydalanuvchi faqat O'Z nomidan (user_id = auth.uid())
--   * READ   — egasi yoki admin
--   * UPDATE — faqat admin (status o'zgartirish)
--   * DELETE — hech kim (buyurtmalar o'chirilmaydi; cancelled status ishlatiladi)
--
-- Eslatma: buyurtma yaratish odatda `place_order()` RPC orqali amalga oshadi
-- (SECURITY DEFINER, atomik, server-side total). To'g'ridan-to'g'ri INSERT ham
-- RLS bilan himoyalangan — har holatda user_id = auth.uid() majburiy.
-- `is_admin()` katalog RLS migratsiyasida yaratilgan (app_metadata.is_admin).
-- ============================================================================

alter table public.orders      enable row level security;
alter table public.order_items enable row level security;

-- ---------------------------------------------------------------------------
-- orders
-- ---------------------------------------------------------------------------
drop policy if exists orders_owner_read on public.orders;
create policy orders_owner_read
  on public.orders for select
  to authenticated
  using (user_id = auth.uid() or public.is_admin());

drop policy if exists orders_owner_insert on public.orders;
create policy orders_owner_insert
  on public.orders for insert
  to authenticated
  with check (user_id = auth.uid());

drop policy if exists orders_admin_update on public.orders;
create policy orders_admin_update
  on public.orders for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- DELETE siyosati yo'q — hech kim o'chira olmaydi (cancelled status ishlatiladi).

-- ---------------------------------------------------------------------------
-- order_items  (kirish parent orders orqali)
-- ---------------------------------------------------------------------------
drop policy if exists order_items_owner_read on public.order_items;
create policy order_items_owner_read
  on public.order_items for select
  to authenticated
  using (
    exists (
      select 1 from public.orders o
      where o.id = order_items.order_id
        and (o.user_id = auth.uid() or public.is_admin())
    )
  );

drop policy if exists order_items_owner_insert on public.order_items;
create policy order_items_owner_insert
  on public.order_items for insert
  to authenticated
  with check (
    exists (
      select 1 from public.orders o
      where o.id = order_items.order_id
        and o.user_id = auth.uid()
    )
  );

-- UPDATE/DELETE order_items uchun siyosat yo'q — faqat parent CASCADE orqali
-- yoki admin (kelajakda kerak bo'lsa qo'shiladi).
