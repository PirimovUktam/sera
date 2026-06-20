import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/cart_item.dart';
import '../../../../core/models/promo_code.dart';
import '../../../../core/models/promo_validation_result.dart';
import '../../../product/data/models/product.dart';
import '../../../product/data/models/product_variant.dart';
import '../../../promo/domain/repositories/promo_repository.dart';
import '../../domain/promo_validator.dart';
import '../../domain/repositories/cart_repository.dart';

part 'cart_state.dart';

/// Yetkazib berish to'lovi (TIYINDA).
/// 25 000 so'm = 2 500 000 tiyin. Keyinchalik konfiguratsiyaga olinadi.
const int _kDeliveryFeeTiyin = 2500000;

class CartCubit extends Cubit<CartState> {
  CartCubit(this._repository, this._promoRepository) : super(const CartEmpty());

  final CartRepository _repository;
  final PromoRepository _promoRepository;

  /// Boshlang'ich yuklashning Future'i. Mutatsiyalar (addToCart va h.k.)
  /// shu Future tugaguncha kutadi — bu load() davomida kelgan mutatsiya
  /// saqlangan savatni o'chirib yuborishining (L5 race) oldini oladi.
  ///
  /// `null` bo'lsa — load() hali chaqirilmagan (masalan testda); bunda
  /// mutatsiyalar joriy state bilan ishlaydi (eski xulq saqlanadi).
  Future<void>? _ready;

  /// Boshlang'ich yuklash — Hive'dan saqlangan elementlarni qaytaradi.
  Future<void> load() {
    final future = _load();
    _ready = future;
    return future;
  }

  Future<void> _load() async {
    final items = await _repository.getItems();
    if (items.isEmpty) {
      emit(const CartEmpty());
    } else {
      emit(_recalc(items, null));
    }
  }

  /// Mutatsiya boshlanishidan oldin load() tugaganiga ishonch hosil qiladi.
  /// Repodan QAYTA o'qimaydi — faqat mavjud load Future'ini kutadi, shundan
  /// so'ng state manba-haqiqat sifatida ishlatiladi.
  Future<void> _ensureLoaded() async {
    final ready = _ready;
    if (ready != null) await ready;
  }

  Future<void> addToCart(
    Product product,
    ProductVariant variant,
    int qty,
  ) async {
    await _ensureLoaded();
    final current = _itemsOrEmpty();
    final unitPriceTiyin = variant.discountPriceTiyin ?? variant.priceTiyin;

    final existingIndex = current.indexWhere(
      (e) => e.productId == product.id && e.variantId == variant.id,
    );

    final List<CartItem> next;
    if (existingIndex >= 0) {
      final item = current[existingIndex];
      next = [...current]
        ..[existingIndex] = CartItem(
          id: item.id,
          productId: item.productId,
          productName: item.productName,
          productImage: item.productImage,
          variantId: item.variantId,
          variantName: item.variantName,
          unitPriceTiyin: unitPriceTiyin,
          quantity: item.quantity + qty,
          categoryId: item.categoryId,
        );
    } else {
      next = [
        ...current,
        CartItem(
          id: '${product.id}_${variant.id}',
          productId: product.id,
          productName: product.name.uz,
          productImage: product.images.isNotEmpty ? product.images.first : '',
          variantId: variant.id,
          variantName: '${variant.volumeMl} ml',
          unitPriceTiyin: unitPriceTiyin,
          quantity: qty,
          categoryId: product.categoryId,
        ),
      ];
    }

    await _repository.saveItems(next);
    emit(_recalc(next, _appliedPromoOrNull()));
  }

  Future<void> updateQty(int index, int delta) async {
    await _ensureLoaded();
    final current = _itemsOrEmpty();
    if (index < 0 || index >= current.length) return;

    final item = current[index];
    final newQty = item.quantity + delta;
    if (newQty <= 0) {
      await removeFromCart(index);
      return;
    }

    final next = [...current]
      ..[index] = CartItem(
        id: item.id,
        productId: item.productId,
        productName: item.productName,
        productImage: item.productImage,
        variantId: item.variantId,
        variantName: item.variantName,
        unitPriceTiyin: item.unitPriceTiyin,
        quantity: newQty,
        categoryId: item.categoryId,
      );

    await _repository.saveItems(next);
    emit(_recalc(next, _appliedPromoOrNull()));
  }

  Future<void> removeFromCart(int index) async {
    await _ensureLoaded();
    final current = _itemsOrEmpty();
    if (index < 0 || index >= current.length) return;
    final next = [...current]..removeAt(index);
    await _repository.saveItems(next);
    if (next.isEmpty) {
      emit(const CartEmpty());
    } else {
      emit(_recalc(next, _appliedPromoOrNull()));
    }
  }

  Future<void> clearCart() async {
    await _ensureLoaded();
    await _repository.clear();
    emit(const CartEmpty());
  }

