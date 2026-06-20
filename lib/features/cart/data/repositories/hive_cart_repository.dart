import '../../../../core/models/cart_item.dart';
import '../../../../core/models/promo_code.dart';
import '../../../../core/services/storage_service.dart';
import '../../domain/repositories/cart_repository.dart';

/// Savatni Hive (StorageService) orqali saqlovchi repository.
/// Promokod tekshiruvi hozir stub — keyinroq backend bilan ulanadi.
class HiveCartRepository implements CartRepository {
  HiveCartRepository(this._storage);

  final StorageService _storage;

  @override
  Future<List<CartItem>> getItems() async => _storage.getCartItems();

  @override
  Future<void> saveItems(List<CartItem> items) => _storage.saveCartItems(items);

  @override
  Future<void> clear() => _storage.clearCart();

  @override
  Future<PromoCode?> findPromoCode(String code) async => null;
}
