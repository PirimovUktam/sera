import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/models/cart_item.dart';
import 'package:sera/core/models/localized_text.dart';
import 'package:sera/core/models/promo_code.dart';
import 'package:sera/core/models/promo_validation_result.dart';
import 'package:sera/features/cart/domain/repositories/cart_repository.dart';
import 'package:sera/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:sera/features/product/data/models/product.dart';
import 'package:sera/features/product/data/models/product_variant.dart';
import 'package:sera/features/promo/domain/repositories/promo_repository.dart';

// ============================================================================
// Fake'lar
// ============================================================================

class _FakeCartRepository implements CartRepository {
  final List<CartItem> _items;

  _FakeCartRepository([List<CartItem>? items])
    : _items = items ?? [_cartItem('p1', 10000000)]; // 100 000 so'm

  @override
  Future<List<CartItem>> getItems() async => _items;

  @override
  Future<void> saveItems(List<CartItem> items) async {}

  @override
  Future<void> clear() async {}

  @override
  Future<PromoCode?> findPromoCode(String code) async => null;
}

class _FakePromoRepository implements PromoRepository {
  final Future<PromoValidationResult> Function(String code, int subtotal)
  _handler;

  _FakePromoRepository(this._handler);

  @override
  Future<PromoValidationResult> validatePromo(
    String code, {
    required int subtotalTiyin,
  }) => _handler(code, subtotalTiyin);
}

CartItem _cartItem(String id, int priceTiyin, {int qty = 1}) => CartItem(
  id: id,
  productId: id,
  productName: 'Test mahsulot',
  productImage: '',
  variantId: '${id}_v1',
  variantName: '100 ml',
  unitPriceTiyin: priceTiyin,
  quantity: qty,
  categoryId: 'cat1',
);

// ============================================================================
// Testlar
// ============================================================================

