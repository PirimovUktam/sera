import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/models/promo_validation_result.dart';
import '../../domain/repositories/promo_repository.dart';

/// `PromoRepository` ning Supabase implementatsiyasi.
///
/// `validate_promo` RPC typed composite qaytaradi.
/// Mapper RPC natijasini [PromoValidationResult] ga aylantiradi.
class SupabasePromoRepository implements PromoRepository {
  SupabasePromoRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<PromoValidationResult> validatePromo(
    String code, {
    required int subtotalTiyin,
  }) async {
    try {
      final result = await _client.rpc<dynamic>(
        'validate_promo',
        params: {'p_code': code.trim(), 'p_subtotal_tiyin': subtotalTiyin},
      );

      return _mapResult(result);
    } on PostgrestException catch (e) {
      return PromoNetworkError(e.message);
    } catch (e) {
      return const PromoNetworkError(
        "Tarmoq xatosi. Internetni tekshirib, qayta urinib ko'ring.",
      );
    }
  }

  /// RPC composite type → [PromoValidationResult].
  ///
  /// Supabase typed composite quyidagi formatda qaytaradi:
  /// `{ "is_valid": bool, "reason": text, ... }`
  PromoValidationResult _mapResult(dynamic raw) {
    if (raw is! Map<String, dynamic>) {
      return const PromoNetworkError('Noto\'g\'ri server javobi');
    }

    final isValid = raw['is_valid'] as bool? ?? false;

    if (!isValid) {
      final reason = raw['reason'] as String? ?? 'not_found';
      final invalidReason = _parseReason(reason);
      final minOrder = raw['min_order_tiyin'] as int?;
      return PromoInvalid(invalidReason, minOrderTiyin: minOrder);
    }

    return PromoValid(
      promoId: raw['promo_id'] as String,
      code: raw['code'] as String,
      discountType: raw['discount_type'] as String,
      discountValueTiyin: _toInt(raw['discount_value']),
      discountTiyin: _toInt(raw['discount_tiyin']),
      minOrderTiyin: _toInt(raw['min_order_tiyin']),
      maxDiscountTiyin: raw['max_discount_tiyin'] == null
          ? null
          : _toInt(raw['max_discount_tiyin']),
      expiresAt: raw['expires_at'] as String?,
    );
  }

  PromoInvalidReason _parseReason(String reason) {
    return switch (reason) {
      'not_found' => PromoInvalidReason.notFound,
      'disabled' => PromoInvalidReason.disabled,
      'not_started' => PromoInvalidReason.notStarted,
      'expired' => PromoInvalidReason.expired,
      'usage_limit_reached' => PromoInvalidReason.usageLimitReached,
      'min_order_not_reached' => PromoInvalidReason.minOrderNotReached,
      _ => PromoInvalidReason.notFound,
    };
  }

  int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}
