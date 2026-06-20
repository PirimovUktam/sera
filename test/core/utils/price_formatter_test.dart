import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/utils/formatters.dart';

void main() {
  group('PriceFormatter.format', () {
    test('0 tiyin → "0 so\'m"', () {
      expect(PriceFormatter.format(0), "0 so'm");
    });

    test('99 tiyin (1 so\'mdan kam) butun bo\'linish bilan 0 so\'m', () {
      // ~/ butun bo'linish; tiyin qoldig'i tashlanadi.
      expect(PriceFormatter.format(99), "0 so'm");
    });

    test('100 tiyin → "1 so\'m"', () {
      expect(PriceFormatter.format(100), "1 so'm");
    });

    test('8 900 000 tiyin → "89 000 so\'m"', () {
      expect(PriceFormatter.format(8900000), "89 000 so'm");
    });

    test('katta qiymat: 12 345 678 900 tiyin → "123 456 789 so\'m"', () {
      expect(PriceFormatter.format(12345678900), "123 456 789 so'm");
    });

    test(
      'aynan 1 000 tiyin → "10 so\'m" (uch raqamdan kam, ajratgich yo\'q)',
      () {
        expect(PriceFormatter.format(1000), "10 so'm");
      },
    );

    test('100 000 tiyin → "1 000 so\'m" (bir ajratgich)', () {
      expect(PriceFormatter.format(100000), "1 000 so'm");
    });
  });

  group('PriceFormatter.toTiyin', () {
    test('89 000 so\'m → 8 900 000 tiyin', () {
      expect(PriceFormatter.toTiyin(89000), 8900000);
    });

    test('0 so\'m → 0 tiyin', () {
      expect(PriceFormatter.toTiyin(0), 0);
    });
  });

  group('PriceFormatter.calculateDiscount', () {
    test('10 000 000 tiyin dan 15% chegirma = 1 500 000 tiyin', () {
      expect(PriceFormatter.calculateDiscount(10000000, 15), 1500000);
    });

    test('0 dan har qanday foiz = 0', () {
      expect(PriceFormatter.calculateDiscount(0, 50), 0);
    });

    test('100 dan 0% = 0', () {
      expect(PriceFormatter.calculateDiscount(100, 0), 0);
    });
  });
}
