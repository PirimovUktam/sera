import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/pages/admin_banner_form_page.dart';
import '../../features/admin/presentation/pages/admin_banners_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard.dart';
import '../../features/admin/presentation/pages/admin_order_detail.dart';
import '../../features/admin/presentation/pages/admin_orders.dart';
import '../../features/admin/presentation/pages/admin_product_form.dart';
import '../../features/admin/presentation/pages/admin_products.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/verify_otp_page.dart';
import '../../features/banner/domain/repositories/banner_repository.dart';
import '../../features/banner/presentation/cubit/admin_banner_cubit.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/checkout/presentation/cubit/checkout_cubit.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/checkout/presentation/pages/order_success_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/home/presentation/pages/categories_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/orders/domain/repositories/order_repository.dart';
import '../../features/orders/presentation/cubit/admin_order_cubit.dart';
import '../../features/orders/presentation/cubit/orders_cubit.dart';
import '../../features/orders/presentation/pages/order_detail_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/product/domain/repositories/product_repository.dart';
import '../../features/product/presentation/cubit/product_cubit.dart';
import '../../features/product/presentation/pages/category_products_page.dart';
import '../../features/product/presentation/pages/product_detail_page.dart';
import '../../features/product/presentation/pages/search_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../di/service_locator.dart';
import '../widgets/main_shell.dart';
import 'route_names.dart';

