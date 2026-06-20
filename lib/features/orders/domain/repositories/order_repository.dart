import '../../../../core/models/address.dart';
import '../../../../core/models/cart_item.dart';
import '../../data/models/order.dart';
import '../../data/models/order_status.dart';
import '../../data/models/payment_method.dart';

/// Buyurtmalar repository interfeysi.
abstract class OrderRepository {
  // ---- Foydalanuvchi ----
  Future<List<Order>> getMyOrders();
  Future<Order> getById(String id);
  Future<Order> placeOrder({
    required List<CartItem> items,
    required Address address,
    required PaymentMethod paymentMethod,
    String? promoCode,
    String? notes,
  });
  Future<void> cancelOrder(String id);

  // ---- Admin ----

  /// Barcha buyurtmalarni yuklaydi (RLS: faqat admin chaqira oladi).
  Future<List<Order>> getAllOrders();

  /// Buyurtma statusini yangilaydi (RLS: faqat admin).
  Future<Order> updateOrderStatus(String id, OrderStatus status);
}
