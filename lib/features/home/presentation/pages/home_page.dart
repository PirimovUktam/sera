import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../banner/presentation/cubit/banner_cubit.dart';
import '../../../banner/presentation/widgets/banner_carousel.dart';
import '../../../product/data/models/product.dart';
import '../cubit/home_cubit.dart';
import '../widgets/product_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<BannerCubit>().loadBanners();
    context.read<HomeCubit>().loadHomeData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push(RouteNames.search),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<HomeCubit>().refresh(),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.base),
          children: [
            const BannerCarousel(),
            const SizedBox(height: AppSizes.lg),
            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                return switch (state) {
                  HomeLoading() || HomeInitial() => const _HomeLoading(),
                  HomeError(:final message) => _HomeError(
                    message: message,
                    onRetry: () => context.read<HomeCubit>().refresh(),
                  ),
                  HomeLoaded() => _HomeContent(state: state),
                };
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Yuklanish holati — markazda indikator.
class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSizes.xl5),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

/// Xato holati — xabar + qayta urinish.
class _HomeError extends StatelessWidget {
  const _HomeError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.xl),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 40),
          const SizedBox(height: AppSizes.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppSizes.base),
          ElevatedButton(
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context).retry),
          ),
        ],
      ),
    );
  }
}

/// Yuklangan kontent — tavsiya / yangi / chegirma bloklari.
class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.state});

  final HomeLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sections = <Widget>[
      if (state.featured.isNotEmpty)
        _ProductSection(title: l10n.featuredProducts, products: state.featured),
      if (state.newArrivals.isNotEmpty)
        _ProductSection(
          title: l10n.homeNewProducts,
          products: state.newArrivals,
        ),
      if (state.discounted.isNotEmpty)
        _ProductSection(title: l10n.discounts, products: state.discounted),
    ];

    if (sections.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Center(
          child: Text(l10n.noProductsYet, style: AppTextStyles.bodyMedium),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections,
    );
  }
}

/// Sarlavha + gorizontal mahsulot ro'yxati.
class _ProductSection extends StatelessWidget {
  const _ProductSection({required this.title, required this.products});

  final String title;
  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    // Karta balandligi — YAGONA MANBA (ProductCard.heightFor).
    // Home gorizontal ro'yxatda karta kengligi qat'iy
    // ProductCard.horizontalCardWidth (160px). Grid'lar (Category/Search/
    // Favorites) esa ProductCard.gridDelegate orqali shu manbadan foydalanadi.
    final cardHeight = ProductCard.heightFor(
      context,
      cardWidth: ProductCard.horizontalCardWidth,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.base,
            AppSizes.sm,
            AppSizes.base,
            AppSizes.md,
          ),
          child: Text(title, style: AppTextStyles.displaySmall),
        ),
        SizedBox(
          height: cardHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.base),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductCard(
                product: product,
                onTap: () =>
                    context.push('${RouteNames.product}/${product.id}'),
              );
            },
          ),
        ),
        const SizedBox(height: AppSizes.lg),
      ],
    );
  }
}
