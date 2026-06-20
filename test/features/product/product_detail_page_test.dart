import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/localization/locale_cubit.dart';
import 'package:sera/core/localization/locale_store.dart';
import 'package:sera/core/models/cart_item.dart';
import 'package:sera/core/models/localized_text.dart';
import 'package:sera/core/models/promo_code.dart';
import 'package:sera/core/models/promo_validation_result.dart';
import 'package:sera/features/cart/domain/repositories/cart_repository.dart';
import 'package:sera/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:sera/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:sera/features/product/data/models/product.dart';
import 'package:sera/features/product/data/models/product_variant.dart';
import 'package:sera/features/product/domain/repositories/product_repository.dart';
import 'package:sera/features/product/presentation/cubit/product_cubit.dart';
import 'package:sera/features/product/presentation/pages/product_detail_page.dart';
import 'package:sera/features/promo/domain/repositories/promo_repository.dart';
import 'package:sera/l10n/app_localizations.dart';

// ============================================================================
// Fake'lar
// ============================================================================

class _FakeLocaleStore implements LocaleStore {
  _FakeLocaleStore([this._lang = 'uz']);
  String _lang;

  @override
  String get language => _lang;

  @override
  Future<void> setLanguage(String code) async => _lang = code;
}

/// In-memory CartRepository — Hive'siz.
class _FakeCartRepository implements CartRepository {
  final List<CartItem> _items = [];
  int saveCallCount = 0;

  @override
  Future<List<CartItem>> getItems() async => List.unmodifiable(_items);

  @override
  Future<void> saveItems(List<CartItem> items) async {
    saveCallCount++;
    _items
      ..clear()
      ..addAll(items);
  }

  @override
  Future<void> clear() async => _items.clear();

  @override
  Future<PromoCode?> findPromoCode(String code) async => null;
}

class _StubPromoRepo implements PromoRepository {
  @override
  Future<PromoValidationResult> validatePromo(
    String code, {
    required int subtotalTiyin,
  }) async => const PromoInvalid(PromoInvalidReason.notFound);
}

/// ProductRepository — `getById` ni boshqarish mumkin.
class _FakeProductRepository implements ProductRepository {
  _FakeProductRepository({this.product, this.shouldFail = false});

  final Product? product;
  final bool shouldFail;

  @override
  Future<Product> getById(String id) async {
    if (shouldFail) throw Exception('Yuklab bo\'lmadi');
    if (product != null) return product!;
    throw Exception('Mahsulot topilmadi');
  }

  @override
  Future<List<Product>> getFeatured() async => const [];

  @override
  Future<List<Product>> getNewArrivals() async => const [];

  @override
  Future<List<Product>> getDiscounted() async => const [];

  @override
  Future<({List<Product> items, bool hasMore})> getByCategory({
    required String categoryId,
    required int page,
    int pageSize = 20,
  }) async => (items: <Product>[], hasMore: false);

  @override
  Future<List<Product>> search(String query) async => const [];

  @override
  Future<List<Product>> getByIds(List<String> ids) async => const [];
}

// ============================================================================
// Test yordamchilari
// ============================================================================

/// Standart test mahsuloti — ikki variant bilan.
Product makeProduct({String id = 'p1', List<ProductVariant>? variants}) {
  return Product(
    id: id,
    name: const LocalizedText(uz: 'Test Krem', ru: 'Тест Крем'),
    description: const LocalizedText(uz: 'Tavsif matni', ru: 'Описание'),
    shortDescription: const LocalizedText(uz: 'Qisqa', ru: 'Кратко'),
    categoryId: 'cat1',
    images: const [],
    variants:
        variants ??
        [
          const ProductVariant(
            id: 'v30',
            volumeMl: 30,
            priceTiyin: 8900000,
            stock: 10,
          ),
          const ProductVariant(
            id: 'v50',
            volumeMl: 50,
            priceTiyin: 13500000,
            stock: 5,
          ),
        ],
    ingredients: const [],
    skinTypes: const [],
    rating: 4.5,
    reviewCount: 10,
    isNew: false,
    isFeatured: true,
    isActive: true,
  );
}

