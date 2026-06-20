import '../../../../core/models/address.dart';
import '../../../../core/models/cart_item.dart';
import '../models/order.dart';
import '../models/order_status.dart';
import '../models/payment_method.dart';

/// Supabase `orders` (+ embedded `order_items`) qatorlarini domain `Order`
/// modeliga aylantiruvchi sof mapper.
///
/// Sof Dart — Supabase SDK'ga bog'liq emas, shuning uchun unit testlarda
/// soxta Map'lar bilan to'liq sinaladi.
///
/// DB ustunlari `snake_case`, domain modellar `camelCase` — mapping shu yerda
/// markazlashtirilgan. Narxlar TIYINDA (int).
class OrderMapper {
  const OrderMapper._();

  /// Bitta `orders` qatorini (embedded `order_items` bilan) `Order` ga.
  static Order order(Map<String, dynamic> row) {
    final itemsRaw = (row['order_items'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .toList();

    return Order(
      id: row['id'] as String,
      orderNumber: row['order_number'] as String,
      userId: row['user_id'] as String,
      userName: (row['user_name'] as String?) ?? '',
      userPhone: (row['user_phone'] as String?) ?? '',
      items: itemsRaw.map(_cartItem).toList(growable: false),
      subtotalTiyin: _toInt(row['subtotal_tiyin']),
      deliveryFeeTiyin: _toInt(row['delivery_fee_tiyin']),
      discountTiyin: _toInt(row['discount_tiyin']),
      totalTiyin: _toInt(row['total_tiyin']),
      status: _status(row['status'] as String?),
      address: _address(row['address']),
      paymentMethod: _paymentMethod(row['payment_method'] as String?),
      promoCode: row['promo_code'] as String?,
      notes: row['notes'] as String?,
      createdAt: (row['created_at'] as String?) ?? '',
      deliveredAt: row['delivered_at'] as String?,
    );
  }

  /// Qatorlar ro'yxatini `Order` ro'yxatiga.
  static List<Order> orders(List<dynamic> rows) =>
      rows.whereType<Map<String, dynamic>>().map(order).toList(growable: false);

  // ---- helpers ----

  /// `order_items` qatorini domain `CartItem` ga (snapshot).
  static CartItem _cartItem(Map<String, dynamic> row) {
    return CartItem(
      id: row['id'] as String,
      productId: row['product_id'] as String,
      productName: (row['product_name'] as String?) ?? '',
      productImage: (row['product_image'] as String?) ?? '',
      variantId: row['variant_id'] as String?,
      variantName: row['variant_name'] as String?,
      unitPriceTiyin: _toInt(row['unit_price_tiyin']),
      quantity: _toInt(row['quantity']),
      categoryId: (row['category_id'] as String?) ?? '',
    );
  }

  /// `address` jsonb → domain `Address`.
  static Address _address(dynamic raw) {
    final map = raw is Map<String, dynamic> ? raw : const <String, dynamic>{};
    return Address(
      id: (map['id'] as String?) ?? '',
      label: (map['label'] as String?) ?? '',
      region: (map['region'] as String?) ?? '',
      district: (map['district'] as String?) ?? '',
      street: (map['street'] as String?) ?? '',
      house: map['house'] as String?,
      apartment: map['apartment'] as String?,
      latitude: _toDoubleOrNull(map['latitude']),
      longitude: _toDoubleOrNull(map['longitude']),
      isDefault: (map['isDefault'] as bool?) ?? false,
    );
  }

  static OrderStatus _status(String? raw) {
    return switch (raw) {
      'pending' => OrderStatus.pending,
      'confirmed' => OrderStatus.confirmed,
      'processing' => OrderStatus.processing,
      'shipped' => OrderStatus.shipped,
      'delivering' => OrderStatus.delivering,
      'delivered' => OrderStatus.delivered,
      'cancelled' => OrderStatus.cancelled,
      _ => OrderStatus.pending,
    };
  }

  static PaymentMethod _paymentMethod(String? raw) {
    return switch (raw) {
      'cash' => PaymentMethod.cash,
      'payme' => PaymentMethod.payme,
      'click' => PaymentMethod.click,
      'card_transfer' => PaymentMethod.cardTransfer,
      _ => PaymentMethod.cash,
    };
  }

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static double? _toDoubleOrNull(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
