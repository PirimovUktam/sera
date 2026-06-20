import '../../data/models/product.dart';

/// Mahsulot va bosh sahifa ma'lumotlari uchun repository.
/// Home ekrani ham shu repositoryni ishlatadi (featured / new / discounted).
abstract class ProductRepository {
  Future<List<Product>> getFeatured();
  Future<List<Product>> getNewArrivals();
  Future<List<Product>> getDiscounted();

  Future<Product> getById(String id);

  /// Berilgan ID ro'yxati bo'yicha mahsulotlarni yuklaydi.
  /// Sevimlilar sahifasi uchun ishlatiladi.
  /// Topilmagan ID'lar natijadan tashlab yuboriladi (xato emas).
  Future<List<Product>> getByIds(List<String> ids);

  Future<({List<Product> items, bool hasMore})> getByCategory({
    required String categoryId,
    required int page,
    int pageSize = 20,
  });
  Future<List<Product>> search(String query);
}
