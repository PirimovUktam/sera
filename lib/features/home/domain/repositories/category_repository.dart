import '../../../../core/models/category.dart';

/// Kategoriyalar repository interfeysi.
/// Domain qatlami `material.dart` ni import qilmaydi.
abstract class CategoryRepository {
  /// Faol kategoriyalarni `sort_order` bo'yicha qaytaradi.
  Future<List<Category>> getCategories();
}
