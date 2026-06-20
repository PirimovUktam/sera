import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/router/route_names.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/presentation/widgets/product_card.dart';
import '../../../product/data/models/product.dart';
import '../../../product/domain/repositories/product_repository.dart';
import '../cubit/favorites_cubit.dart';

/// Sevimlilar sahifasi.
///
/// Arxitektura:
/// - `FavoritesCubit` (global, `app.dart` da) — ID ro'yxatini boshqaradi.
/// - `ProductRepository` (sl orqali) — ID → Product yuklash uchun.
/// - `ProductRepository` `FavoritesCubit` ga inject qilinmaydi — bu sahifa
///   o'zi yuklash mas'uliyatini oladi (features o'rtasidagi coupling minimal).
///
/// Holat mashinalari:
/// - `FavoritesInitial` / `FavoritesLoading` → `CircularProgressIndicator`
/// - `FavoritesLoaded([])` → Empty state
/// - `FavoritesLoaded([...])` → mahsulotlar yuklanadi va grid ko'rsatiladi
/// - `FavoritesError` → xabar + qayta urinish
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final _repo = sl<ProductRepository>();

  /// Yuklangan mahsulotlar. `null` — hali yuklanmagan yoki yuklanmoqda.
  List<Product>? _products;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final ids = _currentIds();
    if (ids.isEmpty) {
      setState(() {
        _products = const [];
        _loading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final products = await _repo.getByIds(ids);
      if (!mounted) return;
      setState(() {
        _products = products;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<String> _currentIds() {
    final s = context.read<FavoritesCubit>().state;
    if (s is FavoritesLoaded) return s.productIds;
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.favorites)),
      // FavoritesCubit state o'zgarganda (toggle) mahsulotlarni qayta yuklaymiz.
      body: BlocListener<FavoritesCubit, FavoritesState>(
        listener: (context, state) {
          if (state is FavoritesLoaded) _loadProducts();
        },
        child: _buildBody(l10n),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    // Yuklanmoqda
    if (_loading || _products == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Xato
    if (_error != null) {
      return _FavoritesError(message: _error!, onRetry: _loadProducts);
    }

    // Bo'sh
    if (_products!.isEmpty) {
      return _FavoritesEmpty(l10n: l10n);
    }

    // Mahsulotlar grid'i
    return _FavoritesGrid(products: _products!);
  }
}

// ============================================================================
// Empty state
// ============================================================================

class _FavoritesEmpty extends StatelessWidget {
  const _FavoritesEmpty({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.favorite_border,
              size: 72,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSizes.lg),
            Text(
              l10n.noFavorites,
              style: AppTextStyles.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              l10n.noFavoritesDesc,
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
// Error state
// ============================================================================

class _FavoritesError extends StatelessWidget {
  const _FavoritesError({required this.message, required this.onRetry});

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
// Products grid
// ============================================================================

class _FavoritesGrid extends StatelessWidget {
  const _FavoritesGrid({required this.products});

  final List<Product> products;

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
