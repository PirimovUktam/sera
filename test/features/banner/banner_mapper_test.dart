import 'package:flutter_test/flutter_test.dart';
import 'package:sera/features/banner/data/datasources/banner_mapper.dart';

/// `BannerMapper` — Supabase `banners` qatori → domain `Banner` sof testi.
/// Supabase SDK'siz, soxta Map'lar bilan ishlaydi.
void main() {
  Map<String, dynamic> baseRow() => {
    'id': 'b1',
    'title_uz': 'Yangi kolleksiya',
    'title_ru': 'Новая коллекция',
    'subtitle_uz': 'Tabiiy parvarish',
    'subtitle_ru': 'Натуральный уход',
    'image_url': 'https://example.com/banner.jpg',
    'gradient_colors': ['#C9956B', '#A87850'],
    'link_type': 'category',
    'link_id': '11111111-1111-1111-1111-111111111101',
    'link_url': null,
    'is_active': true,
    'sort_order': 1,
    'start_date': null,
    'end_date': null,
  };

  group('BannerMapper.banner', () {
    test('asosiy maydonlarni to\'g\'ri map qiladi', () {
      final b = BannerMapper.banner(baseRow());

      expect(b.id, 'b1');
      expect(b.title.uz, 'Yangi kolleksiya');
      expect(b.title.ru, 'Новая коллекция');
      expect(b.subtitle.uz, 'Tabiiy parvarish');
      expect(b.imageUrl, 'https://example.com/banner.jpg');
      expect(b.linkType, 'category');
      expect(b.linkId, '11111111-1111-1111-1111-111111111101');
      expect(b.linkUrl, isNull);
      expect(b.isActive, isTrue);
      expect(b.sortOrder, 1);
      expect(b.startDate, isNull);
      expect(b.endDate, isNull);
    });

    test('gradient_colors jsonb → List<String>', () {
      final b = BannerMapper.banner(baseRow());
      expect(b.gradientColors, ['#C9956B', '#A87850']);
    });

    test('null gradient_colors → bo\'sh ro\'yxat, crash yo\'q', () {
      final row = baseRow()..['gradient_colors'] = null;
      final b = BannerMapper.banner(row);
      expect(b.gradientColors, isEmpty);
    });

    test('link_type default none bo\'lsa to\'g\'ri', () {
      final row = baseRow()..['link_type'] = null;
      final b = BannerMapper.banner(row);
      expect(b.linkType, 'none');
    });

    test('sort_order string sifatida kelsa tolerant parse', () {
      final row = baseRow()..['sort_order'] = '2';
      final b = BannerMapper.banner(row);
      expect(b.sortOrder, 2);
    });
  });

  group('BannerMapper.banners', () {
    test('qatorlar ro\'yxatini Banner ro\'yxatiga aylantiradi', () {
      final list = BannerMapper.banners([baseRow(), baseRow()..['id'] = 'b2']);
      expect(list.map((b) => b.id), ['b1', 'b2']);
    });

    test('bo\'sh ro\'yxat → bo\'sh natija', () {
      expect(BannerMapper.banners([]), isEmpty);
    });
  });
}
