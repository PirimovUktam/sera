import '../../domain/repositories/banner_repository.dart';
import '../models/banner.dart' as app;

/// Banner repository stub implementatsiyasi (konfiguratsiyasiz muhit uchun).
/// Barcha metodlar bo'sh/xato qaytaradi — real foydalanuvchi bu repo'ni
/// olmaydi (faqat SupabaseBannerRepository ishlatiladi).
class BannerRepositoryImpl implements BannerRepository {
  BannerRepositoryImpl();

  @override
  Future<List<app.Banner>> getActiveBanners() async => const [];

  @override
  Future<List<app.Banner>> getAllBanners() async => const [];

  @override
  Future<app.Banner> createBanner(BannerInput input) async {
    throw UnsupportedError(
      'Stub: Supabase konfiguratsiyasiz banner yaratib bo\'lmaydi',
    );
  }

  @override
  Future<app.Banner> updateBanner(String id, BannerInput input) async {
    throw UnsupportedError(
      'Stub: Supabase konfiguratsiyasiz banner yangilab bo\'lmaydi',
    );
  }

  @override
  Future<void> deleteBanner(String id) async {
    throw UnsupportedError(
      'Stub: Supabase konfiguratsiyasiz banner o\'chirib bo\'lmaydi',
    );
  }
}
