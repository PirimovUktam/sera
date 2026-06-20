// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Order _$OrderFromJson(Map<String, dynamic> json) => _Order(
  id: json['id'] as String,
  orderNumber: json['orderNumber'] as String,
  userId: json['userId'] as String,
  userName: json['userName'] as String,
  userPhone: json['userPhone'] as String,
  items: (json['items'] as List<dynamic>)
      .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  subtotalTiyin: (json['subtotalTiyin'] as num).toInt(),
  deliveryFeeTiyin: (json['deliveryFeeTiyin'] as num).toInt(),
  discountTiyin: (json['discountTiyin'] as num).toInt(),
  totalTiyin: (json['totalTiyin'] as num).toInt(),
  status: $enumDecode(_$OrderStatusEnumMap, json['status']),
  address: Address.fromJson(json['address'] as Map<String, dynamic>),
  paymentMethod: $enumDecode(_$PaymentMethodEnumMap, json['paymentMethod']),
  promoCode: json['promoCode'] as String?,
  notes: json['notes'] as String?,
  createdAt: json['createdAt'] as String,
  deliveredAt: json['deliveredAt'] as String?,
);

Map<String, dynamic> _$OrderToJson(_Order instance) => <String, dynamic>{
  'id': instance.id,
  'orderNumber': instance.orderNumber,
  'userId': instance.userId,
  'userName': instance.userName,
  'userPhone': instance.userPhone,
  'items': instance.items,
  'subtotalTiyin': instance.subtotalTiyin,
  'deliveryFeeTiyin': instance.deliveryFeeTiyin,
  'discountTiyin': instance.discountTiyin,
  'totalTiyin': instance.totalTiyin,
  'status': _$OrderStatusEnumMap[instance.status]!,
  'address': instance.address,
  'paymentMethod': _$PaymentMethodEnumMap[instance.paymentMethod]!,
  'promoCode': instance.promoCode,
  'notes': instance.notes,
  'createdAt': instance.createdAt,
  'deliveredAt': instance.deliveredAt,
};

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.confirmed: 'confirmed',
  OrderStatus.processing: 'processing',
  OrderStatus.shipped: 'shipped',
  OrderStatus.delivering: 'delivering',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.cash: 'cash',
  PaymentMethod.payme: 'payme',
  PaymentMethod.click: 'click',
  PaymentMethod.cardTransfer: 'card_transfer',
};
