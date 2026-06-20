import '../../../core/models/promo_code.dart';

/// Promokodning amal qilishini tekshiruvchi sof funksiya.
///
/// UI'ga bog'liq emas (`material.dart` import qilinmaydi) — faqat biznes
/// mantiq. Natija `bool`: promo berilgan subtotal va vaqtga nisbatan
/// qo'llanilishi mumkinmi.
///
/// Tekshiriladigan qoidalar:
/// - `isActive` — nofaol promo rad etiladi
/// - `expiresAt` — muddati o'tgan promo rad etiladi (ISO-8601; noto'g'ri yoki
///   null format "muddatsiz" deb qaraladi)
/// - `maxUses` / `usedCount` — limit tugagan promo rad etiladi
///   (`maxUses <= 0` — cheksiz deb qaraladi)
/// - `minOrderTiyin` — subtotal yetarli bo'lishi shart
class PromoValidator {
  const PromoValidator._();

  static bool isApplicable(
    PromoCode promo, {
    required int subtotalTiyin,
    DateTime? now,
  }) {
    if (!promo.isActive) return false;

    if (_isExpired(promo.expiresAt, now ?? DateTime.now())) return false;

    if (promo.maxUses > 0 && promo.usedCount >= promo.maxUses) return false;

    if (subtotalTiyin < promo.minOrderTiyin) return false;

    return true;
  }

  static bool _isExpired(String? expiresAt, DateTime now) {
    if (expiresAt == null || expiresAt.isEmpty) return false;
    final parsed = DateTime.tryParse(expiresAt);
    if (parsed == null) return false; // noto'g'ri format — muddatsiz deb olamiz
    return now.isAfter(parsed);
  }
}
