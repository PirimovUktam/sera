import '../../../../core/models/promo_validation_result.dart';
import '../../domain/repositories/promo_repository.dart';

/// Supabase konfiguratsiya qilinmaganda ishlatiladigan xavfsiz stub.
///
/// Har doim [PromoNetworkError] qaytaradi — promo funksiya konfiguratsiyasiz
/// ishlamasligi aniq ko'rinadi (silent failure emas).
class StubPromoRepository implements PromoRepository {
  @override
  Future<PromoValidationResult> validatePromo(
    String code, {
    required int subtotalTiyin,
  }) async {
    return const PromoNetworkError('Supabase konfiguratsiya qilinmagan');
  }
}
