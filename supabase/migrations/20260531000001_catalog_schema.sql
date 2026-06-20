-- ============================================================================
-- Sera — Katalog sxemasi (Phase 1)
-- Jadvallar: categories, products, product_variants, banners
-- Narxlar TIYINDA saqlanadi (bigint). 1 so'm = 100 tiyin.
-- Idempotent: qayta ishga tushirilsa xato bermaydi.
-- ============================================================================

-- gen_random_uuid() uchun (Supabase'da odatda yoqilgan).
create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------------------
-- updated_at ni avtomatik yangilovchi trigger funksiyasi
-- ---------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- categories
-- ---------------------------------------------------------------------------
create table if not exists public.categories (
  id          uuid primary key default gen_random_uuid(),
  name_uz     text not null,
  name_ru     text not null,
  icon        text not null default '',
  color       text not null default '#C9956B',
  parent_id   uuid references public.categories (id) on delete set null,
  sort_order  int not null default 0,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index if not exists categories_parent_idx on public.categories (parent_id);
create index if not exists categories_active_idx on public.categories (is_active);

drop trigger if exists categories_set_updated_at on public.categories;
create trigger categories_set_updated_at
  before update on public.categories
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- products
-- ---------------------------------------------------------------------------
create table if not exists public.products (
  id                     uuid primary key default gen_random_uuid(),
  name_uz                text not null,
  name_ru                text not null,
  description_uz         text not null default '',
  description_ru         text not null default '',
  short_description_uz   text not null default '',
  short_description_ru   text not null default '',
  category_id            uuid not null references public.categories (id) on delete restrict,
  subcategory_id         uuid references public.categories (id) on delete set null,
  images                 jsonb not null default '[]'::jsonb,   -- ["url", ...]
  ingredients            jsonb not null default '[]'::jsonb,   -- [{"uz","ru"}, ...]
  skin_types             jsonb not null default '[]'::jsonb,   -- [{"uz","ru"}, ...]
  rating                 numeric(2,1) not null default 0,
  review_count           int not null default 0,
  is_new                 boolean not null default false,
  is_featured            boolean not null default false,
  is_active              boolean not null default true,
  created_at             timestamptz not null default now(),
  updated_at             timestamptz not null default now(),
  constraint products_rating_range check (rating >= 0 and rating <= 5)
);

create index if not exists products_category_idx on public.products (category_id);
create index if not exists products_active_idx   on public.products (is_active);
create index if not exists products_featured_idx on public.products (is_featured) where is_featured;
create index if not exists products_new_idx       on public.products (is_new) where is_new;

drop trigger if exists products_set_updated_at on public.products;
create trigger products_set_updated_at
  before update on public.products
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- product_variants  (narxlar TIYINDA)
-- ---------------------------------------------------------------------------
create table if not exists public.product_variants (
  id                   uuid primary key default gen_random_uuid(),
  product_id           uuid not null references public.products (id) on delete cascade,
  volume_ml            int not null,
  price_tiyin          bigint not null,
  discount_price_tiyin bigint,
  stock                int not null default 0,
  sort_order           int not null default 0,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  constraint variants_price_nonneg     check (price_tiyin >= 0),
  constraint variants_discount_nonneg  check (discount_price_tiyin is null or discount_price_tiyin >= 0),
  constraint variants_discount_lt_price check (discount_price_tiyin is null or discount_price_tiyin <= price_tiyin),
  constraint variants_stock_nonneg     check (stock >= 0)
);

create index if not exists variants_product_idx  on public.product_variants (product_id);
create index if not exists variants_discount_idx on public.product_variants (discount_price_tiyin)
  where discount_price_tiyin is not null;

drop trigger if exists variants_set_updated_at on public.product_variants;
create trigger variants_set_updated_at
  before update on public.product_variants
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- banners
-- ---------------------------------------------------------------------------
create table if not exists public.banners (
  id              uuid primary key default gen_random_uuid(),
  title_uz        text not null,
  title_ru        text not null,
  subtitle_uz     text not null default '',
  subtitle_ru     text not null default '',
  image_url       text not null default '',
  gradient_colors jsonb not null default '[]'::jsonb,  -- ["#hex", ...]
  link_type       text not null default 'none',
  link_id         text,
  link_url        text,
  is_active       boolean not null default true,
  sort_order      int not null default 0,
  start_date      timestamptz,
  end_date        timestamptz,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

create index if not exists banners_active_idx on public.banners (is_active);

drop trigger if exists banners_set_updated_at on public.banners;
create trigger banners_set_updated_at
  before update on public.banners
  for each row execute function public.set_updated_at();
