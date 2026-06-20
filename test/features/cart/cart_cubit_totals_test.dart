import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/models/cart_item.dart';
import 'package:sera/core/models/promo_code.dart';
import 'package:sera/core/models/promo_validation_result.dart';
import 'package:sera/features/cart/domain/repositories/cart_repository.dart';
import 'package:sera/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:sera/features/promo/domain/repositories/promo_repository.dart';

/// In-memory fake — Hive ham, tarmoq ham yo'q.
/// Faqat CartCubit totals mantiqini izolyatsiyalab tekshirish uchun.
class _FakeCartRepository implements CartRepository {
  _FakeCartRepository({List<CartItem> initial = const []})
    : _items = List.of(initial);

  List<CartItem> _items;

  @override
  Future<void> clear() async => _items = [];

  @override
  Future<PromoCode?> findPromoCode(String code) async => null;

  @override
  Future<List<CartItem>> getItems() async => List.of(_items);

  @override
  Future<void> saveItems(List<CartItem> items) async => _items = List.of(items);
}

CartItem _item({
  required String id,
  required int unitPriceTiyin,
  required int quantity,
}) => CartItem(
  id: id,
  productId: 'p_$id',
  productName: 'P $id',
  productImage: '',
  variantId: 'v_$id',
  variantName: '50 ml',
  unitPriceTiyin: unitPriceTiyin,
  quantity: quantity,
  categoryId: 'cat',
);

/// Promo qaytarmaydigan stub.
class _StubPromoRepository implements PromoRepository {
  @override
  Future<PromoValidationResult> validatePromo(
    String code, {
    required int subtotalTiyin,
  }) async => const PromoInvalid(PromoInvalidReason.notFound);
}

/// Berilgan PromoCode ni muvaffaqiyatli yaroqli deb qaytaruvchi stub.
class _ValidPromoRepository implements PromoRepository {
  _ValidPromoRepository(this._promo);

  final PromoCode _promo;

  @override
  Future<PromoValidationResult> validatePromo(
    String code, {
    required int subtotalTiyin,
  }) async {
    if (code != _promo.code) {
      return const PromoInvalid(PromoInvalidReason.notFound);
    }
    if (subtotalTiyin < _promo.minOrderTiyin) {
      return PromoInvalid(
        PromoInvalidReason.minOrderNotReached,
        minOrderTiyin: _promo.minOrderTiyin,
      );
    }
    final discountTiyin = _promo.discountValueTiyin.clamp(0, subtotalTiyin);
    return PromoValid(
      promoId: _promo.id,
      code: _promo.code,
      discountType: _promo.discountType,
      discountValueTiyin: _promo.discountValueTiyin,
      discountTiyin: discountTiyin,
      minOrderTiyin: _promo.minOrderTiyin,
    );
  }
}

