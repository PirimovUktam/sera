import '../../../../core/models/cart_item.dart';
import '../../../../core/models/promo_code.dart';

/// Savatni boshqaruvchi repository.
/// Lokal saqlash (Hive) shu yerda yashiringan.
abstract class CartRepository {
  Future<List<CartItem>> getItems();
  Future<void> saveItems(List<CartItem> items);
  Future<void> clear();
  Future<PromoCode?> findPromoCode(String code);
}
