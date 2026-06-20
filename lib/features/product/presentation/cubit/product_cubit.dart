import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product.dart';
import '../../domain/repositories/product_repository.dart';

part 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  ProductCubit(this._repository) : super(const ProductInitial());

  final ProductRepository _repository;

  // Pagination uchun ichki holat — UI ga chiqarilmaydi.
  int _page = 0;
  static const _pageSize = 20;

  Future<void> loadProductDetail(String id) async {
    emit(const ProductLoading());
    try {
      final product = await _repository.getById(id);
      emit(ProductDetailLoaded(product));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> loadCategoryProducts(String categoryId, {int page = 1}) async {
    emit(const ProductLoading());
    try {
      _page = page;
      final result = await _repository.getByCategory(
        categoryId: categoryId,
        page: _page,
        pageSize: _pageSize,
      );
      emit(ProductsLoaded(result.items, result.hasMore));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> searchProducts(String query) async {
    emit(const ProductLoading());
    try {
      final list = await _repository.search(query);
      emit(ProductsLoaded(list, false));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  /// Joriy kategoriya uchun keyingi sahifani yuklash.
  /// Hozirgi state `ProductsLoaded` bo'lishi va `hasMore == true` bo'lishi shart.
  ///
  /// Xatolik bo'lsa: joriy ro'yxat saqlanadi (state o'zgarmaydi) va `_page`
  /// oshmaydi — keyingi urinish o'sha sahifani qaytadan so'raydi (off-by-one
  /// yo'q). Bitta ham qo'shimcha emit qilinmaydi (L2: error miltillashi yo'q).
  Future<void> loadMore(String categoryId) async {
    final current = state;
    if (current is! ProductsLoaded || !current.hasMore) return;

    final nextPage = _page + 1;
    try {
      final result = await _repository.getByCategory(
        categoryId: categoryId,
        page: nextPage,
        pageSize: _pageSize,
      );
      // Faqat muvaffaqiyatdan keyin sahifani oshiramiz.
      _page = nextPage;
      emit(
        ProductsLoaded([...current.products, ...result.items], result.hasMore),
      );
    } catch (_) {
      // Pagination xatosi — joriy ro'yxatni o'zgarishsiz qoldiramiz.
      // `_page` oshmadi, shuning uchun keyingi urinish o'sha sahifani so'raydi.
    }
  }
}
