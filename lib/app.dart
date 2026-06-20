import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/di/service_locator.dart';
import 'core/localization/locale_cubit.dart';
import 'core/router/app_router.dart';
import 'core/router/go_router_refresh_stream.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/banner/domain/repositories/banner_repository.dart';
import 'features/banner/presentation/cubit/banner_cubit.dart';
import 'features/cart/domain/repositories/cart_repository.dart';
import 'features/cart/presentation/cubit/cart_cubit.dart';
import 'features/favorites/presentation/cubit/favorites_cubit.dart';
import 'features/home/domain/repositories/category_repository.dart';
import 'features/home/presentation/cubit/category_cubit.dart';
import 'features/home/presentation/cubit/home_cubit.dart';
import 'features/orders/domain/repositories/order_repository.dart';
import 'features/orders/presentation/cubit/orders_cubit.dart';
import 'features/product/domain/repositories/product_repository.dart';
import 'features/product/presentation/cubit/product_cubit.dart';
import 'features/promo/domain/repositories/promo_repository.dart';
import 'l10n/app_localizations.dart';

class SeraApp extends StatefulWidget {
  const SeraApp({super.key});

  @override
  State<SeraApp> createState() => _SeraAppState();
}

class _SeraAppState extends State<SeraApp> {
  // AuthCubit State darajasida saqlanadi: router uning streamiga obuna bo'lishi
  // va biz uning lifecycle'ini explicit boshqarishimiz uchun.
  late final AuthCubit _authCubit;
  late final GoRouterRefreshStream _refreshStream;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authCubit = AuthCubit(sl<AuthRepository>())..checkAuth();
    _refreshStream = GoRouterRefreshStream(_authCubit.stream);
    _router = buildAppRouter(refreshListenable: _refreshStream);
  }

  @override
  void dispose() {
    _refreshStream.dispose();
    _authCubit.close();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Bizning State'da yaratilgan AuthCubit'ni reuse qilamiz.
        BlocProvider<AuthCubit>.value(value: _authCubit),
        BlocProvider(create: (_) => HomeCubit(sl<ProductRepository>())),
        BlocProvider(create: (_) => BannerCubit(sl<BannerRepository>())),
        BlocProvider(
          create: (_) =>
              CategoryCubit(sl<CategoryRepository>())..loadCategories(),
        ),
        BlocProvider(create: (_) => ProductCubit(sl<ProductRepository>())),
        BlocProvider(
          create: (_) =>
              CartCubit(sl<CartRepository>(), sl<PromoRepository>())..load(),
        ),
        BlocProvider(create: (_) => OrdersCubit(sl<OrderRepository>())),
        BlocProvider(
          create: (_) => FavoritesCubit(sl<StorageService>())..loadFavorites(),
        ),
        BlocProvider(create: (_) => LocaleCubit(sl<StorageService>())),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp.router(
            title: 'Sera',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            routerConfig: _router,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('uz'), Locale('ru')],
            locale: locale,
          );
        },
      ),
    );
  }
}
