import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/models/localized_text.dart';
import 'product_variant.dart';

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,
    required LocalizedText name,
    required LocalizedText description,
    required LocalizedText shortDescription,
    required String categoryId,
    String? subcategoryId,
    required List<String> images,
    required List<ProductVariant> variants,
    required List<LocalizedText> ingredients,
    required List<LocalizedText> skinTypes,
    required double rating,
    required int reviewCount,
    required bool isNew,
    required bool isFeatured,
    required bool isActive,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
}
