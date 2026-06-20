// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Review _$ReviewFromJson(Map<String, dynamic> json) => _Review(
  id: json['id'] as String,
  userId: json['userId'] as String,
  userName: json['userName'] as String,
  productId: json['productId'] as String,
  rating: (json['rating'] as num).toDouble(),
  comment: json['comment'] as String,
  images: (json['images'] as List<dynamic>).map((e) => e as String).toList(),
  isVerifiedPurchase: json['isVerifiedPurchase'] as bool,
  isApproved: json['isApproved'] as bool,
  createdAt: json['createdAt'] as String,
);

Map<String, dynamic> _$ReviewToJson(_Review instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'userName': instance.userName,
  'productId': instance.productId,
  'rating': instance.rating,
  'comment': instance.comment,
  'images': instance.images,
  'isVerifiedPurchase': instance.isVerifiedPurchase,
  'isApproved': instance.isApproved,
  'createdAt': instance.createdAt,
};
