import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/models/address.dart';
import '../../../../core/models/cart_item.dart';
import '../models/order.dart';
import '../models/order_status.dart';
import '../models/payment_method.dart';
import 'order_mapper.dart';

/// Buyurtma ma'lumotlarining masofaviy manbai (abstrakt).
/// Repository shu interfeysga bog'lanadi — Supabase implementatsiyasi
/// almashtirilishi mumkin (masalan testda soxta manba).
abstract class OrderRemoteDataSource {
  Future<Order> placeOrder({
    required List<CartItem> items,
    required Address address,
    required PaymentMethod paymentMethod,
    String? promoCode,
    String? notes,
  });
  Future<List<Order>> fetchMyOrders();
  Future<Order?> fetchById(String id);
  Future<void> cancelOrder(String id);

  // ---- Admin ----
  /// Barcha buyurtmalarni yuklaydi (RLS: admin sifatida authenticated).
  Future<List<Order>> fetchAllOrders();

  /// Buyurtma statusini yangilaydi (RLS: `orders_admin_update` siyosati).
  Future<Order> updateOrderStatus(String id, OrderStatus status);
}

/// Supabase asosidagi masofaviy manba.
///
/// Buyurtma yaratish `place_order()` RPC orqali — server-side total
/// hisoblash, stok dekrement va atomik insert. Client narxga ishonmaydi:
/// faqat `product_id`, `variant_id`, `quantity` yuboriladi.
class SupabaseOrderDataSource implements OrderRemoteDataSource {
  SupabaseOrderDataSource(this._client);

  final SupabaseClient _client;

  static const String _table = 'orders';
  static const String _select = '*, order_items(*)';

  @override
  Future<Order> placeOrder({
    required List<CartItem> items,
    required Address address,
    required PaymentMethod paymentMethod,
    String? promoCode,
    String? notes,
  }) async {
    // Client faqat NIMA va QANCHA yuboradi — narxni server hal qiladi.
    final itemsPayload = items
        .map(
          (e) => {
            'product_id': e.productId,
            'variant_id': e.variantId,
            'quantity': e.quantity,
          },
        )
        .toList();

    final user = _client.auth.currentUser;
    final userName = (user?.userMetadata?['full_name'] as String?) ?? '';
    final userPhone = user?.phone ?? '';

    final result = await _client.rpc<dynamic>(
      'place_order',
      params: {
        'p_user_name': userName,
        'p_user_phone': userPhone,
        'p_address': address.toJson(),
        'p_payment_method': _paymentValue(paymentMethod),
        'p_items': itemsPayload,
        'p_promo_code': promoCode,
        'p_notes': notes,
      },
    );

    // RPC `orders` qatorini qaytaradi (order_items'siz). To'liq buyurtmani
    // (elementlar bilan) qayta o'qiymiz.
    final row = result is Map<String, dynamic> ? result : null;
    final orderId = row?['id'] as String?;
    if (orderId == null) {
      throw const FormatException('Buyurtma yaratilmadi');
    }

    final full = await fetchById(orderId);
    if (full == null) {
      // RPC natijasini fallback sifatida ishlatamiz (elementlarsiz).
      return OrderMapper.order(row!);
    }
    return full;
  }

  @override
  Future<List<Order>> fetchMyOrders() async {
    final rows = await _client
        .from(_table)
        .select(_select)
        .order('created_at', ascending: false);
    return OrderMapper.orders(rows);
  }

  @override
  Future<Order?> fetchById(String id) async {
    final row = await _client
        .from(_table)
        .select(_select)
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;
    return OrderMapper.order(row);
  }

  @override
  Future<void> cancelOrder(String id) async {
    // Server-side `cancel_order` RPC: status='cancelled' + promo used_count
    // qaytarish + redemption o'chirish (atomik, FOR UPDATE lock, egalik
    // tekshiruvi, idempotent). Faqat pending/confirmed bekor qilinadi.
    await _client.rpc<dynamic>('cancel_order', params: {'p_order_id': id});
  }

  String _paymentValue(PaymentMethod m) {
    return switch (m) {
      PaymentMethod.cash => 'cash',
      PaymentMethod.payme => 'payme',
      PaymentMethod.click => 'click',
      PaymentMethod.cardTransfer => 'card_transfer',
    };
  }

  // ---- Admin ----

  @override
  Future<List<Order>> fetchAllOrders() async {
    final rows = await _client
        .from(_table)
        .select(_select)
        .order('created_at', ascending: false);
    return OrderMapper.orders(rows);
  }

  @override
  Future<Order> updateOrderStatus(String id, OrderStatus status) async {
    final statusValue = _statusValue(status);
    final row = await _client
        .from(_table)
        .update({'status': statusValue})
        .eq('id', id)
        .select(_select)
        .single();
    return OrderMapper.order(row);
  }

  String _statusValue(OrderStatus s) {
    return switch (s) {
      OrderStatus.pending => 'pending',
      OrderStatus.confirmed => 'confirmed',
      OrderStatus.processing => 'processing',
      OrderStatus.shipped => 'shipped',
      OrderStatus.delivering => 'delivering',
      OrderStatus.delivered => 'delivered',
      OrderStatus.cancelled => 'cancelled',
    };
  }
}
