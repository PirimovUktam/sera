import '../../../../core/models/promo_validation_result.dart';

/// Promo kodlarni boshqaruvchi repository.
///
/// `CartRepository` dan ajratilgan — promo validatsiya remote (Supabase),
/// savat lokal (Hive). Ikki har xil ma'lumot manbai birlashtirilmaydi.
abstract class PromoRepository {
  /// Promo kodni server tomonda tekshiradi.
  ///
  /// [code] — foydalanuvchi kiritgan kod (case-insensitive).
  /// [subtotalTiyin] — joriy savat subtotali (delivery va discount'siz).
  ///
  /// Qaytaradi:
  ///   [PromoValid] — kod yaroqli, [discountTiyin] hisoblangan.
  ///   [PromoInvalid] — kod yaroqsiz, sababi [reason]'da.
  ///   [PromoNetworkError] — tarmoq xatosi.
  Future<PromoValidationResult> validatePromo(
    String code, {
    required int subtotalTiyin,
  });
}
