import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/models/localized_text.dart';
import 'package:sera/features/product/data/models/product.dart';
import 'package:sera/features/product/domain/repositories/product_repository.dart';
import 'package:sera/features/product/presentation/cubit/product_cubit.dart';

/// Spy fake — so'ralgan `page` larni yozib boradi va belgilangan
/// sahifalarda xato qaytaradi (pagination failure simulyatsiyasi).
class _SpyProductRepository implements ProductRepository {
  _SpyProductRepository({this.failOnPages = const {}});

  final Set<int> failOnPages;
  final List<int> requestedPages = [];

  @override
  Future<({List<Product> items, bool hasMore})> getByCategory({
    required String categoryId,
    required int page,
    int pageSize = 20,
  }) async {
    requestedPages.add(page);
    if (failOnPages.contains(page)) {
      throw Exception('page $page failed');
    }
    // Har sahifa 1 ta mahsulot qaytaradi; 3-sahifada hasMore=false.
    return (items: [_product('p$page')], hasMore: page < 3);
  }

  @override
  Future<List<Product>> getFeatured() async => const [];

  @override
  Future<List<Product>> getNewArrivals() async => const [];

  @override
  Future<List<Product>> getDiscounted() async => const [];

  @override
  Future<Product> getById(String id) => throw UnimplementedError();

  @override
  Future<List<Product>> search(String query) async => const [];

  @override
  Future<List<Product>> getByIds(List<String> ids) async => const [];
}

Product _product(String id) => Product(
  id: id,
  name: LocalizedText(uz: id, ru: id),
  description: const LocalizedText(uz: '', ru: ''),
  shortDescription: const LocalizedText(uz: '', ru: ''),
  categoryId: 'cat1',
  images: const [],
  variants: const [],
  ingredients: const [],
  skinTypes: const [],
  rating: 0,
  reviewCount: 0,
  isNew: false,
  isFeatured: false,
  isActive: true,
);

void main() {
  group('ProductCubit.loadMore — L2 pagination', () {
    test(
      'pagination muvaffaqiyat: ro\'yxat birlashadi, hasMore yangilanadi',
      () async {
        final repo = _SpyProductRepository();
        final cubit = ProductCubit(repo);

        await cubit.loadCategoryProducts('cat1'); // page 1 → [p1], hasMore true
        await cubit.loadMore('cat1'); // page 2 → [p1, p2], hasMore true

        final s = cubit.state as ProductsLoaded;
        expect(s.products.map((e) => e.id), ['p1', 'p2']);
        expect(s.hasMore, isTrue);
        expect(repo.requestedPages, [1, 2]);
        await cubit.close();
      },
    );

    test(
      'pagination xatosi: joriy ro\'yxat saqlanadi, error miltillamaydi',
      () async {
        final repo = _SpyProductRepository(failOnPages: {2});
        final cubit = ProductCubit(repo);

        await cubit.loadCategoryProducts('cat1'); // page 1 → [p1]

        final emitted = <ProductState>[];
        final sub = cubit.stream.listen(emitted.add);

        await cubit.loadMore('cat1'); // page 2 → xato

        // Xatodan keyin state hali ProductsLoaded([p1]) — o'zgarmagan.
        final s = cubit.state as ProductsLoaded;
        expect(s.products.map((e) => e.id), ['p1']);
        // Hech qanday ProductError emit qilinmagan (miltillash yo'q).
        expect(emitted.whereType<ProductError>(), isEmpty);

        await sub.cancel();
        await cubit.close();
      },
    );

    test(
      'xatodan keyin sahifa o\'tkazib yuborilmaydi (off-by-one yo\'q)',
      () async {
        // page 2 birinchi urinishda xato; keyin retry page 2 ni qayta so'rashi shart.
        final repo = _SpyProductRepository(failOnPages: {2});
        final cubit = ProductCubit(repo);

        await cubit.loadCategoryProducts('cat1'); // page 1
        await cubit.loadMore('cat1'); // page 2 → xato (saqlanmaydi)

        // failOnPages endi bo'sh emas, lekin biz yangi repo bilan retry'ni
        // tekshira olmaymiz — shuning uchun so'ralgan sahifalar ketma-ketligini
        // tekshiramiz: 1, 2 (xato). Keyingi loadMore yana 2 ni so'rashi kerak.
        await cubit.loadMore('cat1'); // retry → yana page 2 so'raladi

        // requestedPages: [1, 2(fail), 2(retry)] — 3 ga sakramaydi.
        expect(repo.requestedPages, [1, 2, 2]);
        await cubit.close();
      },
    );

    test('hasMore=false bo\'lsa loadMore no-op', () async {
      final repo = _SpyProductRepository();
      final cubit = ProductCubit(repo);

      await cubit.loadCategoryProducts('cat1'); // page 1, hasMore true
      await cubit.loadMore('cat1'); // page 2, hasMore true
      await cubit.loadMore('cat1'); // page 3, hasMore false

      final requestedBefore = List<int>.of(repo.requestedPages);
      await cubit.loadMore('cat1'); // no-op (hasMore false)

      expect(repo.requestedPages, requestedBefore); // qo'shimcha so'rov yo'q
      final s = cubit.state as ProductsLoaded;
      expect(s.hasMore, isFalse);
      await cubit.close();
    });
  });
}
