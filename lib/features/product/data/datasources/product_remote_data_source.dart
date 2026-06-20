import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';
import 'product_mapper.dart';

/// Mahsulot ma'lumotlarining masofaviy manbai (abstrakt).
/// Repository shu interfeysga bog'lanadi — Supabase implementatsiyasi
/// almashtirilishi mumkin (masalan testda soxta manba).
abstract class ProductRemoteDataSource {
  Future<List<Product>> fetchFeatured();
  Future<List<Product>> fetchNewArrivals();
  Future<List<Product>> fetchDiscounted();
  Future<Product?> fetchById(String id);
  Future<List<Product>> fetchByIds(List<String> ids);
  Future<({List<Product> items, bool hasMore})> fetchByCategory({
    required String categoryId,
    required int page,
    required int pageSize,
  });
  Future<List<Product>> search(String query);
}

/// Supabase (PostgREST) asosidagi masofaviy manba.
///
/// Har bir so'rov `products` jadvalini embedded `product_variants` bilan
/// o'qiydi (`select('*, product_variants(*)')`) va faqat `is_active = true`
/// mahsulotlarni qaytaradi.
class SupabaseProductDataSource implements ProductRemoteDataSource {
  SupabaseProductDataSource(this._client);

  final SupabaseClient _client;

  static const String _table = 'products';
  static const String _select = '*, product_variants(*)';

  @override
  Future<List<Product>> fetchFeatured() async {
    final rows = await _client
        .from(_table)
        .select(_select)
        .eq('is_active', true)
        .eq('is_featured', true)
        .order('created_at', ascending: false);
    return ProductMapper.products(rows);
  }

  @override
  Future<List<Product>> fetchNewArrivals() async {
    final rows = await _client
        .from(_table)
        .select(_select)
        .eq('is_active', true)
        .eq('is_new', true)
        .order('created_at', ascending: false);
    return ProductMapper.products(rows);
  }

  @override
  Future<List<Product>> fetchDiscounted() async {
    // Muammo: `!inner` + embedded filter birgalikda mahsulot variantlarini
    // kesib tashlaydi — faqat chegirmali variantlar qoladi, chegirmasiz
    // variantlar yo'qoladi. Shuning uchun ikki bosqichli yondashuv:
    //
    // 1-bosqich: chegirmali varianti bor mahsulot ID'larini olamiz.
    //    `product_variants!inner` faqat mahsulotlarni filtrlash uchun,
    //    lekin `select` da faqat `id` so'raymiz — variantlar bu yerda shart emas.
    // 2-bosqich: shu ID'lar bo'yicha mahsulotlarni TO'LIQ variantlar bilan
    //    yuklаymiz (`product_variants(*)` — hech qanday filter yo'q).
    //
    // Natija: chegirmali varianti bor mahsulotlar, barcha variantlari bilan.

    // 1-bosqich: ID'lar
    final idRows = await _client
        .from(_table)
        .select('id, product_variants!inner(discount_price_tiyin)')
        .eq('is_active', true)
        .not('product_variants.discount_price_tiyin', 'is', null);

    if (idRows.isEmpty) return const [];

    final ids = idRows
        .whereType<Map<String, dynamic>>()
        .map((r) => r['id'] as String)
        .toList();

    // 2-bosqich: to'liq ma'lumot (barcha variantlar bilan)
    final rows = await _client
        .from(_table)
        .select(_select)
        .inFilter('id', ids)
        .order('created_at', ascending: false);

    return ProductMapper.products(rows);
  }

  @override
  Future<Product?> fetchById(String id) async {
    final row = await _client
        .from(_table)
        .select(_select)
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;
    return ProductMapper.product(row);
  }

  @override
  Future<List<Product>> fetchByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    // Bitta so'rov — `inFilter` PostgREST `in` operatoriga aylanadi.
    // Topilmagan ID'lar natijadan tashlab yuboriladi (xato emas).
    final rows = await _client
        .from(_table)
        .select(_select)
        .inFilter('id', ids)
        .eq('is_active', true);
    return ProductMapper.products(rows);
  }

  @override
  Future<({List<Product> items, bool hasMore})> fetchByCategory({
    required String categoryId,
    required int page,
    required int pageSize,
  }) async {
    // 1-indeksli sahifa → range offset.
    final safePage = page < 1 ? 1 : page;
    final from = (safePage - 1) * pageSize;
    // hasMore aniqlash uchun bitta ortiqcha element so'raymiz.
    final to = from + pageSize;

    final rows = await _client
        .from(_table)
        .select(_select)
        .eq('is_active', true)
        .eq('category_id', categoryId)
        .order('created_at', ascending: false)
        .range(from, to);

    final mapped = ProductMapper.products(rows);
    final hasMore = mapped.length > pageSize;
    final items = hasMore ? mapped.sublist(0, pageSize) : mapped;
    return (items: items, hasMore: hasMore);
  }

  @override
  Future<List<Product>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    // uz/ru nomlari bo'yicha case-insensitive qidiruv.
    final rows = await _client
        .from(_table)
        .select(_select)
        .eq('is_active', true)
        .or('name_uz.ilike.%$q%,name_ru.ilike.%$q%')
        .order('created_at', ascending: false);
    return ProductMapper.products(rows);
  }
}
