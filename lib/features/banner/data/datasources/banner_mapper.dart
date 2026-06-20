import '../../../../core/models/localized_text.dart';
import '../models/banner.dart' as app;

/// Supabase `banners` qatorini domain `Banner` modeliga aylantiruvchi sof mapper.
///
/// Sof Dart — Supabase SDK'ga bog'liq emas, unit testlarda soxta Map'lar
/// bilan to'liq sinaladi.
///
/// DB ustunlari `snake_case`, domain model `camelCase` — mapping shu yerda
/// markazlashtirilgan.
class BannerMapper {
  const BannerMapper._();

  /// Bitta `banners` qatorini domain `Banner` ga aylantiradi.
  static app.Banner banner(Map<String, dynamic> row) {
    return app.Banner(
      id: row['id'] as String,
      title: LocalizedText(
        uz: (row['title_uz'] as String?) ?? '',
        ru: (row['title_ru'] as String?) ?? '',
      ),
      subtitle: LocalizedText(
        uz: (row['subtitle_uz'] as String?) ?? '',
        ru: (row['subtitle_ru'] as String?) ?? '',
      ),
      imageUrl: (row['image_url'] as String?) ?? '',
      gradientColors: _stringList(row['gradient_colors']),
      linkType: (row['link_type'] as String?) ?? 'none',
      linkId: row['link_id'] as String?,
      linkUrl: row['link_url'] as String?,
      isActive: (row['is_active'] as bool?) ?? false,
      sortOrder: _toInt(row['sort_order']),
      startDate: row['start_date'] as String?,
      endDate: row['end_date'] as String?,
    );
  }

  /// Qatorlar ro'yxatini `Banner` ro'yxatiga aylantiradi.
  static List<app.Banner> banners(List<dynamic> rows) => rows
      .whereType<Map<String, dynamic>>()
      .map(banner)
      .toList(growable: false);

  // ---- helpers ----

  /// jsonb `["#hex", ...]` → `List<String>`.
  static List<String> _stringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().toList(growable: false);
  }

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}
