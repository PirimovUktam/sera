import '../../../../core/models/category.dart';
import '../../../../core/models/localized_text.dart';

/// Supabase `categories` qatorini domain `Category` modeliga aylantiruvchi
/// sof mapper.
///
/// Sof Dart — Supabase SDK'ga bog'liq emas, unit testlarda soxta Map'lar
/// bilan to'liq sinaladi.
///
/// DB ustunlari `snake_case`, domain model `camelCase` — mapping shu yerda
/// markazlashtirilgan.
class CategoryMapper {
  const CategoryMapper._();

  /// Bitta `categories` qatorini domain `Category` ga aylantiradi.
  static Category category(Map<String, dynamic> row) {
    return Category(
      id: row['id'] as String,
      name: LocalizedText(
        uz: (row['name_uz'] as String?) ?? '',
        ru: (row['name_ru'] as String?) ?? '',
      ),
      icon: (row['icon'] as String?) ?? '',
      color: (row['color'] as String?) ?? '#C9956B',
      parentId: row['parent_id'] as String?,
      sortOrder: _toInt(row['sort_order']),
      isActive: (row['is_active'] as bool?) ?? false,
    );
  }

  /// Qatorlar ro'yxatini `Category` ro'yxatiga aylantiradi.
  static List<Category> categories(List<dynamic> rows) => rows
      .whereType<Map<String, dynamic>>()
      .map(category)
      .toList(growable: false);

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}