void main() {
  group('CartCubit totals', () {
    test('initial state — bo\'sh savat', () {
      final cubit = CartCubit(_FakeCartRepository(), _StubPromoRepository());
      expect(cubit.state, isA<CartEmpty>());
    });

    blocTest<CartCubit, CartState>(
      'load() bo\'sh repodan → CartEmpty',
      build: () => CartCubit(_FakeCartRepository(), _StubPromoRepository()),
      act: (c) => c.load(),
      expect: () => [isA<CartEmpty>()],
    );

    blocTest<CartCubit, CartState>(
      'load() bitta itemli repo → subtotal=qty*price, delivery=2 500 000, total=subtotal+delivery',
      build: () => CartCubit(
        _FakeCartRepository(
          initial: [_item(id: 'a', unitPriceTiyin: 1000000, quantity: 2)],
        ),
        _StubPromoRepository(),
      ),
      act: (c) => c.load(),
      verify: (c) {
        final s = c.state as CartLoaded;
        expect(s.items.length, 1);
        expect(s.subtotalTiyin, 2000000); // 2 * 1 000 000
        expect(s.deliveryFeeTiyin, 2500000);
        expect(s.discountTiyin, 0);
        expect(s.totalTiyin, 4500000); // subtotal + delivery
        expect(s.appliedPromo, isNull);
      },
    );

    blocTest<CartCubit, CartState>(
      'bir nechta itemlar — subtotal yig\'ilishi to\'g\'ri',
      build: () => CartCubit(
        _FakeCartRepository(
          initial: [
            _item(id: 'a', unitPriceTiyin: 500000, quantity: 1),
            _item(id: 'b', unitPriceTiyin: 250000, quantity: 4),
          ],
        ),
        _StubPromoRepository(),
      ),
      act: (c) => c.load(),
      verify: (c) {
        final s = c.state as CartLoaded;
        // 500 000 + 4*250 000 = 1 500 000
        expect(s.subtotalTiyin, 1500000);
        expect(s.totalTiyin, 1500000 + 2500000);
      },
    );

    blocTest<CartCubit, CartState>(
      'fixed promo qo\'llanadi: discount = promo.discountValueTiyin (subtotal yetarli)',
      build: () => CartCubit(
        _FakeCartRepository(
          initial: [_item(id: 'a', unitPriceTiyin: 1000000, quantity: 5)],
        ),
        _ValidPromoRepository(
          const PromoCode(
            id: 'p1',
            code: 'SAVE10K',
            discountType: 'fixed',
            discountValueTiyin: 1000000,
            minOrderTiyin: 0,
            maxUses: 100,
            usedCount: 0,
            isActive: true,
          ),
        ),
      ),
      act: (c) async {
        await c.load();
        await c.applyPromo('SAVE10K');
      },
      verify: (c) {
        final s = c.state as CartLoaded;
        expect(s.subtotalTiyin, 5000000);
        expect(s.discountTiyin, 1000000);
        expect(s.deliveryFeeTiyin, 2500000);
        expect(s.totalTiyin, 5000000 + 2500000 - 1000000);
        expect(s.appliedPromo?.code, 'SAVE10K');
      },
    );

    blocTest<CartCubit, CartState>(
      'minOrderTiyin yetishmasa promo qo\'llanmaydi (discount=0)',
      build: () => CartCubit(
        _FakeCartRepository(
          initial: [_item(id: 'a', unitPriceTiyin: 100000, quantity: 1)],
        ),
        _ValidPromoRepository(
          const PromoCode(
            id: 'p2',
            code: 'BIG',
            discountType: 'fixed',
            discountValueTiyin: 5000000,
            minOrderTiyin: 10000000,
            maxUses: 100,
            usedCount: 0,
            isActive: true,
          ),
        ),
      ),
      act: (c) async {
        await c.load();
        await c.applyPromo('BIG');
      },
      verify: (c) {
        final s = c.state as CartLoaded;
        expect(s.discountTiyin, 0);
        expect(s.promoError, PromoInvalidReason.minOrderNotReached);
      },
    );

    blocTest<CartCubit, CartState>(
      'fixed promo subtotaldan katta bo\'lsa discount subtotalga cheklanadi',
      build: () => CartCubit(
        _FakeCartRepository(
          initial: [_item(id: 'a', unitPriceTiyin: 50000, quantity: 1)],
        ),
        _ValidPromoRepository(
          const PromoCode(
            id: 'p3',
            code: 'HUGE',
            discountType: 'fixed',
            discountValueTiyin: 9999999,
            minOrderTiyin: 0,
            maxUses: 100,
            usedCount: 0,
            isActive: true,
          ),
        ),
      ),
      act: (c) async {
        await c.load();
        await c.applyPromo('HUGE');
      },
      verify: (c) {
        final s = c.state as CartLoaded;
        expect(s.subtotalTiyin, 50000);
        expect(s.discountTiyin, 50000); // subtotal'gacha cheklangan
        expect(s.totalTiyin, 2500000); // delivery qoladi
      },
    );

    blocTest<CartCubit, CartState>(
      'removePromo() chegirmani olib tashlaydi',
      build: () => CartCubit(
        _FakeCartRepository(
          initial: [_item(id: 'a', unitPriceTiyin: 1000000, quantity: 1)],
        ),
        _ValidPromoRepository(
          const PromoCode(
            id: 'p4',
            code: 'X',
            discountType: 'fixed',
            discountValueTiyin: 200000,
            minOrderTiyin: 0,
            maxUses: 100,
            usedCount: 0,
            isActive: true,
          ),
        ),
      ),
      act: (c) async {
        await c.load();
        await c.applyPromo('X');
        c.removePromo();
      },
      verify: (c) {
        final s = c.state as CartLoaded;
        expect(s.discountTiyin, 0);
        expect(s.appliedPromo, isNull);
      },
    );

    blocTest<CartCubit, CartState>(
      'noma\'lum promo kod no-op (state o\'zgarmaydi)',
      build: () => CartCubit(
        _FakeCartRepository(
          initial: [_item(id: 'a', unitPriceTiyin: 100000, quantity: 1)],
        ),
        _StubPromoRepository(),
      ),
      act: (c) async {
        await c.load();
        await c.applyPromo('UNKNOWN');
      },
      verify: (c) {
        final s = c.state as CartLoaded;
        expect(s.discountTiyin, 0);
        expect(s.appliedPromo, isNull);
        expect(s.promoError, PromoInvalidReason.notFound);
      },
    );
  });
}
