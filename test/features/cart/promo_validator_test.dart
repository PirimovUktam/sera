import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/models/promo_code.dart';
import 'package:sera/features/cart/domain/promo_validator.dart';

PromoCode _promo({
  String discountType = 'fixed',
  int discountValueTiyin = 500000,
  int minOrderTiyin = 0,
  int maxUses = 100,
  int usedCount = 0,
  bool isActive = true,
  String? expiresAt,
}) => PromoCode(
  id: 'p',
  code: 'CODE',
  discountType: discountType,
  discountValueTiyin: discountValueTiyin,
  minOrderTiyin: minOrderTiyin,
  maxUses: maxUses,
  usedCount: usedCount,
  isActive: isActive,
  expiresAt: expiresAt,
);

void main() {
  final now = DateTime.utc(2026, 1, 1);

  group('PromoValidator.isApplicable', () {
    test('to\'liq yaroqli promo → true', () {
      expect(
        PromoValidator.isApplicable(
          _promo(minOrderTiyin: 1000000),
          subtotalTiyin: 2000000,
          now: now,
        ),
        isTrue,
      );
    });

    test('nofaol promo (isActive=false) → false', () {
      expect(
        PromoValidator.isApplicable(
          _promo(isActive: false),
          subtotalTiyin: 2000000,
          now: now,
        ),
        isFalse,
      );
    });

    test('muddati o\'tgan promo → false', () {
      expect(
        PromoValidator.isApplicable(
          _promo(expiresAt: '2025-12-31T23:59:59Z'),
          subtotalTiyin: 2000000,
          now: now,
        ),
        isFalse,
      );
    });

    test('muddati hali o\'tmagan promo → true', () {
      expect(
        PromoValidator.isApplicable(
          _promo(expiresAt: '2026-06-01T00:00:00Z'),
          subtotalTiyin: 2000000,
          now: now,
        ),
        isTrue,
      );
    });

    test('null expiresAt → muddatsiz, true', () {
      expect(
        PromoValidator.isApplicable(
          _promo(expiresAt: null),
          subtotalTiyin: 2000000,
          now: now,
        ),
        isTrue,
      );
    });

    test('noto\'g\'ri formatdagi expiresAt → muddatsiz deb olinadi, true', () {
      expect(
        PromoValidator.isApplicable(
          _promo(expiresAt: 'not-a-date'),
          subtotalTiyin: 2000000,
          now: now,
        ),
        isTrue,
      );
    });

    test('limit tugagan promo (usedCount >= maxUses) → false', () {
      expect(
        PromoValidator.isApplicable(
          _promo(maxUses: 10, usedCount: 10),
          subtotalTiyin: 2000000,
          now: now,
        ),
        isFalse,
      );
    });

    test('maxUses <= 0 → cheksiz, true', () {
      expect(
        PromoValidator.isApplicable(
          _promo(maxUses: 0, usedCount: 9999),
          subtotalTiyin: 2000000,
          now: now,
        ),
        isTrue,
      );
    });

    test('minimal buyurtma yetmasa → false', () {
      expect(
        PromoValidator.isApplicable(
          _promo(minOrderTiyin: 5000000),
          subtotalTiyin: 1000000,
          now: now,
        ),
        isFalse,
      );
    });

    test('minimal buyurtma aynan teng → true', () {
      expect(
        PromoValidator.isApplicable(
          _promo(minOrderTiyin: 1000000),
          subtotalTiyin: 1000000,
          now: now,
        ),
        isTrue,
      );
    });
  });
}