/// `ProductDetailPage` ni kerakli provider'lar bilan o'rab qaytaradi.
/// `ProductDetailPage` o'zi `Scaffold` qaytaradi — uni `MaterialApp.home`
/// sifatida beramiz. Test o'lchamini `setUp` da oshiramiz.
Widget buildDetailPage({
  required ProductCubit productCubit,
  required CartCubit cartCubit,
  String id = 'p1',
  String lang = 'uz',
}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<ProductCubit>.value(value: productCubit),
      BlocProvider<CartCubit>.value(value: cartCubit),
      BlocProvider<FavoritesCubit>(create: (_) => FavoritesCubit.forTest()),
      BlocProvider<LocaleCubit>(
        create: (_) => LocaleCubit(_FakeLocaleStore(lang)),
      ),
    ],
    child: MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ProductDetailPage(id: id),
    ),
  );
}

/// Test muhitida ekran o'lchamini kattalashtiradi.
///
/// `ProductDetailPage` `Column`+`Expanded(ListView)`+`_AddToCartBar`
/// tuzilmasida. `AspectRatio(1)` standart `Size(800, 600)` test muhitida
/// 800x800px oladi — kontent ekrandan tashqarida qoladi.
/// `Size(400, 1400)` bilan: AppBar(56) + AspectRatio(400) + kontent(~600) +
/// AddToCartBar(~200) = ~1256px — hammasi ko'rinadi.
/// `addTearDown` bilan asl o'lcham tiklanadi.
void setLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

// ============================================================================
// Testlar
// ============================================================================

