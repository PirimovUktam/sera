import '../../../../core/models/localized_text.dart';
import '../models/product.dart';
import '../models/product_variant.dart';

/// Supabase `products` (+ embedded `product_variants`) qatorlarini domain
/// `Product` / `ProductVariant` modellariga aylantiruvchi sof mapper.
///
/// Sof Dart — Supabase SDK'ga bog'liq emas, shuning uchun unit testlarda
/// soxta Map'lar bilan to'liq sinaladi.
///
/// DB ustunlari `snake_case`, domain modellar `camelCase` — mapping shu yerda
/// markazlashtirilgan. Narxlar TIYINDA (int) saqlanadi.
class ProductMapper {
  const ProductMapper._();

  /// Bitta `products` qatorini (embedded `product_variants` bilan) `Product`
  /// ga aylantiradi. Variantlar `sort_order` keyin `volume_ml` bo'yicha
  /// tartiblanadi (PostgREST embedded tartibni kafolatlamaydi).
  static Product product(Map<String, dynamic> row) {
    final variantsRaw =
        (row['product_variants'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .toList();

    final variants = variantsRaw.map(variant).toList()
      ..sort((a, b) => a.volumeMl.compareTo(b.volumeMl));

    return Product(
      id: row['id'] as String,
      name: _localized(row, 'name'),
      description: _localized(row, 'description'),
      shortDescription: _localized(row, 'short_description'),
      categoryId: row['category_id'] as String,
      subcategoryId: row['subcategory_id'] as String?,
      images: _stringList(row['images']),
      variants: variants,
      ingredients: _localizedList(row['ingredients']),
      skinTypes: _localizedList(row['skin_types']),
      rating: _toDouble(row['rating']),
      reviewCount: _toInt(row['review_count']),
      isNew: _toBool(row['is_new']),
      isFeatured: _toBool(row['is_featured']),
      isActive: _toBool(row['is_active']),
    );
  }

  /// `product_variants` qatorini `ProductVariant` ga aylantiradi.
  static ProductVariant variant(Map<String, dynamic> row) {
    return ProductVariant(
      id: row['id'] as String,
      volumeMl: _toInt(row['volume_ml']),
      priceTiyin: _toInt(row['price_tiyin']),
      discountPriceTiyin: row['discount_price_tiyin'] == null
          ? null
          : _toInt(row['discount_price_tiyin']),
      stock: _toInt(row['stock']),
    );
  }

  /// Qatorlar ro'yxatini `Product` ro'yxatiga aylantiradi.
  static List<Product> products(List<dynamic> rows) => rows
      .whereType<Map<String, dynamic>>()
      .map(product)
      .toList(growable: false);

  // ---- helpers ----

  /// `<field>_uz` / `<field>_ru` ustunlaridan `LocalizedText` quradi.
  static LocalizedText _localized(Map<String, dynamic> row, String field) {
    return LocalizedText(
      uz: (row['${field}_uz'] as String?) ?? '',
      ru: (row['${field}_ru'] as String?) ?? '',
    );
  }

  /// jsonb `["a","b"]` → `List<String>`.
  static List<String> _stringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().toList(growable: false);
  }

  /// jsonb `[{"uz":..,"ru":..}]` → `List<LocalizedText>`.
  static List<LocalizedText> _localizedList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (m) => LocalizedText(
            uz: (m['uz'] as String?) ?? '',
            ru: (m['ru'] as String?) ?? '',
          ),
        )
        .toList(growable: false);
  }

  /// `num` / `int` / `String` ni tolerant tarzda `int` ga (TIYIN/butun son).
  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  /// `numeric` (rating) `num` yoki `String` bo'lib kelishi mumkin.
  static double _toDouble(dynamic v) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }

  static bool _toBool(dynamic v) {
    if (v is bool) return v;
    if (v is String) return v.toLowerCase() == 'true';
    return false;
  }
}
