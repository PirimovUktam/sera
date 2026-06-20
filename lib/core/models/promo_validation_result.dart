/// Promo validatsiya natijasi — `validate_promo` RPC dan keladi.
///
/// Sealed class — har holat uchun exhaustive pattern matching.
/// Foydalanuvchiga ko'rsatiladigan xabar `PromoInvalidReason` asosida UI'da
/// tanlanadi (lokalizatsiya qoidasiga ko'ra).
sealed class PromoValidationResult {
  const PromoValidationResult();
}

/// Promo yaroqli va chegirma hisoblangan.
final class PromoValid extends PromoValidationResult {
  const PromoValid({
    required this.promoId,
    required this.code,
    required this.discountType,
    required this.discountValueTiyin,
    required this.discountTiyin,
    required this.minOrderTiyin,
    this.maxDiscountTiyin,
    this.expiresAt,
  });

  final String promoId;
  final String code;
  final String discountType; // 'percentage' | 'fixed'
  final int discountValueTiyin; // foiz (0-100) yoki tiyin
  final int discountTiyin; // hisoblangan chegirma (tiyin)
  final int minOrderTiyin;
  final int? maxDiscountTiyin;
  final String? expiresAt;

  /// PromoCode entity ga aylantirish — CartCubit `_recalc` uchun.
  /// Mavjud PromoCode entity bilan mos — field nomlar o'zgarmaydi.
  Map<String, dynamic> toPromoCodeJson() => {
    'id': promoId,
    'code': code,
    'discountType': discountType,
    'discountValueTiyin': discountValueTiyin,
    'minOrderTiyin': minOrderTiyin,
    'maxUses': 0,
    'usedCount': 0,
    'isActive': true,
    'expiresAt': expiresAt,
  };
}

/// Promo yaroqsiz — sababi `reason` da.
final class PromoInvalid extends PromoValidationResult {
  const PromoInvalid(this.reason, {this.minOrderTiyin});

  final PromoInvalidReason reason;

  /// Faqat `minOrderNotReached` uchun to'ldiriladi.
  final int? minOrderTiyin;
}

/// Tarmoq xatosi yoki Supabase unavailable.
final class PromoNetworkError extends PromoValidationResult {
  const PromoNetworkError(this.message);

  final String message;
}

/// Promo yaroqsizlik sabablari.
enum PromoInvalidReason {
  /// Bunday kod mavjud emas.
  notFound,

  /// Kod nofaol (admin tomonidan o'chirilgan).
  disabled,

  /// Kod hali kuchga kirmagan (starts_at kelmagan).
  notStarted,

  /// Muddati o'tgan (expires_at o'tgan).
  expired,

  /// Foydalanish limiti tugagan.
  usageLimitReached,

  /// Minimal buyurtma summasi yetarli emas.
  /// [PromoInvalid.minOrderTiyin] da minimum summa.
  minOrderNotReached,
}
