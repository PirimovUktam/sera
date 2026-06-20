import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_variant.freezed.dart';
part 'product_variant.g.dart';

/// Mahsulot varianti (hajm bo'yicha).
/// Narxlar TIYINDA (int). 1 so'm = 100 tiyin.
@freezed
abstract class ProductVariant with _$ProductVariant {
  const factory ProductVariant({
    required String id,
    required int volumeMl,
    required int priceTiyin,
    int? discountPriceTiyin,
    required int stock,
  }) = _ProductVariant;

  factory ProductVariant.fromJson(Map<String, dynamic> json) =>
      _$ProductVariantFromJson(json);
}
