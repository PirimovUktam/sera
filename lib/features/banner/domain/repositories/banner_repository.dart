import '../../data/models/banner.dart';

/// Banner repository interfeysi.
abstract class BannerRepository {
  // ---- Foydalanuvchi (read) ----
  Future<List<Banner>> getActiveBanners();

  // ---- Admin (write) ----

  /// Barcha bannerlarni (aktiv va nofaol) yuklaydi — admin uchun.
  Future<List<Banner>> getAllBanners();

  /// Yangi banner yaratadi. UUID server tomonida generatsiya qilinadi.
  Future<Banner> createBanner(BannerInput input);

  /// Mavjud bannerni yangilaydi. `id` berilishi shart.
  Future<Banner> updateBanner(String id, BannerInput input);

  /// Bannerni o'chiradi.
  Future<void> deleteBanner(String id);
}

/// Admin CRUD uchun banner kirish (input) modeli.
/// `Banner` dan farqi — `id` yo'q (yangi yaratishda server beradi).
class BannerInput {
  const BannerInput({
    required this.titleUz,
    required this.titleRu,
    required this.subtitleUz,
    required this.subtitleRu,
    required this.imageUrl,
    required this.gradientColors,
    required this.linkType,
    this.linkId,
    this.linkUrl,
    required this.isActive,
    required this.sortOrder,
    this.startDate,
    this.endDate,
  });

  final String titleUz;
  final String titleRu;
  final String subtitleUz;
  final String subtitleRu;
  final String imageUrl;
  final List<String> gradientColors;
  final String linkType;
  final String? linkId;
  final String? linkUrl;
  final bool isActive;
  final int sortOrder;
  final String? startDate;
  final String? endDate;

  Map<String, dynamic> toRow() => {
    'title_uz': titleUz,
    'title_ru': titleRu,
    'subtitle_uz': subtitleUz,
    'subtitle_ru': subtitleRu,
    'image_url': imageUrl,
    'gradient_colors': gradientColors,
    'link_type': linkType,
    'link_id': linkId,
    'link_url': linkUrl,
    'is_active': isActive,
    'sort_order': sortOrder,
    'start_date': startDate,
    'end_date': endDate,
  };
}
