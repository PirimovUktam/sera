import 'package:flutter_test/flutter_test.dart';
import 'package:sera/features/product/data/datasources/product_mapper.dart';

/// Phase 1 — `ProductMapper` (Supabase qatori → domain Product) sof testi.
/// Supabase SDK'siz, soxta Map'lar bilan ishlaydi.
void main() {
  Map<String, dynamic> baseRow() => {
    'id': 'p1',
    'name_uz': 'Krem',
    'name_ru': 'Крем',
    'description_uz': 'Tavsif',
    'description_ru': 'Описание',
    'short_description_uz': 'Qisqa',
    'short_description_ru': 'Кратко',
    'category_id': 'c1',
    'subcategory_id': null,
    'images': ['https://example.com/a.jpg'],
    'ingredients': [
      {'uz': 'Suv', 'ru': 'Вода'},
    ],
    'skin_types': [
      {'uz': 'Quruq', 'ru': 'Сухая'},
    ],
    'rating': 4.5,
    'review_count': 10,
    'is_new': true,
    'is_featured': false,
    'is_active': true,
    'product_variants': [
      {
        'id': 'v50',
        'volume_ml': 50,
        'price_tiyin': 13500000,
        'discount_price_tiyin': null,
        'stock': 5,
      },
      {
        'id': 'v30',
        'volume_ml': 30,
        'price_tiyin': 8900000,
        'discount_price_tiyin': 7900000,
        'stock': 8,
      },
    ],
  };

  group('ProductMapper.product', () {
    test('asosiy maydonlarni va lokalizatsiyani to\'g\'ri map qiladi', () {
      final p = ProductMapper.product(baseRow());

      expect(p.id, 'p1');
      expect(p.name.uz, 'Krem');
      expect(p.name.ru, 'Крем');
      expect(p.categoryId, 'c1');
      expect(p.subcategoryId, isNull);
      expect(p.images, ['https://example.com/a.jpg']);
      expect(p.ingredients.single.uz, 'Suv');
      expect(p.skinTypes.single.ru, 'Сухая');
      expect(p.rating, 4.5);
      expect(p.reviewCount, 10);
      expect(p.isNew, isTrue);
      expect(p.isFeatured, isFalse);
      expect(p.isActive, isTrue);
    });

    test('variantlar volume_ml bo\'yicha o\'sish tartibida saralanadi', () {
      final p = ProductMapper.product(baseRow());
      expect(p.variants.map((v) => v.volumeMl), [30, 50]);
    });

    test(
      'narxlar TIYINDA int sifatida saqlanadi, chegirma null bo\'lishi mumkin',
      () {
        final p = ProductMapper.product(baseRow());
        final v30 = p.variants.firstWhere((v) => v.volumeMl == 30);
        final v50 = p.variants.firstWhere((v) => v.volumeMl == 50);

        expect(v30.priceTiyin, 8900000);
        expect(v30.discountPriceTiyin, 7900000);
        expect(v50.priceTiyin, 13500000);
        expect(v50.discountPriceTiyin, isNull);
      },
    );

    test('numeric/string rating tolerant parse qilinadi', () {
      final row = baseRow()..['rating'] = '3.8';
      final p = ProductMapper.product(row);
      expect(p.rating, 3.8);
    });

    test('variantlar yo\'q bo\'lsa bo\'sh ro\'yxat, crash yo\'q', () {
      final row = baseRow()..remove('product_variants');
      final p = ProductMapper.product(row);
      expect(p.variants, isEmpty);
    });

    test('null jsonb massivlar bo\'sh ro\'yxatga tushadi', () {
      final row = baseRow()
        ..['images'] = null
        ..['ingredients'] = null
        ..['skin_types'] = null;
      final p = ProductMapper.product(row);
      expect(p.images, isEmpty);
      expect(p.ingredients, isEmpty);
      expect(p.skinTypes, isEmpty);
    });
  });

  group('ProductMapper.products', () {
    test('qatorlar ro\'yxatini Product ro\'yxatiga aylantiradi', () {
      final list = ProductMapper.products([
        baseRow(),
        baseRow()..['id'] = 'p2',
      ]);
      expect(list.map((p) => p.id), ['p1', 'p2']);
    });
  });
}
