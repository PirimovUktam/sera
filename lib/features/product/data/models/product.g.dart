// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Product _$ProductFromJson(Map<String, dynamic> json) => _Product(
  id: json['id'] as String,
  name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
  description: LocalizedText.fromJson(
    json['description'] as Map<String, dynamic>,
  ),
  shortDescription: LocalizedText.fromJson(
    json['shortDescription'] as Map<String, dynamic>,
  ),
  categoryId: json['categoryId'] as String,
  subcategoryId: json['subcategoryId'] as String?,
  images: (json['images'] as List<dynamic>).map((e) => e as String).toList(),
  variants: (json['variants'] as List<dynamic>)
      .map((e) => ProductVariant.fromJson(e as Map<String, dynamic>))
      .toList(),
  ingredients: (json['ingredients'] as List<dynamic>)
      .map((e) => LocalizedText.fromJson(e as Map<String, dynamic>))
      .toList(),
  skinTypes: (json['skinTypes'] as List<dynamic>)
      .map((e) => LocalizedText.fromJson(e as Map<String, dynamic>))
      .toList(),
  rating: (json['rating'] as num).toDouble(),
  reviewCount: (json['reviewCount'] as num).toInt(),
  isNew: json['isNew'] as bool,
  isFeatured: json['isFeatured'] as bool,
  isActive: json['isActive'] as bool,
);

Map<String, dynamic> _$ProductToJson(_Product instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'shortDescription': instance.shortDescription,
  'categoryId': instance.categoryId,
  'subcategoryId': instance.subcategoryId,
  'images': instance.images,
  'variants': instance.variants,
  'ingredients': instance.ingredients,
  'skinTypes': instance.skinTypes,
  'rating': instance.rating,
  'reviewCount': instance.reviewCount,
  'isNew': instance.isNew,
  'isFeatured': instance.isFeatured,
  'isActive': instance.isActive,
};
