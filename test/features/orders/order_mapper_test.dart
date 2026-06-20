import 'package:flutter_test/flutter_test.dart';
import 'package:sera/features/orders/data/datasources/order_mapper.dart';
import 'package:sera/features/orders/data/models/order_status.dart';
import 'package:sera/features/orders/data/models/payment_method.dart';

/// Phase 1 — `OrderMapper` (Supabase qatori → domain Order) sof testi.
/// Supabase SDK'siz, soxta Map'lar bilan ishlaydi.
void main() {
  Map<String, dynamic> baseRow() => {
    'id': 'o1',
    'order_number': 'SR-000001',
    'user_id': 'u1',
    'user_name': 'Aziz',
    'user_phone': '+998901234567',
    'subtotal_tiyin': 8900000,
    'delivery_fee_tiyin': 2500000,
    'discount_tiyin': 0,
    'total_tiyin': 11400000,
    'status': 'pending',
    'address': {
      'id': 'a1',
      'label': 'Uy',
      'region': 'Qashqadaryo',
      'district': 'Qarshi',
      'street': 'Mustaqillik 1',
      'isDefault': true,
    },
    'payment_method': 'cash',
    'promo_code': null,
    'notes': 'Tezroq yetkazing',
    'created_at': '2026-01-01T10:00:00Z',
    'delivered_at': null,
    'order_items': [
      {
        'id': 'oi1',
        'product_id': 'p1',
        'product_name': 'Hydra Glow',
        'product_image': 'https://example.com/a.jpg',
        'variant_id': 'v30',
        'variant_name': '30 ml',
        'unit_price_tiyin': 8900000,
        'quantity': 1,
        'category_id': 'c1',
      },
    ],
  };

  group('OrderMapper.order', () {
    test('asosiy maydonlarni to\'g\'ri map qiladi', () {
      final o = OrderMapper.order(baseRow());

      expect(o.id, 'o1');
      expect(o.orderNumber, 'SR-000001');
      expect(o.userId, 'u1');
      expect(o.userName, 'Aziz');
      expect(o.userPhone, '+998901234567');
      expect(o.subtotalTiyin, 8900000);
      expect(o.deliveryFeeTiyin, 2500000);
      expect(o.discountTiyin, 0);
      expect(o.totalTiyin, 11400000);
      expect(o.status, OrderStatus.pending);
      expect(o.paymentMethod, PaymentMethod.cash);
      expect(o.notes, 'Tezroq yetkazing');
      expect(o.createdAt, '2026-01-01T10:00:00Z');
      expect(o.deliveredAt, isNull);
    });

    test('address jsonb domain Address ga map qilinadi', () {
      final o = OrderMapper.order(baseRow());
      expect(o.address.region, 'Qashqadaryo');
      expect(o.address.district, 'Qarshi');
      expect(o.address.street, 'Mustaqillik 1');
      expect(o.address.isDefault, isTrue);
    });

    test('order_items domain CartItem ga (snapshot) map qilinadi', () {
      final o = OrderMapper.order(baseRow());
      expect(o.items.length, 1);
      final item = o.items.first;
      expect(item.productId, 'p1');
      expect(item.productName, 'Hydra Glow');
      expect(item.variantId, 'v30');
      expect(item.variantName, '30 ml');
      expect(item.unitPriceTiyin, 8900000);
      expect(item.quantity, 1);
    });

    test('barcha status qiymatlari to\'g\'ri parse qilinadi', () {
      for (final entry in {
        'pending': OrderStatus.pending,
        'confirmed': OrderStatus.confirmed,
        'processing': OrderStatus.processing,
        'shipped': OrderStatus.shipped,
        'delivering': OrderStatus.delivering,
        'delivered': OrderStatus.delivered,
        'cancelled': OrderStatus.cancelled,
      }.entries) {
        final row = baseRow()..['status'] = entry.key;
        expect(OrderMapper.order(row).status, entry.value);
      }
    });

    test('card_transfer to\'lov usuli to\'g\'ri parse qilinadi', () {
      final row = baseRow()..['payment_method'] = 'card_transfer';
      expect(OrderMapper.order(row).paymentMethod, PaymentMethod.cardTransfer);
    });

    test('noma\'lum status fallback pending ga tushadi', () {
      final row = baseRow()..['status'] = 'unknown_status';
      expect(OrderMapper.order(row).status, OrderStatus.pending);
    });

    test('order_items yo\'q bo\'lsa bo\'sh ro\'yxat, crash yo\'q', () {
      final row = baseRow()..remove('order_items');
      final o = OrderMapper.order(row);
      expect(o.items, isEmpty);
    });

    test('bigint string sifatida kelsa tolerant parse qilinadi', () {
      final row = baseRow()..['total_tiyin'] = '11400000';
      expect(OrderMapper.order(row).totalTiyin, 11400000);
    });
  });

  group('OrderMapper.orders', () {
    test('qatorlar ro\'yxatini Order ro\'yxatiga aylantiradi', () {
      final list = OrderMapper.orders([baseRow(), baseRow()..['id'] = 'o2']);
      expect(list.map((o) => o.id), ['o1', 'o2']);
    });
  });
}
