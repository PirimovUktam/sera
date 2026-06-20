import 'package:flutter_test/flutter_test.dart';
import 'package:sera/features/home/data/datasources/category_mapper.dart';

/// `CategoryMapper` — Supabase `categories` qatori → domain `Category` sof testi.
void main() {
  Map<String, dynamic> baseRow() => {
    'id': 'c1',
    'name_uz': 'Yuz kremlari',
    'name_ru': 'Кремы для лица',
    'icon': 'spa',
    'color': '#C9956B',
    'parent_id': null,
    'sort_order': 1,
    'is_active': true,
  };

  group('CategoryMapper.category', () {
    test('asosiy maydonlarni to\'g\'ri map qiladi', () {
      final c = CategoryMapper.category(baseRow());

      expect(c.id, 'c1');
      expect(c.name.uz, 'Yuz kremlari');
      expect(c.name.ru, 'Кремы для лица');
      expect(c.icon, 'spa');
      expect(c.color, '#C9956B');
      expect(c.parentId, isNull);
      expect(c.sortOrder, 1);
      expect(c.isActive, isTrue);
    });

    test('parent_id null bo\'lsa null qaytaradi', () {
      final c = CategoryMapper.category(baseRow());
      expect(c.parentId, isNull);
    });

    test('parent_id bor bo\'lsa to\'g\'ri map qilinadi', () {
      final row = baseRow()..['parent_id'] = 'p1';
      final c = CategoryMapper.category(row);
      expect(c.parentId, 'p1');
    });

    test('sort_order string sifatida kelsa tolerant parse', () {
      final row = baseRow()..['sort_order'] = '3';
      final c = CategoryMapper.category(row);
      expect(c.sortOrder, 3);
    });

    test('is_active false bo\'lsa false qaytaradi', () {
      final row = baseRow()..['is_active'] = false;
      final c = CategoryMapper.category(row);
      expect(c.isActive, isFalse);
    });
  });

  group('CategoryMapper.categories', () {
    test('qatorlar ro\'yxatini Category ro\'yxatiga aylantiradi', () {
      final list = CategoryMapper.categories([
        baseRow(),
        baseRow()..['id'] = 'c2',
      ]);
      expect(list.map((c) => c.id), ['c1', 'c2']);
    });

    test('bo\'sh ro\'yxat → bo\'sh natija', () {
      expect(CategoryMapper.categories([]), isEmpty);
    });
  });
}