GoRouter buildAppRouter({required Listenable refreshListenable}) {
  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final authCubit = context.read<AuthCubit>();
      final auth = authCubit.state;
      final isLoggedIn = auth is Authenticated;

      final loc = state.matchedLocation;
      final isAuthRoute =
          loc == RouteNames.login ||
          loc == RouteNames.register ||
          loc == RouteNames.verifyOtp;
      final isSplash = loc == RouteNames.splash;

      // Splash o'zi auth holatini kuzatadi va navigatsiya qiladi —
      // bu yerga aralashmaymiz.
      if (isSplash) return null;

      // Auth-kerakli route'larni himoyalash
      if (!isLoggedIn && !isAuthRoute) {
        return RouteNames.login;
      }

      // Auth route'larida kirgan foydalanuvchi — uyga
      if (isLoggedIn && isAuthRoute) {
        return RouteNames.home;
      }

      // Admin route guard
      if (loc.startsWith(RouteNames.admin)) {
        if (!isLoggedIn) return RouteNames.login;
        final user = (auth).user;
        if (!user.isAdmin) return RouteNames.home;
      }

      return null;
    },
    routes: [
      GoRoute(path: RouteNames.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: RouteNames.login, builder: (_, _) => const LoginPage()),
      GoRoute(
        path: RouteNames.verifyOtp,
        builder: (_, s) => VerifyOtpPage(email: s.extra as String?),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (_, _) => const RegisterPage(),
      ),

      // Bottom-nav shell
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: RouteNames.home, builder: (_, _) => const HomePage()),
          GoRoute(
            path: RouteNames.categories,
            builder: (_, _) => const CategoriesPage(),
          ),
          GoRoute(path: RouteNames.cart, builder: (_, _) => const CartPage()),
          GoRoute(
            path: RouteNames.orders,
            builder: (_, _) => const OrdersPage(),
          ),
          GoRoute(
            path: RouteNames.profile,
            builder: (_, _) => const ProfilePage(),
          ),
        ],
      ),

      // Detail (BottomNav YO'Q). ProductCubit shu route'ga scope qilingan —
      // global ProductCubit (kategoriya/qidiruv) bilan to'qnashmaydi va
      // route'dan chiqilganda dispose bo'ladi (stale state yo'q).
      GoRoute(
        path: '${RouteNames.product}/:id',
        builder: (_, s) {
          final id = s.pathParameters['id']!;
          return BlocProvider(
            create: (_) =>
                ProductCubit(sl<ProductRepository>())..loadProductDetail(id),
            child: ProductDetailPage(id: id),
          );
        },
      ),
      GoRoute(
        path: '${RouteNames.category}/:id',
        builder: (_, s) {
          final id = s.pathParameters['id']!;
          return BlocProvider(
            create: (_) =>
                ProductCubit(sl<ProductRepository>())..loadCategoryProducts(id),
            child: CategoryProductsPage(catId: id),
          );
        },
      ),
      // Search — ProductCubit shu route'ga scope qilingan (global ProductCubit
      // bilan to'qnashmaydi; route'dan chiqilganda dispose bo'ladi).
      GoRoute(
        path: RouteNames.search,
        builder: (_, _) => BlocProvider(
          create: (_) => ProductCubit(sl<ProductRepository>()),
          child: const SearchPage(),
        ),
      ),
      GoRoute(
        path: RouteNames.favorites,
        builder: (_, _) => const FavoritesPage(),
      ),

      // Checkout — CheckoutCubit shu route'ga scope qilingan (L7).
      // Route stack'dan chiqilganda cubit dispose bo'ladi, shuning uchun
      // qayta kirishda eski CheckoutSuccess/Error state qolmaydi.
      GoRoute(
        path: RouteNames.checkout,
        builder: (_, _) => BlocProvider(
          create: (_) => CheckoutCubit(sl<OrderRepository>()),
          child: const CheckoutPage(),
        ),
      ),
      GoRoute(
        path: '${RouteNames.checkoutSuccess}/:id',
        builder: (_, s) => OrderSuccessPage(orderId: s.pathParameters['id']!),
      ),
      // Order detail — OrdersCubit shu route'ga scope qilingan (H2).
      // Global OrdersCubit (ro'yxat) bilan to'qnashmaydi: detail ochilganda
      // OrdersLoading global ro'yxatni buzmaydi, orqaga qaytganda ro'yxat
      // barqaror qoladi (keraksiz reload yo'q).
      GoRoute(
        path: '${RouteNames.orderDetail}/:id',
        builder: (_, s) {
          final id = s.pathParameters['id']!;
          return BlocProvider(
            create: (_) =>
                OrdersCubit(sl<OrderRepository>())..loadOrderDetail(id),
            child: OrderDetailPage(orderId: id),
          );
        },
      ),
      GoRoute(
        path: RouteNames.editProfile,
        builder: (_, _) => const EditProfilePage(),
      ),

      // Admin (redirect bilan himoyalangan)
      GoRoute(
        path: RouteNames.admin,
        builder: (_, _) => const AdminDashboard(),
      ),
      GoRoute(
        path: RouteNames.adminProducts,
        builder: (_, _) => const AdminProducts(),
      ),
      GoRoute(
        path: RouteNames.adminProductsAdd,
        builder: (_, _) => const AdminProductForm(),
      ),
      GoRoute(
        path: '${RouteNames.adminProductsEdit}/:id',
        builder: (_, s) => AdminProductForm(productId: s.pathParameters['id']),
      ),
      GoRoute(
        path: RouteNames.adminOrders,
        builder: (_, _) => BlocProvider(
          create: (_) => AdminOrderCubit(sl<OrderRepository>())..loadAll(),
          child: const AdminOrders(),
        ),
      ),
      GoRoute(
        path: '${RouteNames.adminOrders}/:id',
        builder: (_, s) {
          final id = s.pathParameters['id']!;
          return BlocProvider(
            create: (_) =>
                AdminOrderCubit(sl<OrderRepository>())..loadDetail(id),
            child: AdminOrderDetail(orderId: id),
          );
        },
      ),
      GoRoute(
        path: RouteNames.adminBanners,
        builder: (_, _) => BlocProvider(
          create: (_) => AdminBannerCubit(sl<BannerRepository>())..loadAll(),
          child: const AdminBannersPage(),
        ),
      ),
      GoRoute(
        path: '${RouteNames.adminBanners}/:id',
        builder: (_, s) => BlocProvider(
          create: (_) => AdminBannerCubit(sl<BannerRepository>())..loadAll(),
          child: AdminBannerFormPage(bannerId: s.pathParameters['id']),
        ),
      ),
    ],
  );
}
