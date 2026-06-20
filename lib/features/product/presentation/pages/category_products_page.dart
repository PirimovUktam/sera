import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/presentation/widgets/product_card.dart';
import '../cubit/product_cubit.dart';

/// Kategoriya bo'yicha mahsulotlar sahifasi.
///
/// `ProductCubit` route darajasida scope qilingan (app_router.dart) va
/// `loadCategoryProducts(catId)` allaqachon chaqirilgan. Bu sahifa faqat
/// holatlarni ko'rsatadi: Loading / Error / Loaded + pagination.
class CategoryProductsPage extends StatelessWidget {
  const CategoryProductsPage({super.key, required this.catId});

  final String catId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).categoryProductsTitle),
      ),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          return switch (state) {
            ProductInitial() || ProductLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            ProductError(:final message) => _CategoryError(
              message: message,
              onRetry: () =>
                  context.read<ProductCubit>().loadCategoryProducts(catId),
            ),
            ProductsLoaded(products: final products) when products.isEmpty =>
              const _CategoryEmpty(),
            ProductsLoaded(products: final prods, hasMore: final more) =>
              _ProductsGrid(catId: catId, products: prods, hasMore: more),
            // ProductDetailLoaded — bu sahifada kutilmaydi.
            _ => const SizedBox.shrink(),
          };
        },
      ),
    );
  }
}

// ============================================================================
// Error / Empty
// ============================================================================

class _CategoryError extends StatelessWidget {
  const _CategoryError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
      ),
    );
  }
}

class _CategoryEmpty extends StatelessWidget {
  const _CategoryEmpty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 72,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSizes.lg),
            Text(
              AppLocalizations.of(context).noProductsInCategory,
              style: AppTextStyles.displaySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Mahsulotlar grid'i + pagination
// ============================================================================

class _ProductsGrid extends StatefulWidget {
  const _ProductsGrid({
    required this.catId,
    required this.products,
    required this.hasMore,
  });

  final String catId;
  final List<dynamic> products;
  final bool hasMore;

  @override
  State<_ProductsGrid> createState() => _ProductsGridState();
}

class _ProductsGridState extends State<_ProductsGrid> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.offset;
    // Oxiridan 200px qolganda keyingi sahifani yuklash.
    if (current >= maxScroll - 200 && widget.hasMore) {
      context.read<ProductCubit>().loadMore(widget.catId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(AppSizes.base),
          gridDelegate: ProductCard.gridDelegate(context, constraints.maxWidth),
          itemCount: widget.products.length + (widget.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            // Oxirgi element — loading indicator (hasMore bo'lsa).
            if (index == widget.products.length) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.base),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            final product = widget.products[index];
            return ProductCard(
              product: product,
              onTap: () => context.push('${RouteNames.product}/${product.id}'),
            );
          },
        );
      },
    );
  }
}
