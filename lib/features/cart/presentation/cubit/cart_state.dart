part of 'cart_cubit.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

final class CartEmpty extends CartState {
  const CartEmpty();
}

/// Barcha pul maydonlari TIYINDA (int).
final class CartLoaded extends CartState {
  const CartLoaded({
    required this.items,
    required this.subtotalTiyin,
    required this.deliveryFeeTiyin,
    required this.discountTiyin,
    required this.totalTiyin,
    this.appliedPromo,
    this.promoLoading = false,
    this.promoError,
    this.promoMinOrderTiyin,
  });

  final List<CartItem> items;
  final int subtotalTiyin;
  final int deliveryFeeTiyin;
  final int discountTiyin;
  final int totalTiyin;
  final PromoCode? appliedPromo;

  /// Promo tekshirilmoqda — input va tugma disabled.
  final bool promoLoading;

  /// Promo yaroqsizlik sababi — inline xabar ko'rsatish uchun.
  /// null bo'lsa — xato yo'q.
  final PromoInvalidReason? promoError;

  /// Minimal buyurtma summasi — faqat [PromoInvalidReason.minOrderNotReached]
  /// holatida to'ldiriladi.
  final int? promoMinOrderTiyin;

  CartLoaded copyWith({
    List<CartItem>? items,
    int? subtotalTiyin,
    int? deliveryFeeTiyin,
    int? discountTiyin,
    int? totalTiyin,
    PromoCode? appliedPromo,
    bool clearPromo = false,
    bool? promoLoading,
    PromoInvalidReason? promoError,
    bool clearPromoError = false,
    int? promoMinOrderTiyin,
    bool clearPromoMinOrder = false,
  }) {
    return CartLoaded(
      items: items ?? this.items,
      subtotalTiyin: subtotalTiyin ?? this.subtotalTiyin,
      deliveryFeeTiyin: deliveryFeeTiyin ?? this.deliveryFeeTiyin,
      discountTiyin: discountTiyin ?? this.discountTiyin,
      totalTiyin: totalTiyin ?? this.totalTiyin,
      appliedPromo: clearPromo ? null : (appliedPromo ?? this.appliedPromo),
      promoLoading: promoLoading ?? this.promoLoading,
      promoError: clearPromoError ? null : (promoError ?? this.promoError),
      promoMinOrderTiyin: clearPromoMinOrder
          ? null
          : (promoMinOrderTiyin ?? this.promoMinOrderTiyin),
    );
  }

  @override
  List<Object?> get props => [
    items,
    subtotalTiyin,
    deliveryFeeTiyin,
    discountTiyin,
    totalTiyin,
    appliedPromo,
    promoLoading,
    promoError,
    promoMinOrderTiyin,
  ];
}
