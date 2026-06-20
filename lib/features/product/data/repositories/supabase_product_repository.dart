import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/product.dart';

/// `ProductRepository` ning Supabase implementatsiyasi.
///
/// Clean Architecture: presentation (HomeCubit / ProductCubit) faqat
/// `ProductRepository` interfeysiga bog'langan — bu klass interfeysni
/// o'zgartirmasdan real ma'lumot bilan to'ldiradi.
///
/// Xatolar foydalanuvchiga tushunarli o'zbekcha xabarga aylantiriladi
/// (cubitlar `e.toString()` ni Error state'da ko'rsatadi).
class SupabaseProductRepository implements ProductRepository {
  SupabaseProductRepository(this._remote);

  final ProductRemoteDataSource _remote;

  @override
  Future<List<Product>> getFeatured() =>
      _guardList(() => _remote.fetchFeatured());

  @override
  Future<List<Product>> getNewArrivals() =>
      _guardList(() => _remote.fetchNewArrivals());

  @override
  Future<List<Product>> getDiscounted() =>
      _guardList(() => _remote.fetchDiscounted());

  @override
  Future<Product> getById(String id) async {
    return _guard(() async {
      final product = await _remote.fetchById(id);
      if (product == null) {
        throw const _CatalogException('Mahsulot topilmadi');
      }
      return product;
    });
  }

  @override
  Future<({List<Product> items, bool hasMore})> getByCategory({
    required String categoryId,
    required int page,
    int pageSize = 20,
  }) {
    return _guard(
      () => _remote.fetchByCategory(
        categoryId: categoryId,
        page: page,
        pageSize: pageSize,
      ),
    );
  }

  @override
  Future<List<Product>> search(String query) =>
      _guardList(() => _remote.search(query));

  @override
  Future<List<Product>> getByIds(List<String> ids) =>
      _guardList(() => _remote.fetchByIds(ids));

  // ---- error mapping ----

  Future<List<Product>> _guardList(Future<List<Product>> Function() op) =>
      _guard(op);

  /// Supabase/tarmoq xatolarini o'zbekcha xabarli `_CatalogException` ga
  /// aylantiradi. Cubitlar buni Error state'da ko'rsatadi.
  Future<T> _guard<T>(Future<T> Function() op) async {
    try {
      return await op();
    } on _CatalogException {
      rethrow;
    } on PostgrestException catch (e) {
      throw _CatalogException("Ma'lumotni yuklab bo'lmadi: ${e.message}");
    } catch (_) {
      throw const _CatalogException(
        "Tarmoq xatosi. Internetni tekshirib, qayta urinib ko'ring.",
      );
    }
  }
}

/// Katalog qatlamining ichki xato turi (foydalanuvchiga ko'rsatiladigan
/// o'zbekcha xabar bilan).
class _CatalogException implements Exception {
  const _CatalogException(this.message);
  final String message;

  @override
  String toString() => message;
}
