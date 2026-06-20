import '../../domain/repositories/product_repository.dart';
import '../models/product.dart';

class StubProductRepository implements ProductRepository {
  @override
  Future<List<Product>> getFeatured() async => const [];

  @override
  Future<List<Product>> getNewArrivals() async => const [];

  @override
  Future<List<Product>> getDiscounted() async => const [];

  @override
  Future<Product> getById(String id) {
    throw UnimplementedError();
  }

  @override
  Future<({List<Product> items, bool hasMore})> getByCategory({
    required String categoryId,
    required int page,
    int pageSize = 20,
  }) async {
    return (items: <Product>[], hasMore: false);
  }

  @override
  Future<List<Product>> search(String query) async => const [];

  @override
  Future<List<Product>> getByIds(List<String> ids) async => const [];
}
