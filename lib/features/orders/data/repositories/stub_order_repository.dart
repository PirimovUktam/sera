import '../../../../core/models/address.dart';
import '../../../../core/models/cart_item.dart';
import '../../domain/repositories/order_repository.dart';
import '../models/order.dart';
import '../models/order_status.dart';
import '../models/payment_method.dart';

class StubOrderRepository implements OrderRepository {
  @override
  Future<List<Order>> getMyOrders() async => const [];

  @override
  Future<Order> getById(String id) {
    throw UnimplementedError();
  }

  @override
  Future<Order> placeOrder({
    required List<CartItem> items,
    required Address address,
    required PaymentMethod paymentMethod,
    String? promoCode,
    String? notes,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> cancelOrder(String id) {
    throw UnimplementedError();
  }

  @override
  Future<List<Order>> getAllOrders() async => const [];

  @override
  Future<Order> updateOrderStatus(String id, OrderStatus status) {
    throw UnimplementedError();
  }
}
