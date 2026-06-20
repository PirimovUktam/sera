import '../../../../core/models/category.dart';
import '../../domain/repositories/category_repository.dart';

/// Supabase konfiguratsiya qilinmaganda ishlatiladigan xavfsiz fallback.
/// Bo'sh ro'yxat qaytaradi — startup crash bo'lmaydi.
class StubCategoryRepository implements CategoryRepository {
  @override
  Future<List<Category>> getCategories() async => const [];
}
