import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/repositories/banner_repository.dart';
import '../datasources/banner_mapper.dart';
import '../models/banner.dart' as app;

/// `BannerRepository` ning Supabase implementatsiyasi.
///
/// Foydalanuvchi: `getActiveBanners()` — faqat aktiv bannerlar.
/// Admin: `getAllBanners()`, `createBanner()`, `updateBanner()`, `deleteBanner()`.
class SupabaseBannerRepository implements BannerRepository {
  SupabaseBannerRepository(this._client);

  final SupabaseClient _client;

  static const String _table = 'banners';

  // ------------------------------------------------------------------ read --

  @override
  Future<List<app.Banner>> getActiveBanners() async {
    try {
      final rows = await _client
          .from(_table)
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);
      return BannerMapper.banners(rows);
    } on PostgrestException catch (e) {
      throw Exception("Bannerlarni yuklab bo'lmadi: ${e.message}");
    } catch (_) {
      throw Exception(
        "Tarmoq xatosi. Internetni tekshirib, qayta urinib ko'ring.",
      );
    }
  }

  @override
  Future<List<app.Banner>> getAllBanners() async {
    try {
      final rows = await _client
          .from(_table)
          .select()
          .order('sort_order', ascending: true);
      return BannerMapper.banners(rows);
    } on PostgrestException catch (e) {
      throw Exception("Bannerlarni yuklab bo'lmadi: ${e.message}");
    } catch (_) {
      throw Exception(
        "Tarmoq xatosi. Internetni tekshirib, qayta urinib ko'ring.",
      );
    }
  }

  // ----------------------------------------------------------------- write --

  @override
  Future<app.Banner> createBanner(BannerInput input) async {
    try {
      final row = await _client
          .from(_table)
          .insert(input.toRow())
          .select()
          .single();
      return BannerMapper.banner(row);
    } on PostgrestException catch (e) {
      throw Exception("Banner yaratib bo'lmadi: ${e.message}");
    } catch (_) {
      throw Exception(
        "Tarmoq xatosi. Internetni tekshirib, qayta urinib ko'ring.",
      );
    }
  }

  @override
  Future<app.Banner> updateBanner(String id, BannerInput input) async {
    try {
      final row = await _client
          .from(_table)
          .update(input.toRow())
          .eq('id', id)
          .select()
          .single();
      return BannerMapper.banner(row);
    } on PostgrestException catch (e) {
      throw Exception("Bannerni yangilab bo'lmadi: ${e.message}");
    } catch (_) {
      throw Exception(
        "Tarmoq xatosi. Internetni tekshirib, qayta urinib ko'ring.",
      );
    }
  }

  @override
  Future<void> deleteBanner(String id) async {
    try {
      await _client.from(_table).delete().eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception("Bannerni o'chirib bo'lmadi: ${e.message}");
    } catch (_) {
      throw Exception(
        "Tarmoq xatosi. Internetni tekshirib, qayta urinib ko'ring.",
      );
    }
  }
}
