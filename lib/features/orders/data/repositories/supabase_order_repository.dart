import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/models/address.dart';
import '../../../../core/models/cart_item.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_data_source.dart';
import '../models/order.dart';
import '../models/order_status.dart';
import '../models/payment_method.dart';

/// `OrderRepository` ning Supabase implementatsiyasi.
///
/// Clean Architecture: presentation (CheckoutCubit / OrdersCubit) faqat
/// `OrderRepository` interfeysiga bog'langan — bu klass interfeysni
/// o'zgartirmasdan real ma'lumot bilan to'ldiradi.
///
/// Xatolar foydalanuvchiga tushunarli o'zbekcha xabarga aylantiriladi
/// (cubitlar `e.toString()` ni Error state'da ko'rsatadi).
class SupabaseOrderRepository implements OrderRepository {
  SupabaseOrderRepository(this._remote);

  final OrderRemoteDataSource _remote;

  @override
  Future<Order> placeOrder({
    required List<CartItem> items,
    required Address address,
    required PaymentMethod paymentMethod,
    String? promoCode,
    String? notes,
  }) {
    return _guard(
      () => _remote.placeOrder(
        items: items,
        address: address,
        paymentMethod: paymentMethod,
        promoCode: promoCode,
        notes: notes,
      ),
    );
  }

  @override
  Future<List<Order>> getMyOrders() => _guard(() => _remote.fetchMyOrders());

  @override
  Future<Order> getById(String id) async {
    return _guard(() async {
      final order = await _remote.fetchById(id);
      if (order == null) {
        throw const _OrderException('Buyurtma topilmadi');
      }
      return order;
    });
  }

  @override
  Future<void> cancelOrder(String id) => _guard(() => _remote.cancelOrder(id));

  @override
  Future<List<Order>> getAllOrders() => _guard(() => _remote.fetchAllOrders());

  @override
  Future<Order> updateOrderStatus(String id, OrderStatus status) =>
      _guard(() => _remote.updateOrderStatus(id, status));

  // ---- error mapping ----

  /// Supabase/tarmoq xatolarini o'zbekcha xabarli `_OrderException` ga
  /// aylantiradi. Cubitlar buni Error state'da ko'rsatadi.
  Future<T> _guard<T>(Future<T> Function() op) async {
    try {
      return await op();
    } on _OrderException {
      rethrow;
    } on PostgrestException catch (e) {
      // RPC `raise exception` xabarlari shu yerga tushadi (masalan stok yo'q).
      throw _OrderException(e.message);
    } catch (_) {
      throw const _OrderException(
        "Tarmoq xatosi. Internetni tekshirib, qayta urinib ko'ring.",
      );
    }
  }
}

/// Buyurtma qatlamining ichki xato turi (foydalanuvchiga ko'rsatiladigan
/// o'zbekcha xabar bilan).
class _OrderException implements Exception {
  const _OrderException(this.message);
  final String message;

  @override
  String toString() => message;
}
