import 'dart:async';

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

/// L5 regressiya testi.
///
/// `getItems()` ataylab kechiktiriladi (real async — masalan kelajakdagi
/// remote cart sync). `saveItems` chaqiruvlari yozib boriladi, shunda
/// saqlangan savat ustiga yozilmaganligini tasdiqlay olamiz.
class _DelayedCartRepository implements CartRepository {
  _DelayedCartRepository({
    required List<CartItem> seeded,
    this.getDelay = const Duration(milliseconds: 50),
  }) : _stored = List.of(seeded);

  List<CartItem> _stored;
  final Duration getDelay;

  /// Har bir saveItems chaqiruviga uzatilgan ro'yxat (snapshot).
  final List<List<CartItem>> saveCalls = [];

  @override
  Future<List<CartItem>> getItems() async {
    await Future<void>.delayed(getDelay);
    return List.of(_stored);
  }

  @override
  Future<void> saveItems(List<CartItem> items) async {
    saveCalls.add(List.of(items));
    _stored = List.of(items);
  }

  @override
  Future<void> clear() async {
    saveCalls.add(<CartItem>[]);
    _stored = [];
  }

  @override
  Future<PromoCode?> findPromoCode(String code) async => null;
}

class _StubPromoRepository implements PromoRepository {
  @override
  Future<PromoValidationResult> validatePromo(
    String code, {
    required int subtotalTiyin,
  }) async => const PromoNetworkError('stub');
}

CartItem _seededItem() => const CartItem(
  id: 'p1_v1',
  productId: 'p1',
  productName: 'Saqlangan krem',
  productImage: '',
  variantId: 'v1',
  variantName: '50 ml',
  unitPriceTiyin: 1500000,
  quantity: 2,
  categoryId: 'cat1',
);

Product _product() => const Product(
  id: 'p2',
  name: LocalizedText(uz: 'Yangi krem', ru: 'Новый крем'),
  description: LocalizedText(uz: '', ru: ''),
  shortDescription: LocalizedText(uz: '', ru: ''),
  categoryId: 'cat1',
  images: ['img.png'],
  variants: [],
  ingredients: [],
  skinTypes: [],
  rating: 0,
  reviewCount: 0,
  isNew: false,
  isFeatured: false,
  isActive: true,
);

ProductVariant _variant() =>
    const ProductVariant(id: 'v2', volumeMl: 30, priceTiyin: 800000, stock: 10);

void main() {
  group('CartCubit L5 — load race gating', () {
    test('load() davomida addToCart saqlangan savatni yo\'qotmaydi', () async {
      final repo = _DelayedCartRepository(
        seeded: [_seededItem()],
        getDelay: const Duration(milliseconds: 50),
      );
      final cubit = CartCubit(repo, _StubPromoRepository());

      // load() kutilmaydi — darhol addToCart chaqiramiz (race oynasi).
      unawaited(cubit.load());
      await cubit.addToCart(_product(), _variant(), 1);

      final state = cubit.state as CartLoaded;
      // Ikkala element ham saqlanishi shart: eski + yangi.
      expect(state.items.length, 2);
      expect(
        state.items.any((e) => e.productId == 'p1'),
        isTrue,
        reason: 'Saqlangan element yo\'qolmasligi kerak',
      );
      expect(
        state.items.any((e) => e.productId == 'p2'),
        isTrue,
        reason: 'Yangi element qo\'shilishi kerak',
      );

      await cubit.close();
    });

    test('addToCart load davomida — saveItems hech qachon bo\'sh/qisman '
        'ro\'yxat bilan eski savatni o\'chirmaydi', () async {
      final repo = _DelayedCartRepository(
        seeded: [_seededItem()],
        getDelay: const Duration(milliseconds: 50),
      );
      final cubit = CartCubit(repo, _StubPromoRepository());

      unawaited(cubit.load());
      await cubit.addToCart(_product(), _variant(), 1);

      // Har bir saveItems chaqiruvi saqlangan elementni o'z ichiga olishi shart.
      for (final call in repo.saveCalls) {
        expect(
          call.any((e) => e.productId == 'p1'),
          isTrue,
          reason: 'saveItems eski elementsiz chaqirilmasligi kerak',
        );
      }

      await cubit.close();
    });

    test('mavjud xulq saqlanadi: load() chaqirilmagan bo\'lsa addToCart '
        'ishlaydi (bo\'sh boshlanish)', () async {
      final repo = _DelayedCartRepository(seeded: const []);
      final cubit = CartCubit(repo, _StubPromoRepository());

      // load() umuman chaqirilmaydi — _ready == null.
      await cubit.addToCart(_product(), _variant(), 1);

      final state = cubit.state as CartLoaded;
      expect(state.items.length, 1);
      expect(state.items.first.productId, 'p2');

      await cubit.close();
    });

    test('load() bo\'sh repodan keyin addToCart normal qo\'shadi', () async {
      final repo = _DelayedCartRepository(seeded: const []);
      final cubit = CartCubit(repo, _StubPromoRepository());

      await cubit.load();
      await cubit.addToCart(_product(), _variant(), 2);

      final state = cubit.state as CartLoaded;
      expect(state.items.length, 1);
      expect(state.items.first.quantity, 2);

      await cubit.close();
    });
  });
}
