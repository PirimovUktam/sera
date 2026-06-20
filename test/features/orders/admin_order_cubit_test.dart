import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/models/address.dart';
import 'package:sera/core/models/cart_item.dart';
import 'package:sera/features/orders/data/models/order.dart';
import 'package:sera/features/orders/data/models/order_status.dart';
import 'package:sera/features/orders/data/models/payment_method.dart';
import 'package:sera/features/orders/domain/repositories/order_repository.dart';
import 'package:sera/features/orders/presentation/cubit/admin_order_cubit.dart';

// ============================================================================
// Stub Order
// ============================================================================

Order _stub({String id = 'o1', OrderStatus status = OrderStatus.pending}) {
  return Order(
    id: id,
    orderNumber: 'SR-000001',
    userId: 'u1',
    userName: 'Test User',
    userPhone: '+998901234567',
    items: const [],
    subtotalTiyin: 10000000,
    deliveryFeeTiyin: 2500000,
    discountTiyin: 0,
    totalTiyin: 12500000,
    status: status,
    address: const Address(
      id: '',
      label: 'Test',
      region: 'Qashqadaryo',
      district: 'Qarshi',
      street: 'Test ko\'cha',
      isDefault: false,
    ),
    paymentMethod: PaymentMethod.cash,
    createdAt: '2026-01-01T00:00:00Z',
  );
}

// ============================================================================
// Fake repository
// ============================================================================

class _FakeOrderRepository implements OrderRepository {
  _FakeOrderRepository({this.orders = const [], this.shouldFail = false});

  final List<Order> orders;
  final bool shouldFail;

  @override
  Future<List<Order>> getMyOrders() async => orders;

  @override
  Future<Order> getById(String id) async {
    if (shouldFail) throw Exception('Yuklab bo\'lmadi');
    return orders.firstWhere((o) => o.id == id, orElse: () => _stub(id: id));
  }

  @override
  Future<Order> placeOrder({
    required List<CartItem> items,
    required Address address,
    required PaymentMethod paymentMethod,
    String? promoCode,
    String? notes,
  }) => throw UnimplementedError();

  @override
  Future<void> cancelOrder(String id) async {}

  @override
  Future<List<Order>> getAllOrders() async {
    if (shouldFail) throw Exception('Yuklab bo\'lmadi');
    return orders;
  }

  @override
  Future<Order> updateOrderStatus(String id, OrderStatus status) async {
    if (shouldFail) throw Exception('Yangilab bo\'lmadi');
    return _stub(id: id, status: status);
  }
}

// ============================================================================
// Testlar
// ============================================================================

void main() {
  group('AdminOrderCubit', () {
    // ---- loadAll ----

    blocTest<AdminOrderCubit, AdminOrderState>(
      'loadAll muvaffaqiyat — AdminOrderLoaded emit qiladi',
      build: () => AdminOrderCubit(_FakeOrderRepository(orders: [_stub()])),
      act: (c) => c.loadAll(),
      expect: () => [
        const AdminOrderLoading(),
        isA<AdminOrderLoaded>().having(
          (s) => s.orders.length,
          'orders count',
          1,
        ),
      ],
    );

    blocTest<AdminOrderCubit, AdminOrderState>(
      'loadAll bo\'sh ro\'yxat — AdminOrderLoaded([]) emit qiladi',
      build: () => AdminOrderCubit(_FakeOrderRepository()),
      act: (c) => c.loadAll(),
      expect: () => [
        const AdminOrderLoading(),
        isA<AdminOrderLoaded>().having((s) => s.orders.isEmpty, 'empty', true),
      ],
    );

    blocTest<AdminOrderCubit, AdminOrderState>(
      'loadAll xato — AdminOrderError emit qiladi',
      build: () => AdminOrderCubit(_FakeOrderRepository(shouldFail: true)),
      act: (c) => c.loadAll(),
      expect: () => [const AdminOrderLoading(), isA<AdminOrderError>()],
    );

    // ---- loadDetail ----

    blocTest<AdminOrderCubit, AdminOrderState>(
      'loadDetail muvaffaqiyat — AdminOrderDetailLoaded emit qiladi',
      build: () => AdminOrderCubit(_FakeOrderRepository(orders: [_stub()])),
      act: (c) => c.loadDetail('o1'),
      expect: () => [
        const AdminOrderLoading(),
        isA<AdminOrderDetailLoaded>().having(
          (s) => s.order.id,
          'order id',
          'o1',
        ),
      ],
    );

    blocTest<AdminOrderCubit, AdminOrderState>(
      'loadDetail xato — AdminOrderError emit qiladi',
      build: () => AdminOrderCubit(_FakeOrderRepository(shouldFail: true)),
      act: (c) => c.loadDetail('o1'),
      expect: () => [const AdminOrderLoading(), isA<AdminOrderError>()],
    );

    // ---- updateStatus ----

    blocTest<AdminOrderCubit, AdminOrderState>(
      'updateStatus muvaffaqiyat — AdminOrderDetailLoaded yangi status bilan',
      build: () => AdminOrderCubit(_FakeOrderRepository(orders: [_stub()])),
      act: (c) => c.updateStatus('o1', OrderStatus.confirmed),
      expect: () => [
        const AdminOrderUpdating(),
        isA<AdminOrderDetailLoaded>().having(
          (s) => s.order.status,
          'status',
          OrderStatus.confirmed,
        ),
      ],
    );

    blocTest<AdminOrderCubit, AdminOrderState>(
      'updateStatus xato — AdminOrderError emit qiladi',
      build: () => AdminOrderCubit(_FakeOrderRepository(shouldFail: true)),
      act: (c) => c.updateStatus('o1', OrderStatus.confirmed),
      expect: () => [const AdminOrderUpdating(), isA<AdminOrderError>()],
    );

    // ---- initial state ----

    test('initial state — AdminOrderInitial', () {
      final cubit = AdminOrderCubit(_FakeOrderRepository());
      expect(cubit.state, const AdminOrderInitial());
      addTearDown(cubit.close);
    });
  });
}
