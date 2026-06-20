// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promo_code.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PromoCode _$PromoCodeFromJson(Map<String, dynamic> json) => _PromoCode(
  id: json['id'] as String,
  code: json['code'] as String,
  discountType: json['discountType'] as String,
  discountValueTiyin: (json['discountValueTiyin'] as num).toInt(),
  minOrderTiyin: (json['minOrderTiyin'] as num).toInt(),
  maxUses: (json['maxUses'] as num).toInt(),
  usedCount: (json['usedCount'] as num).toInt(),
  isActive: json['isActive'] as bool,
  expiresAt: json['expiresAt'] as String?,
  maxDiscountTiyin: (json['maxDiscountTiyin'] as num?)?.toInt(),
);

Map<String, dynamic> _$PromoCodeToJson(_PromoCode instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'discountType': instance.discountType,
      'discountValueTiyin': instance.discountValueTiyin,
      'minOrderTiyin': instance.minOrderTiyin,
      'maxUses': instance.maxUses,
      'usedCount': instance.usedCount,
      'isActive': instance.isActive,
      'expiresAt': instance.expiresAt,
      'maxDiscountTiyin': instance.maxDiscountTiyin,
    };
