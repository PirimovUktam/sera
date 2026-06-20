// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Banner _$BannerFromJson(Map<String, dynamic> json) => _Banner(
  id: json['id'] as String,
  title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>),
  subtitle: LocalizedText.fromJson(json['subtitle'] as Map<String, dynamic>),
  imageUrl: json['imageUrl'] as String,
  gradientColors: (json['gradientColors'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  linkType: json['linkType'] as String,
  linkId: json['linkId'] as String?,
  linkUrl: json['linkUrl'] as String?,
  isActive: json['isActive'] as bool,
  sortOrder: (json['sortOrder'] as num).toInt(),
  startDate: json['startDate'] as String?,
  endDate: json['endDate'] as String?,
);

Map<String, dynamic> _$BannerToJson(_Banner instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'imageUrl': instance.imageUrl,
  'gradientColors': instance.gradientColors,
  'linkType': instance.linkType,
  'linkId': instance.linkId,
  'linkUrl': instance.linkUrl,
  'isActive': instance.isActive,
  'sortOrder': instance.sortOrder,
  'startDate': instance.startDate,
  'endDate': instance.endDate,
};
