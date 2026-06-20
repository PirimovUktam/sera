import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/repositories/supabase_auth_repository.dart';
import '../../features/auth/data/repositories/unconfigured_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/banner/data/repositories/banner_repository_impl.dart';
import '../../features/banner/data/repositories/supabase_banner_repository.dart';
import '../../features/banner/domain/repositories/banner_repository.dart';
import '../../features/cart/data/repositories/hive_cart_repository.dart';
import '../../features/cart/domain/repositories/cart_repository.dart';
import '../../features/home/data/repositories/stub_category_repository.dart';
import '../../features/home/data/repositories/supabase_category_repository.dart';
import '../../features/home/domain/repositories/category_repository.dart';
import '../../features/orders/data/datasources/order_remote_data_source.dart';
import '../../features/orders/data/repositories/stub_order_repository.dart';
import '../../features/orders/data/repositories/supabase_order_repository.dart';
import '../../features/orders/domain/repositories/order_repository.dart';
import '../../features/product/data/datasources/product_remote_data_source.dart';
import '../../features/product/data/repositories/stub_product_repository.dart';
import '../../features/product/data/repositories/supabase_product_repository.dart';
import '../../features/product/domain/repositories/product_repository.dart';
import '../../features/promo/data/repositories/stub_promo_repository.dart';
import '../../features/promo/data/repositories/supabase_promo_repository.dart';
import '../../features/promo/domain/repositories/promo_repository.dart';
import '../config/supabase_config.dart';
import '../network/api_client.dart';
import '../services/storage_service.dart';

/// Global Service Locator.
/// Qisqartirib `sl` deb ataladi (BLoC dunyosida shu konvensiya keng tarqalgan).
final GetIt sl = GetIt.instance;

/// Ilova ishga tushganda main.dart dan chaqiriladi.
Future<void> setupServiceLocator() async {
  // ---- Servislar ----
  final storage = await StorageService.create();
  sl.registerSingleton<StorageService>(storage);

  // ApiClient — auth tokenni har bir requestga StorageService dan oladi.
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(tokenProvider: () => sl<StorageService>().authToken),
  );

  // ---- Repositorylar ----
  // Hozir asosan stublar; Cart esa allaqachon Hive bilan ishlaydi.
  // Keyinroq qolganlari Dio + Retrofit datasource'lar bilan almashtiriladi.
  // Auth — Supabase konfiguratsiya qilingan bo'lsa real repository, aks holda
  // xavfsiz fallback (startup crash'ning oldini oladi, unauthenticated holat).
  sl.registerLazySingleton<AuthRepository>(
    () => SupabaseConfig.isConfigured
        ? SupabaseAuthRepository(Supabase.instance.client)
        : UnconfiguredAuthRepository(),
  );
  // Product — Supabase konfiguratsiya qilingan bo'lsa real katalog, aks holda
  // bo'sh stub (kalitlarsiz dev/test ishga tushishni buzmaydi — auth bilan
  // bir xil naqsh).
  sl.registerLazySingleton<ProductRepository>(
    () => SupabaseConfig.isConfigured
        ? SupabaseProductRepository(
            SupabaseProductDataSource(Supabase.instance.client),
          )
        : StubProductRepository(),
  );
  sl.registerLazySingleton<BannerRepository>(
    () => SupabaseConfig.isConfigured
        ? SupabaseBannerRepository(Supabase.instance.client)
        : BannerRepositoryImpl(),
  );
  // Category — Supabase konfiguratsiya qilingan bo'lsa real repository,
  // aks holda bo'sh stub (kalitlarsiz dev/test ishga tushishni buzmaydi).
  sl.registerLazySingleton<CategoryRepository>(
    () => SupabaseConfig.isConfigured
        ? SupabaseCategoryRepository(Supabase.instance.client)
        : StubCategoryRepository(),
  );
  sl.registerLazySingleton<CartRepository>(() => HiveCartRepository(sl()));
  // Order — Supabase konfiguratsiya qilingan bo'lsa real repository (place_order
  // RPC orqali), aks holda stub (kalitlarsiz dev/test ishga tushishni buzmaydi).
  sl.registerLazySingleton<OrderRepository>(
    () => SupabaseConfig.isConfigured
        ? SupabaseOrderRepository(
            SupabaseOrderDataSource(Supabase.instance.client),
          )
        : StubOrderRepository(),
  );
  // Promo — Supabase konfiguratsiya qilingan bo'lsa validate_promo RPC'ga
  // ulanadi. Aks holda stub (konfiguratsiyasiz dev/test).
  sl.registerLazySingleton<PromoRepository>(
    () => SupabaseConfig.isConfigured
        ? SupabasePromoRepository(Supabase.instance.client)
        : StubPromoRepository(),
  );
}
