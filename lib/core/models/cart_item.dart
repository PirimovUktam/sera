import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_item.freezed.dart';
part 'cart_item.g.dart';

/// Savat elementi.
/// productName/productImage — mahsulot o'chirilsa ham savat ko'rinadi.
/// unitPriceTiyin — savatga qo'shilgan paytdagi narx (TIYINDA).
@freezed
abstract class CartItem with _$CartItem {
  const factory CartItem({
    required String id,
    required String productId,
    required String productName,
    required String productImage,
    String? variantId,
    String? variantName,
    required int unitPriceTiyin,
    required int quantity,
    required String categoryId,
  }) = _CartItem;

  factory CartItem.fromJson(Map<String, dynamic> json) =>
      _$CartItemFromJson(json);
}
