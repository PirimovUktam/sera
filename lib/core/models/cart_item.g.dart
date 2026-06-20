// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CartItem _$CartItemFromJson(Map<String, dynamic> json) => _CartItem(
  id: json['id'] as String,
  productId: json['productId'] as String,
  productName: json['productName'] as String,
  productImage: json['productImage'] as String,
  variantId: json['variantId'] as String?,
  variantName: json['variantName'] as String?,
  unitPriceTiyin: (json['unitPriceTiyin'] as num).toInt(),
  quantity: (json['quantity'] as num).toInt(),
  categoryId: json['categoryId'] as String,
);

Map<String, dynamic> _$CartItemToJson(_CartItem instance) => <String, dynamic>{
  'id': instance.id,
  'productId': instance.productId,
  'productName': instance.productName,
  'productImage': instance.productImage,
  'variantId': instance.variantId,
  'variantName': instance.variantName,
  'unitPriceTiyin': instance.unitPriceTiyin,
  'quantity': instance.quantity,
  'categoryId': instance.categoryId,
};
