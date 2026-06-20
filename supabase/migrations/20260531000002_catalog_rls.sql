-- ============================================================================
-- Sera — Katalog RLS siyosatlari (Phase 1)
--
-- Tamoyil:
--   * O'qish (SELECT) — ommaviy (anon + authenticated). Katalog public.
--   * Yozish (INSERT/UPDATE/DELETE) — faqat admin (authenticated + is_admin).
--
-- Admin huquqi `app_metadata.is_admin` dan olinadi. `app_metadata` ni
-- foydalanuvchi O'ZGARTIRA OLMAYDI (faqat service_role / admin API), shuning
-- uchun bu client-side `user_metadata` dan ko'ra xavfsiz.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Admin tekshiruvi: JWT ichidagi app_metadata.is_admin = true
-- ---------------------------------------------------------------------------
create or replace function public.is_admin()
returns boolean
language sql
stable
as $$
  select coalesce(
    (auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean,
    false
  );
$$;

-- ---------------------------------------------------------------------------
-- RLS yoqish
-- ---------------------------------------------------------------------------
alter table public.categories       enable row level security;
alter table public.products         enable row level security;
alter table public.product_variants enable row level security;
alter table public.banners          enable row level security;

-- ---------------------------------------------------------------------------
-- categories
-- ---------------------------------------------------------------------------
drop policy if exists categories_public_read on public.categories;
create policy categories_public_read
  on public.categories for select
  using (true);

drop policy if exists categories_admin_write on public.categories;
create policy categories_admin_write
  on public.categories for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ---------------------------------------------------------------------------
-- products
-- ---------------------------------------------------------------------------
drop policy if exists products_public_read on public.products;
create policy products_public_read
  on public.products for select
  using (true);

drop policy if exists products_admin_write on public.products;
create policy products_admin_write
  on public.products for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ---------------------------------------------------------------------------
-- product_variants
-- ---------------------------------------------------------------------------
drop policy if exists variants_public_read on public.product_variants;
create policy variants_public_read
  on public.product_variants for select
  using (true);

drop policy if exists variants_admin_write on public.product_variants;
create policy variants_admin_write
  on public.product_variants for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ---------------------------------------------------------------------------
-- banners
-- ---------------------------------------------------------------------------
drop policy if exists banners_public_read on public.banners;
create policy banners_public_read
  on public.banners for select
  using (true);

drop policy if exists banners_admin_write on public.banners;
create policy banners_admin_write
  on public.banners for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());
