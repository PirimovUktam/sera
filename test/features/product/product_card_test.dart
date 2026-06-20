import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/localization/locale_cubit.dart';
import 'package:sera/core/localization/locale_store.dart';
import 'package:sera/core/models/localized_text.dart';
import 'package:sera/features/home/presentation/widgets/product_card.dart';
import 'package:sera/features/product/data/models/product.dart';
import 'package:sera/features/product/data/models/product_variant.dart';

class _FakeLocaleStore implements LocaleStore {
  _FakeLocaleStore([this._lang = 'uz']);
  String _lang;

  @override
  String get language => _lang;

  @override
  Future<void> setLanguage(String code) async => _lang = code;
}

Product makeProduct({String id = 'p1', List<ProductVariant>? variants}) {
  return Product(
    id: id,
    name: const LocalizedText(uz: 'Test Krem', ru: 'Тест Крем'),
    description: const LocalizedText(uz: 'Tavsif', ru: 'Описание'),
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
        ],
    ingredients: const [],
    skinTypes: const [],
    rating: 4.5,
    reviewCount: 5,
    isNew: false,
    isFeatured: false,
    isActive: true,
  );
}

void main() {
  group('ProductCard', () {
    testWidgets('Mahsulot nomi ko\'rinadi', (tester) async {
      await tester.pumpWidget(
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit(_FakeLocaleStore('uz')),
          child: MaterialApp(
            home: Scaffold(body: ProductCard(product: makeProduct())),
          ),
        ),
      );

      expect(find.text('Test Krem'), findsOneWidget);
    });

    testWidgets('Narx PriceFormatter orqali ko\'rinadi', (tester) async {
      await tester.pumpWidget(
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit(_FakeLocaleStore('uz')),
          child: MaterialApp(
            home: Scaffold(body: ProductCard(product: makeProduct())),
          ),
        ),
      );

      // 8 900 000 tiyin → "89 000 so'm"
      expect(find.text('89 000 so\'m'), findsOneWidget);
    });

    testWidgets('Chegirmali variant uchun eski narx ham ko\'rinadi', (
      tester,
    ) async {
      final product = makeProduct(
        variants: [
          const ProductVariant(
            id: 'v30',
            volumeMl: 30,
            priceTiyin: 10000000,
            discountPriceTiyin: 8000000,
            stock: 5,
          ),
        ],
      );

      await tester.pumpWidget(
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit(_FakeLocaleStore('uz')),
          child: MaterialApp(
            home: Scaffold(body: ProductCard(product: product)),
          ),
        ),
      );

      // Chegirma narxi: 8 000 000 → "80 000 so'm"
      expect(find.text('80 000 so\'m'), findsOneWidget);
      // Eski narx: 10 000 000 → "100 000 so'm"
      expect(find.text('100 000 so\'m'), findsOneWidget);
    });

    testWidgets('onTap chaqiriladi — navigatsiya callback ishlaydi', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit(_FakeLocaleStore('uz')),
          child: MaterialApp(
            home: Scaffold(
              body: ProductCard(
                product: makeProduct(),
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ProductCard));
      expect(tapped, isTrue);
    });

    testWidgets('onTap null bo\'lsa tap xato bermaydi', (tester) async {
      await tester.pumpWidget(
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit(_FakeLocaleStore('uz')),
          child: MaterialApp(
            home: Scaffold(body: ProductCard(product: makeProduct())),
          ),
        ),
      );

      // Xato bo'lmasligi kerak.
      await tester.tap(find.byType(ProductCard));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Variantsiz mahsulotda narx ko\'rinmaydi', (tester) async {
      final product = makeProduct(variants: []);

      await tester.pumpWidget(
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit(_FakeLocaleStore('uz')),
          child: MaterialApp(
            home: Scaffold(body: ProductCard(product: product)),
          ),
        ),
      );

      expect(find.textContaining('so\'m'), findsNothing);
    });
  });
}
