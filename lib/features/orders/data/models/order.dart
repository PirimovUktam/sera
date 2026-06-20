import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/models/address.dart';
import '../../../../core/models/cart_item.dart';
import 'order_status.dart';
import 'payment_method.dart';

part 'order.freezed.dart';
part 'order.g.dart';

/// Buyurtma.
/// Barcha pul maydonlari TIYINDA (int).
@freezed
abstract class Order with _$Order {
  const factory Order({
    required String id,
    required String orderNumber,
    required String userId,
    required String userName,
    required String userPhone,
    required List<CartItem> items,
    required int subtotalTiyin,
    required int deliveryFeeTiyin,
    required int discountTiyin,
    required int totalTiyin,
    required OrderStatus status,
    required Address address,
    required PaymentMethod paymentMethod,
    String? promoCode,
    String? notes,
    required String createdAt,
    String? deliveredAt,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}
