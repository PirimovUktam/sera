import 'package:freezed_annotation/freezed_annotation.dart';

part 'promo_code.freezed.dart';
part 'promo_code.g.dart';

/// Promokod.
/// discountType: "percentage" yoki "fixed".
/// "percentage" bo'lsa — `discountValueTiyin` foiz emas, balki maksimal
/// chegirma summasi (TIYINDA) sifatida ham ishlatilishi mumkin
/// (formula bizness mantiqida hal qilinadi).
@freezed
abstract class PromoCode with _$PromoCode {
  const factory PromoCode({
    required String id,
    required String code,
    required String discountType,
    required int discountValueTiyin,
    required int minOrderTiyin,
    required int maxUses,
    required int usedCount,
    required bool isActive,
    String? expiresAt,
    // Additive: percentage promo uchun maksimal chegirma chegarasi (TIYINDA).
    // null = cheksiz. Server `max_discount_tiyin` bilan mos.
    int? maxDiscountTiyin,
  }) = _PromoCode;

  factory PromoCode.fromJson(Map<String, dynamic> json) =>
      _$PromoCodeFromJson(json);
}
