import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/models/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_mapper.dart';

/// `CategoryRepository` ning Supabase implementatsiyasi.
///
/// Faqat `is_active = true` kategoriyalarni `sort_order` bo'yicha yuklaydi.
/// Xatolar o'zbekcha xabarga aylantiriladi (CategoryCubit Error state'da
/// ko'rsatadi).
class SupabaseCategoryRepository implements CategoryRepository {
  SupabaseCategoryRepository(this._client);

  final SupabaseClient _client;

  static const String _table = 'categories';

  @override
  Future<List<Category>> getCategories() async {
    try {
      final rows = await _client
          .from(_table)
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);
      return CategoryMapper.categories(rows);
    } on PostgrestException catch (e) {
      throw Exception("Kategoriyalarni yuklab bo'lmadi: ${e.message}");
    } catch (_) {
      throw Exception(
        "Tarmoq xatosi. Internetni tekshirib, qayta urinib ko'ring.",
      );
    }
  }
}
