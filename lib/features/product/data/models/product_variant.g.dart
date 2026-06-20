// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_variant.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductVariant _$ProductVariantFromJson(Map<String, dynamic> json) =>
    _ProductVariant(
      id: json['id'] as String,
      volumeMl: (json['volumeMl'] as num).toInt(),
      priceTiyin: (json['priceTiyin'] as num).toInt(),
      discountPriceTiyin: (json['discountPriceTiyin'] as num?)?.toInt(),
      stock: (json['stock'] as num).toInt(),
    );

Map<String, dynamic> _$ProductVariantToJson(_ProductVariant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'volumeMl': instance.volumeMl,
      'priceTiyin': instance.priceTiyin,
      'discountPriceTiyin': instance.discountPriceTiyin,
      'stock': instance.stock,
    };
