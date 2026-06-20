import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/models/localized_text.dart';

part 'banner.freezed.dart';
part 'banner.g.dart';

/// Marketing banner.
/// Eslatma: bu klass nomi `flutter/material.dart` dagi `Banner` widget bilan
/// to'qnashishi mumkin. UI qatlamida import qilinganda
/// `import 'package:flutter/material.dart' hide Banner;` ishlatish kerak,
/// yoki `as appBanner` prefix bilan import qilish kerak.
@freezed
abstract class Banner with _$Banner {
  const factory Banner({
    required String id,
    required LocalizedText title,
    required LocalizedText subtitle,
    required String imageUrl,
    required List<String> gradientColors,
    required String linkType,
    String? linkId,
    String? linkUrl,
    required bool isActive,
    required int sortOrder,
    String? startDate,
    String? endDate,
  }) = _Banner;

  factory Banner.fromJson(Map<String, dynamic> json) => _$BannerFromJson(json);
}
