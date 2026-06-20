import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/models/address.dart';
import 'package:sera/core/models/cart_item.dart';
import 'package:sera/features/checkout/presentation/cubit/checkout_cubit.dart';
import 'package:sera/features/orders/data/models/order.dart';
import 'package:sera/features/orders/data/models/order_status.dart';
import 'package:sera/features/orders/data/models/payment_method.dart';
import 'package:sera/features/orders/domain/repositories/order_repository.dart';

/// In-memory fake — buyurtma yaratishni simulyatsiya qiladi.
class _FakeOrderRepository implements OrderRepository {
  bool shouldFail = false;
  int placeCallCount = 0;

  @override
  Future<Order> placeOrder({
    required List<CartItem> items,
    required Address address,
    required PaymentMethod paymentMethod,
    String? promoCode,
    String? notes,
  }) async {
    placeCallCount++;
    if (shouldFail) {
      throw Exception('placeOrder failed');
    }
    return Order(
      id: 'order_$placeCallCount',
      orderNumber: 'SR-$placeCallCount',
      userId: 'u1',
      userName: 'Test',
      userPhone: '+998900000000',
      items: items,
      subtotalTiyin: 1000000,
      deliveryFeeTiyin: 2500000,
      discountTiyin: 0,
      totalTiyin: 3500000,
      status: OrderStatus.pending,
      address: address,
      paymentMethod: paymentMethod,
      createdAt: '2026-01-01T00:00:00Z',
    );
  }

  @override
  Future<List<Order>> getMyOrders() async => const [];

  @override
  Future<Order> getById(String id) => throw UnimplementedError();

  @override
  Future<void> cancelOrder(String id) => throw UnimplementedError();

  @override
  Future<List<Order>> getAllOrders() async => const [];

  @override
  Future<Order> updateOrderStatus(String id, OrderStatus status) =>
      throw UnimplementedError();
}

const _address = Address(
  id: 'a1',
  label: 'Uy',
  region: 'Qashqadaryo',
  district: 'Qarshi',
  street: 'Mustaqillik 1',
  isDefault: true,
);

const _items = [
  CartItem(
    id: 'p1_v1',
    productId: 'p1',
    productName: 'Krem',
    productImage: '',
    variantId: 'v1',
    variantName: '50 ml',
    unitPriceTiyin: 1000000,
    quantity: 1,
    categoryId: 'cat1',
  ),
];

void main() {
  group('CheckoutCubit L7 — lifecycle', () {
    test('yangi instans har doim CheckoutInitial bilan boshlanadi '
        '(route-scope simulyatsiyasi)', () {
      final cubit = CheckoutCubit(_FakeOrderRepository());
      expect(cubit.state, isA<CheckoutInitial>());
    });

    test(
      'placeOrder muvaffaqiyatda CheckoutSuccess(order) emit qiladi',
      () async {
        final cubit = CheckoutCubit(_FakeOrderRepository());
        await cubit.placeOrder(
          items: _items,
          address: _address,
          paymentMethod: PaymentMethod.cash,
        );
        expect(cubit.state, isA<CheckoutSuccess>());
        expect((cubit.state as CheckoutSuccess).order.orderNumber, 'SR-1');
      },
    );

    test('placeOrder xatoda CheckoutError emit qiladi', () async {
      final repo = _FakeOrderRepository()..shouldFail = true;
      final cubit = CheckoutCubit(repo);
      await cubit.placeOrder(
        items: _items,
        address: _address,
        paymentMethod: PaymentMethod.cash,
      );
      expect(cubit.state, isA<CheckoutError>());
    });

    test(
      'reset() CheckoutSuccess dan keyin CheckoutInitial ga qaytaradi',
      () async {
        final cubit = CheckoutCubit(_FakeOrderRepository());
        await cubit.placeOrder(
          items: _items,
          address: _address,
          paymentMethod: PaymentMethod.cash,
        );
        expect(cubit.state, isA<CheckoutSuccess>());

        cubit.reset();
        expect(cubit.state, isA<CheckoutInitial>());
      },
    );

    test(
      'ikkita alohida instans state ulashmaydi (stale state yo\'q)',
      () async {
        // 1-sessiya: buyurtma beradi va CheckoutSuccess da qoladi.
        final session1 = CheckoutCubit(_FakeOrderRepository());
        await session1.placeOrder(
          items: _items,
          address: _address,
          paymentMethod: PaymentMethod.cash,
        );
        expect(session1.state, isA<CheckoutSuccess>());

        // 2-sessiya: route qayta ochilganda yangi cubit yaratiladi.
        // Eski success state'iga bog'liq EMAS — toza boshlanadi.
        final session2 = CheckoutCubit(_FakeOrderRepository());
        expect(session2.state, isA<CheckoutInitial>());
      },
    );
  });
}
