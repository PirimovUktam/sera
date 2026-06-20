import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/presentation/widgets/product_card.dart';
import '../cubit/product_cubit.dart';

/// Mahsulot qidiruv sahifasi.
///
/// `ProductCubit` route darajasida scope qilingan (app_router.dart) — global
/// ProductCubit (kategoriya/home) bilan to'qnashmaydi. Bu sahifa input,
/// debounce (300ms) va holatlarni boshqaradi: Initial / Loading / Results /
/// Empty / Error.
///
/// Bo'sh so'rov UI ni Initial holatga qaytaradi (cubit chaqirilmaydi).
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  final _debouncer = Debouncer(milliseconds: 300);

  /// Joriy (trim qilingan) so'rov. Bo'sh bo'lsa UI Initial holatda turadi —
  /// cubit state'idan qat'iy nazar (eski natija ko'rsatilmaydi).
  String _query = '';

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final query = value.trim();
    setState(() => _query = query);

    if (query.isEmpty) {
      // Bo'sh so'rov: kutilayotgan debounce'ni bekor qilamiz, qidirmaymiz.
      _debouncer.dispose();
      return;
    }
    _debouncer.run(() => context.read<ProductCubit>().searchProducts(query));
  }

  void _retry() {
    if (_query.isEmpty) return;
    context.read<ProductCubit>().searchProducts(_query);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            border: InputBorder.none,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          style: AppTextStyles.bodyLarge,
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                _onChanged('');
              },
            ),
        ],
      ),
      body: _query.isEmpty
          ? const _SearchInitial()
          : BlocBuilder<ProductCubit, ProductState>(
              builder: (context, state) {
                return switch (state) {
                  ProductInitial() || ProductLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  ProductError(:final message) => _SearchError(
                    message: message,
                    onRetry: _retry,
                  ),
                  ProductsLoaded(products: final products)
                      when products.isEmpty =>
                    const _SearchEmpty(),
                  ProductsLoaded(products: final products) => _SearchResults(
                    products: products,
                  ),
                  // ProductDetailLoaded — bu sahifada kutilmaydi.
                  _ => const SizedBox.shrink(),
                };
              },
            ),
    );
  }
}

// ============================================================================
// Initial — input ko'rinadi, hali natija yo'q
// ============================================================================

class _SearchInitial extends StatelessWidget {
  const _SearchInitial();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search, size: 72, color: AppColors.textMuted),
            const SizedBox(height: AppSizes.lg),
            Text(
              l10n.searchHint,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Empty — qidiruv natija bermadi
// ============================================================================

class _SearchEmpty extends StatelessWidget {
  const _SearchEmpty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 72, color: AppColors.textMuted),
            const SizedBox(height: AppSizes.lg),
            Text(
              l10n.searchEmpty,
              style: AppTextStyles.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              l10n.searchEmptyDesc,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Error — xabar + qayta urinish
// ============================================================================

class _SearchError extends StatelessWidget {
  const _SearchError({required this.message, required this.onRetry});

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

// ============================================================================
// Results — grid + mavjud ProductCard
// ============================================================================

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.products});

  final List<dynamic> products;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          padding: const EdgeInsets.all(AppSizes.base),
          gridDelegate: ProductCard.gridDelegate(context, constraints.maxWidth),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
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
