-- ============================================================================
-- Sera — Orders backend sxemasi (Phase 1)
-- Jadvallar: orders, order_items
-- Narxlar TIYINDA (bigint). Buyurtmalar SNAPSHOT (mahsulot o'zgarsa/o'chsa ham
-- buyurtma o'zgarmaydi).
-- Idempotent: qayta ishga tushirilsa xato bermaydi.
-- ============================================================================

create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------------------
-- order_number uchun ketma-ketlik (takrorlanmas, race-safe)
-- ---------------------------------------------------------------------------
create sequence if not exists public.orders_number_seq start 1;

-- ---------------------------------------------------------------------------
-- Buyurtma holati va to'lov usuli uchun ruxsat etilgan qiymatlar
-- (domain enum'lariga 1:1 mos)
-- ---------------------------------------------------------------------------
-- status: pending|confirmed|processing|shipped|delivering|delivered|cancelled
-- payment_method: cash|payme|click|card_transfer

-- ---------------------------------------------------------------------------
-- orders
-- ---------------------------------------------------------------------------
create table if not exists public.orders (
  id                 uuid primary key default gen_random_uuid(),
  order_number       text not null unique,
  user_id            uuid not null references auth.users (id) on delete restrict,
  user_name          text not null,
  user_phone         text not null,
  subtotal_tiyin     bigint not null,
  delivery_fee_tiyin bigint not null,
  discount_tiyin     bigint not null default 0,
  total_tiyin        bigint not null,
  status             text not null default 'pending',
  address            jsonb not null,
  payment_method     text not null,
  promo_code         text,
  notes              text,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  delivered_at       timestamptz,
  constraint orders_subtotal_nonneg check (subtotal_tiyin >= 0),
  constraint orders_delivery_nonneg check (delivery_fee_tiyin >= 0),
  constraint orders_discount_nonneg check (discount_tiyin >= 0),
  constraint orders_total_nonneg    check (total_tiyin >= 0),
  constraint orders_status_valid check (
    status in ('pending','confirmed','processing','shipped',
               'delivering','delivered','cancelled')
  ),
  constraint orders_payment_valid check (
    payment_method in ('cash','payme','click','card_transfer')
  )
);

create index if not exists orders_user_idx    on public.orders (user_id);
create index if not exists orders_status_idx  on public.orders (status);
create index if not exists orders_created_idx on public.orders (created_at desc);

drop trigger if exists orders_set_updated_at on public.orders;
create trigger orders_set_updated_at
  before update on public.orders
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- order_items  (snapshot — product_id FK EMAS, mahsulot o'chirilsa saqlanadi)
-- ---------------------------------------------------------------------------
create table if not exists public.order_items (
  id               uuid primary key default gen_random_uuid(),
  order_id         uuid not null references public.orders (id) on delete cascade,
  product_id       uuid not null,
  product_name     text not null,
  product_image    text not null default '',
  variant_id       uuid,
  variant_name     text,
  unit_price_tiyin bigint not null,
  quantity         int not null,
  category_id      uuid not null,
  created_at       timestamptz not null default now(),
  constraint order_items_price_nonneg check (unit_price_tiyin >= 0),
  constraint order_items_qty_positive check (quantity > 0)
);

create index if not exists order_items_order_idx on public.order_items (order_id);