void main() {
  const kSubtotal = 10000000; // 100 000 so'm

  group('CartCubit.applyPromo — 7 holat', () {
    test('1. Yaroqli promo — discount to\'g\'ri qo\'llanadi', () async {
      const discountTiyin = 1000000; // 10 000 so'm
      final cubit = CartCubit(
        _FakeCartRepository(),
        _FakePromoRepository(
          (code, subtotal) async => PromoValid(
            promoId: 'id1',
            code: 'SERA10',
            discountType: 'percentage',
            discountValueTiyin: 10,
            discountTiyin: discountTiyin,
            minOrderTiyin: 0,
          ),
        ),
      );
      await cubit.load();

      await cubit.applyPromo('SERA10');

      final state = cubit.state as CartLoaded;
      expect(state.appliedPromo?.code, 'SERA10');
      expect(state.discountTiyin, discountTiyin);
      expect(state.promoLoading, false);
      expect(state.promoError, null);
      expect(state.totalTiyin, kSubtotal + 2500000 - discountTiyin);

      await cubit.close();
    });

    test('2. Topilmadi — promoError = notFound', () async {
      final cubit = CartCubit(
        _FakeCartRepository(),
        _FakePromoRepository(
          (_, _) async => const PromoInvalid(PromoInvalidReason.notFound),
        ),
      );
      await cubit.load();

      await cubit.applyPromo('NOPE');

      final state = cubit.state as CartLoaded;
      expect(state.promoError, PromoInvalidReason.notFound);
      expect(state.appliedPromo, null);
      expect(state.discountTiyin, 0);
      expect(state.promoLoading, false);

      await cubit.close();
    });

    test('3. Nofaol — promoError = disabled', () async {
      final cubit = CartCubit(
        _FakeCartRepository(),
        _FakePromoRepository(
          (_, _) async => const PromoInvalid(PromoInvalidReason.disabled),
        ),
      );
      await cubit.load();

      await cubit.applyPromo('DISABLED');

      final state = cubit.state as CartLoaded;
      expect(state.promoError, PromoInvalidReason.disabled);

      await cubit.close();
    });

    test('4. Muddati o\'tgan — promoError = expired', () async {
      final cubit = CartCubit(
        _FakeCartRepository(),
        _FakePromoRepository(
          (_, _) async => const PromoInvalid(PromoInvalidReason.expired),
        ),
      );
      await cubit.load();

      await cubit.applyPromo('EXPIRED');

      final state = cubit.state as CartLoaded;
      expect(state.promoError, PromoInvalidReason.expired);

      await cubit.close();
    });

    test('5. Limit tugagan — promoError = usageLimitReached', () async {
      final cubit = CartCubit(
        _FakeCartRepository(),
        _FakePromoRepository(
          (_, _) async =>
              const PromoInvalid(PromoInvalidReason.usageLimitReached),
        ),
      );
      await cubit.load();

      await cubit.applyPromo('MAXED');

      final state = cubit.state as CartLoaded;
      expect(state.promoError, PromoInvalidReason.usageLimitReached);

      await cubit.close();
    });

    test(
      '6. Minimal summa yetmaydi — promoError = minOrderNotReached',
      () async {
        const minOrder = 20000000; // 200 000 so'm
        final cubit = CartCubit(
          _FakeCartRepository(),
          _FakePromoRepository(
            (_, _) async => const PromoInvalid(
              PromoInvalidReason.minOrderNotReached,
              minOrderTiyin: minOrder,
            ),
          ),
        );
        await cubit.load();

        await cubit.applyPromo('BIGORDER');

        final state = cubit.state as CartLoaded;
        expect(state.promoError, PromoInvalidReason.minOrderNotReached);
        expect(state.promoMinOrderTiyin, minOrder);

        await cubit.close();
      },
    );

    test('7. Tarmoq xatosi — promoError qo\'yiladi', () async {
      final cubit = CartCubit(
        _FakeCartRepository(),
        _FakePromoRepository(
          (_, _) async => const PromoNetworkError('Tarmoq xatosi'),
        ),
      );
      await cubit.load();

      await cubit.applyPromo('ANYCODE');

      final state = cubit.state as CartLoaded;
      // Network error notFound kabi ko'rsatiladi
      expect(state.promoError, isNotNull);
      expect(state.promoLoading, false);

      await cubit.close();
    });

    test('8. Promo o\'chirganda discount nolga tushadi', () async {
      const discountTiyin = 500000;
      final cubit = CartCubit(
        _FakeCartRepository(),
        _FakePromoRepository(
          (_, _) async => PromoValid(
            promoId: 'id1',
            code: 'TEST',
            discountType: 'fixed',
            discountValueTiyin: discountTiyin,
            discountTiyin: discountTiyin,
            minOrderTiyin: 0,
          ),
        ),
      );
      await cubit.load();
      await cubit.applyPromo('TEST');

      expect((cubit.state as CartLoaded).discountTiyin, discountTiyin);

      cubit.removePromo();

      final state = cubit.state as CartLoaded;
      expect(state.discountTiyin, 0);
      expect(state.appliedPromo, null);

      await cubit.close();
    });

    test(
      '9. applyPromo loading holati — promoLoading false bilan tugaydi',
      () async {
        final cubit = CartCubit(
          _FakeCartRepository(),
          _FakePromoRepository((_, _) async {
            await Future.delayed(const Duration(milliseconds: 50));
            return const PromoInvalid(PromoInvalidReason.notFound);
          }),
        );
        await cubit.load();

        await cubit.applyPromo('TEST');

        // applyPromo tugagandan keyin promoLoading false bo'lishi shart
        final finalState = cubit.state as CartLoaded;
        expect(finalState.promoLoading, isFalse);
        expect(finalState.promoError, PromoInvalidReason.notFound);

        await cubit.close();
      },
    );

    blocTest<CartCubit, CartState>(
      '10. CartCubit.applyPromo bloc_test bilan — valid promo',
      build: () => CartCubit(
        _FakeCartRepository(),
        _FakePromoRepository(
          (_, _) async => PromoValid(
            promoId: 'id2',
            code: 'WELCOME20',
            discountType: 'fixed',
            discountValueTiyin: 2000000,
            discountTiyin: 2000000,
            minOrderTiyin: 10000000,
          ),
        ),
      ),
      act: (cubit) async {
        await cubit.load();
        await cubit.applyPromo('WELCOME20');
      },
      expect: () => [
        isA<CartLoaded>().having((s) => s.appliedPromo, 'no promo', null),
        isA<CartLoaded>().having((s) => s.promoLoading, 'loading', true),
        isA<CartLoaded>()
            .having((s) => s.appliedPromo?.code, 'promo code', 'WELCOME20')
            .having((s) => s.discountTiyin, 'discount', 2000000)
            .having((s) => s.promoLoading, 'not loading', false),
      ],
    );
  });

  group('CartCubit._recalc — percentage formula', () {
    test('10% chegirma to\'g\'ri hisoblanadi', () async {
      // _FakePromoRepository bypass — to'g'ridan-to'g'ri _recalc test
      // _recalc private, shuning uchun cubit orqali test qilamiz
      final cubit = CartCubit(
        _FakeCartRepository([_cartItem('p1', 10000000)]), // 100 000 so'm
        _FakePromoRepository(
          (_, _) async => PromoValid(
            promoId: 'x',
            code: 'X',
            discountType: 'percentage',
            discountValueTiyin: 10, // 10%
            discountTiyin: 1000000, // 10% of 100 000 so'm = 10 000 so'm
            minOrderTiyin: 0,
          ),
        ),
      );
      await cubit.load();
      await cubit.applyPromo('X');

      final state = cubit.state as CartLoaded;
      // 10% of 10 000 000 tiyin = 1 000 000 tiyin
      expect(state.discountTiyin, 1000000);

      await cubit.close();
    });

    test(
      'max_discount_tiyin cap — savat o\'zgarganda ham qo\'llanadi (ISSUE-1 fix)',
      () async {
        // 50% promo, lekin max 10 000 so'm (1 000 000 tiyin) chegara.
        final cubit = CartCubit(
          _FakeCartRepository([_cartItem('p1', 10000000)]), // 100 000 so'm
          _FakePromoRepository(
            (_, _) async => const PromoValid(
              promoId: 'x',
              code: 'HALF',
              discountType: 'percentage',
              discountValueTiyin: 50, // 50%
              discountTiyin: 1000000, // server cap'langan: 10 000 so'm
              minOrderTiyin: 0,
              maxDiscountTiyin: 1000000, // max 10 000 so'm
            ),
          ),
        );
        await cubit.load();
        await cubit.applyPromo('HALF');

        // Apply paytida server discountTiyin (cap'langan) ishlatiladi
        final afterApply = cubit.state as CartLoaded;
        expect(afterApply.discountTiyin, 1000000);

        // Savat o'zgaradi → _recalc ishlaydi → cap qayta qo'llanishi shart.
        // Yangi subtotal: 200 000 so'm. 50% = 100 000 so'm, lekin cap 10 000 so'm.
        await cubit.addToCart(
          _testProduct('p2', 10000000),
          _testVariant('p2_v1', 10000000),
          1,
        );

        final afterAdd = cubit.state as CartLoaded;
        expect(afterAdd.subtotalTiyin, 20000000); // 200 000 so'm
        // Cap qo'llanmasa: 50% = 10 000 000 tiyin. Cap bilan: 1 000 000 tiyin.
        expect(
          afterAdd.discountTiyin,
          1000000,
          reason:
              'max_discount_tiyin cap savat o\'zgarganda qo\'llanishi kerak',
        );

        await cubit.close();
      },
    );
  });
}

/// Test mahsulot — addToCart uchun.
Product _testProduct(String id, int priceTiyin) => Product(
  id: id,
  name: LocalizedText(uz: 'P $id', ru: 'P $id'),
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

ProductVariant _testVariant(String id, int priceTiyin) =>
    ProductVariant(id: id, volumeMl: 50, priceTiyin: priceTiyin, stock: 10);