void main() {
  late _FakeCartRepository cartRepo;
  late CartCubit cartCubit;

  setUp(() {
    cartRepo = _FakeCartRepository();
    cartCubit = CartCubit(cartRepo, _StubPromoRepo());
  });

  tearDown(() async {
    await cartCubit.close();
  });
  // Loading holati
  // --------------------------------------------------------------------------
  group('ProductDetailPage — loading holati', () {
    testWidgets(
      'ProductLoading holatida CircularProgressIndicator ko\'rinadi',
      (tester) async {
        final productCubit = ProductCubit(
          _FakeProductRepository(product: makeProduct()),
        );
        productCubit.emit(const ProductLoading());

        await tester.pumpWidget(
          buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await productCubit.close();
      },
    );

    testWidgets(
      'ProductInitial holatida ham CircularProgressIndicator ko\'rinadi',
      (tester) async {
        final productCubit = ProductCubit(
          _FakeProductRepository(product: makeProduct()),
        );
        // Default holat — Initial.

        await tester.pumpWidget(
          buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await productCubit.close();
      },
    );
  });

  // --------------------------------------------------------------------------
  // Error holati
  // --------------------------------------------------------------------------
  group('ProductDetailPage — error holati', () {
    testWidgets(
      'ProductError holatida xato xabari va qayta urinish tugmasi ko\'rinadi',
      (tester) async {
        final productCubit = ProductCubit(
          _FakeProductRepository(shouldFail: true),
        );
        productCubit.emit(const ProductError('Yuklab bo\'lmadi'));

        await tester.pumpWidget(
          buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
        );

        expect(find.text('Yuklab bo\'lmadi'), findsOneWidget);
        expect(find.text('Qayta urinish'), findsOneWidget);
        await productCubit.close();
      },
    );

    testWidgets(
      'Qayta urinish tugmasi bosilganda ProductError holatidan chiqiladi',
      (tester) async {
        setLargeScreen(tester);
        final product = makeProduct();
        final repo = _FakeProductRepository(
          shouldFail: false,
          product: product,
        );

        final productCubit = ProductCubit(repo);
        // Dastlab Error holatiga qo'yamiz.
        productCubit.emit(const ProductError('Xato'));

        await tester.pumpWidget(
          buildDetailPage(
            productCubit: productCubit,
            cartCubit: cartCubit,
            id: 'p1',
          ),
        );

        expect(find.text('Qayta urinish'), findsOneWidget);

        // Qayta urinish bosilganda loadProductDetail chaqiriladi.
        await tester.tap(find.text('Qayta urinish'));
        await tester.pumpAndSettle();

        // Muvaffaqiyatli yuklanish — mahsulot ko'rinadi.
        expect(find.text('Test Krem'), findsOneWidget);
        await productCubit.close();
      },
    );
  });

  // --------------------------------------------------------------------------
  // Loaded holati — mahsulot ko'rinishi
  // --------------------------------------------------------------------------
  group('ProductDetailPage — loaded holati', () {
    testWidgets('Mahsulot nomi (uz) ko\'rinadi', (tester) async {
      setLargeScreen(tester);
      final product = makeProduct();
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(
          productCubit: productCubit,
          cartCubit: cartCubit,
          lang: 'uz',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Test Krem'), findsOneWidget);
      await productCubit.close();
    });

    testWidgets('Mahsulot nomi (ru) ko\'rinadi — lokalizatsiya ishlaydi', (
      tester,
    ) async {
      setLargeScreen(tester);
      final product = makeProduct();
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(
          productCubit: productCubit,
          cartCubit: cartCubit,
          lang: 'ru',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Тест Крем'), findsOneWidget);
      await productCubit.close();
    });

    testWidgets('"Savatga qo\'shish" tugmasi ko\'rinadi', (tester) async {
      setLargeScreen(tester);
      final product = makeProduct();
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
      );
      await tester.pumpAndSettle();

      expect(find.text('Savatga qo\'shish'), findsOneWidget);
      await productCubit.close();
    });
  });

  // --------------------------------------------------------------------------
  // Variant tanlash
  // --------------------------------------------------------------------------
  group('ProductDetailPage — variant tanlash', () {
    testWidgets('Barcha variantlar chip sifatida ko\'rinadi', (tester) async {
      setLargeScreen(tester);
      final product = makeProduct();
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
      );
      await tester.pumpAndSettle();

      expect(find.text('30 ml'), findsOneWidget);
      expect(find.text('50 ml'), findsOneWidget);
      await productCubit.close();
    });

    testWidgets('Birinchi variant standart tanlangan — narxi ko\'rinadi', (
      tester,
    ) async {
      setLargeScreen(tester);
      final product = makeProduct();
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
      );
      await tester.pumpAndSettle();

      // 30ml narxi: 8 900 000 tiyin → "89 000 so'm"
      // _PriceBlock va _VariantChip ikkalasida ham ko'rinadi.
      expect(find.text('89 000 so\'m'), findsWidgets);
      await productCubit.close();
    });

    testWidgets('Ikkinchi variantga bosilganda narx yangilanadi', (
      tester,
    ) async {
      setLargeScreen(tester);
      final product = makeProduct();
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
      );
      await tester.pumpAndSettle();

      // 50ml chipiga bosamiz.
      await tester.tap(find.text('50 ml'));
      await tester.pumpAndSettle();

      // 50ml narxi: 13 500 000 tiyin → "135 000 so'm"
      expect(find.text('135 000 so\'m'), findsWidgets);
      await productCubit.close();
    });

    testWidgets('Variantsiz mahsulotda "Savatga qo\'shish" o\'chiq', (
      tester,
    ) async {
      setLargeScreen(tester);
      final product = makeProduct(variants: []);
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
      );
      await tester.pumpAndSettle();

      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Savatga qo\'shish'),
      );
      expect(button.onPressed, isNull);
      await productCubit.close();
    });

    testWidgets('stock=0 variantda "Mavjud emas" ko\'rinadi va tugma o\'chiq', (
      tester,
    ) async {
      setLargeScreen(tester);
      final product = makeProduct(
        variants: [
          const ProductVariant(
            id: 'v30',
            volumeMl: 30,
            priceTiyin: 8900000,
            stock: 0,
          ),
        ],
      );
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mavjud emas'), findsOneWidget);
      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Mavjud emas'),
      );
      expect(button.onPressed, isNull);
      await productCubit.close();
    });
  });

  // --------------------------------------------------------------------------
  // Savatga qo'shish
  // --------------------------------------------------------------------------
  group('ProductDetailPage — savatga qo\'shish', () {
    testWidgets(
      '"Savatga qo\'shish" bosilganda CartRepository.saveItems chaqiriladi',
      (tester) async {
        setLargeScreen(tester);
        final product = makeProduct();
        final productCubit = ProductCubit(
          _FakeProductRepository(product: product),
        );
        productCubit.emit(ProductDetailLoaded(product));

        await tester.pumpWidget(
          buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Savatga qo\'shish'));
        await tester.pumpAndSettle();

        expect(cartRepo.saveCallCount, 1);
        await productCubit.close();
      },
    );

    testWidgets(
      'Savatga qo\'shilgandan keyin CartCubit CartLoaded holatiga o\'tadi',
      (tester) async {
        setLargeScreen(tester);
        final product = makeProduct();
        final productCubit = ProductCubit(
          _FakeProductRepository(product: product),
        );
        productCubit.emit(ProductDetailLoaded(product));

        await tester.pumpWidget(
          buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Savatga qo\'shish'));
        await tester.pumpAndSettle();

        expect(cartCubit.state, isA<CartLoaded>());
        final loaded = cartCubit.state as CartLoaded;
        expect(loaded.items.length, 1);
        expect(loaded.items.first.productId, 'p1');
        expect(loaded.items.first.variantId, 'v30');
        expect(loaded.items.first.quantity, 1);
        await productCubit.close();
      },
    );

    testWidgets('Savatga qo\'shilgandan keyin SnackBar ko\'rinadi', (
      tester,
    ) async {
      setLargeScreen(tester);
      final product = makeProduct();
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Savatga qo\'shish'));
      await tester.pump(); // SnackBar animatsiyasi boshlanadi

      expect(find.byType(SnackBar), findsOneWidget);
      await productCubit.close();
    });

    testWidgets('Ikki marta qo\'shilganda quantity 2 ga oshadi', (
      tester,
    ) async {
      setLargeScreen(tester);
      final product = makeProduct();
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
      );
      await tester.pumpAndSettle();

      // Birinchi qo'shish.
      await tester.tap(find.text('Savatga qo\'shish'));
      await tester.pumpAndSettle();
      // SnackBar ko'rinmasligi uchun vaqtni o'tkazamiz.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Ikkinchi qo'shish.
      await tester.tap(find.text('Savatga qo\'shish'));
      await tester.pumpAndSettle();

      final loaded = cartCubit.state as CartLoaded;
      expect(loaded.items.first.quantity, 2);
      await productCubit.close();
    });

    testWidgets('Ikkinchi variant tanlanganda u savatga qo\'shiladi', (
      tester,
    ) async {
      setLargeScreen(tester);
      final product = makeProduct();
      final productCubit = ProductCubit(
        _FakeProductRepository(product: product),
      );
      productCubit.emit(ProductDetailLoaded(product));

      await tester.pumpWidget(
        buildDetailPage(productCubit: productCubit, cartCubit: cartCubit),
      );
      await tester.pumpAndSettle();

      // 50ml variantini tanlaymiz.
      await tester.tap(find.text('50 ml'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Savatga qo\'shish'));
      await tester.pumpAndSettle();

      final loaded = cartCubit.state as CartLoaded;
      expect(loaded.items.first.variantId, 'v50');
      await productCubit.close();
    });
  });
}