  Future<void> applyPromo(String code) async {
    await _ensureLoaded();
    final current = _itemsOrEmpty();
    if (current.isEmpty) return;

    final currentState = state;
    if (currentState is! CartLoaded) return;

    // Loading holati — input va tugma disabled
    emit(currentState.copyWith(promoLoading: true, clearPromoError: true));

    final subtotal = currentState.subtotalTiyin;
    final result = await _promoRepository.validatePromo(
      code,
      subtotalTiyin: subtotal,
    );

    if (isClosed) return;

    switch (result) {
      case PromoValid():
        // Server tomonidan tasdiqlangan promo → PromoCode entity yaratib
        // _recalc ga uzatamiz. Mavjud PromoCode field nomlarini saqlaymiz.
        final promo = PromoCode(
          id: result.promoId,
          code: result.code,
          discountType: result.discountType,
          discountValueTiyin: result.discountValueTiyin,
          minOrderTiyin: result.minOrderTiyin,
          maxUses: 0,
          usedCount: 0,
          isActive: true,
          expiresAt: result.expiresAt,
          maxDiscountTiyin: result.maxDiscountTiyin,
        );
        emit(_recalcWithPromoResult(current, promo, result.discountTiyin));

      case PromoInvalid(:final reason, :final minOrderTiyin):
        // Xato holati — savat o'zgarmaydi, inline xabar
        emit(
          currentState.copyWith(
            promoLoading: false,
            promoError: reason,
            promoMinOrderTiyin: minOrderTiyin,
          ),
        );

      case PromoNetworkError():
        emit(
          currentState.copyWith(
            promoLoading: false,
            promoError: PromoInvalidReason
                .notFound, // network xatosi uchun alohida holat yo'q — notFound kabi ko'rsatiladi
          ),
        );
    }
  }

  /// Promo qo'llash — server tasdiqidan o'tgan discountTiyin bilan.
  /// `_recalc` dan farqi: discount server tomonidan hisoblangan, client qayta
  /// hisoblaydi (mos kelishi kerak). Lekin server final so'z aytadi (place_order'da).
  CartLoaded _recalcWithPromoResult(
    List<CartItem> items,
    PromoCode promo,
    int serverDiscountTiyin,
  ) {
    final subtotal = items.fold<int>(
      0,
      (sum, e) => sum + e.unitPriceTiyin * e.quantity,
    );
    final delivery = items.isEmpty ? 0 : _kDeliveryFeeTiyin;

    // Server tomonidan hisoblangan discount ni ishlatamiz
    final discount = serverDiscountTiyin.clamp(0, subtotal);
    final total = (subtotal + delivery - discount)
        .clamp(0, double.maxFinite)
        .toInt();

    return CartLoaded(
      items: items,
      subtotalTiyin: subtotal,
      deliveryFeeTiyin: delivery,
      discountTiyin: discount,
      totalTiyin: total,
      appliedPromo: promo,
      promoLoading: false,
    );
  }

  void removePromo() {
    final s = state;
    if (s is CartLoaded) {
      emit(_recalc(s.items, null));
    }
  }

  // ---- helpers ----

  List<CartItem> _itemsOrEmpty() {
    final s = state;
    return s is CartLoaded ? s.items : const [];
  }

  PromoCode? _appliedPromoOrNull() {
    final s = state;
    return s is CartLoaded ? s.appliedPromo : null;
  }

  CartLoaded _recalc(List<CartItem> items, PromoCode? promo) {
    final subtotal = items.fold<int>(
      0,
      (sum, e) => sum + e.unitPriceTiyin * e.quantity,
    );

    // Promo faqat barcha biznes qoidalardan o'tsa qo'llanadi. Aks holda
    // appliedPromo `null` qilinadi — "qo'llangan, lekin discount 0" degan
    // chalkash yarim-holat bo'lmaydi (L6A).
    final isApplicable =
        promo != null &&
        PromoValidator.isApplicable(promo, subtotalTiyin: subtotal);

    int discount = 0;
    if (isApplicable) {
      if (promo.discountType == 'percentage') {
        // discountValueTiyin — foiz (0–100), masalan 10 = 10%
        // Formula: subtotal * foiz / 100 (server bilan bir xil)
        discount = (subtotal * promo.discountValueTiyin) ~/ 100;
        // max_discount_tiyin cap (server `least(discount, max_discount)` bilan mos)
        final maxDiscount = promo.maxDiscountTiyin;
        if (maxDiscount != null && discount > maxDiscount) {
          discount = maxDiscount;
        }
      } else {
        discount = promo.discountValueTiyin;
      }
      if (discount > subtotal) discount = subtotal;
    }

    final delivery = items.isEmpty ? 0 : _kDeliveryFeeTiyin;
    final total = subtotal + delivery - discount;

    return CartLoaded(
      items: items,
      subtotalTiyin: subtotal,
      deliveryFeeTiyin: delivery,
      discountTiyin: discount,
      totalTiyin: total < 0 ? 0 : total,
      appliedPromo: isApplicable ? promo : null,
    );
  }
}
