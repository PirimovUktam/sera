import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/localized_text_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../favorites/presentation/cubit/favorites_cubit.dart';
import '../../data/models/product.dart';
import '../../data/models/product_variant.dart';
import '../cubit/product_cubit.dart';

/// Mahsulot tafsiloti sahifasi.
///
/// `ProductCubit` route darajasida scope qilingan (app_router.dart) va
/// `loadProductDetail(id)` allaqachon chaqirilgan. Bu sahifa faqat holatlarni
/// ko'rsatadi: Loading / Error / Loaded.
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).productDetailTitle),
        actions: [
          // Favorite toggle — ProductDetailLoaded bo'lganda ko'rinadi.
          BlocBuilder<ProductCubit, ProductState>(
            builder: (context, productState) {
              if (productState is! ProductDetailLoaded) {
                return const SizedBox.shrink();
              }
              return BlocBuilder<FavoritesCubit, FavoritesState>(
                builder: (context, favState) {
                  final isFav = context.read<FavoritesCubit>().isFavorite(
                    productState.product.id,
                  );
                  return IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? AppColors.error : null,
                    ),
                    onPressed: () =>
                        _toggleFavorite(context, productState.product.id),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<ProductCubit, ProductState>(
          builder: (context, state) {
            return switch (state) {
              ProductLoading() || ProductInitial() => const Center(
                child: CircularProgressIndicator(),
              ),
              ProductError(:final message) => _DetailError(
                message: message,
                onRetry: () =>
                    context.read<ProductCubit>().loadProductDetail(id),
              ),
              ProductDetailLoaded(:final product) => _ProductDetailView(
                product: product,
              ),
              // Bu sahifada boshqa holatlar kutilmaydi (ProductsLoaded —
              // kategoriya/qidiruv uchun). Xavfsiz fallback.
              _ => const SizedBox.shrink(),
            };
          },
        ),
      ),
    );
  }

  Future<void> _toggleFavorite(BuildContext context, String productId) async {
    final cubit = context.read<FavoritesCubit>();
    final wasFavorite = cubit.isFavorite(productId);
    await cubit.toggleFavorite(productId);
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasFavorite ? l10n.removedFromFavorites : l10n.addedToFavorites,
          ),
        ),
      );
  }
}

/// Xato holati — xabar + qayta urinish.
class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
    );
  }
}

/// Yuklangan mahsulot ko'rinishi + variant tanlash + savatga qo'shish.
/// Variant tanlash — sof UI holati (lokal State), global mutable state emas.
class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView({required this.product});

  final Product product;

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  ProductVariant? _selected;

  @override
  void initState() {
    super.initState();
    // Standart tanlov: birinchi variant (bo'lsa).
    final variants = widget.product.variants;
    if (variants.isNotEmpty) _selected = variants.first;
  }

  void _addToCart() {
    final variant = _selected;
    if (variant == null) return;

    context.read<CartCubit>().addToCart(widget.product, variant, 1);

    final name = widget.product.name.localized(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).addedToCartNamed(name)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final variants = product.variants;
    final imageUrl = product.images.isNotEmpty ? product.images.first : null;
    final selected = _selected;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Rasm
              AspectRatio(
                aspectRatio: 1,
                child: imageUrl == null
                    ? _imageFallback()
                    : CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, _) =>
                            Container(color: AppColors.surfaceAlt),
                        errorWidget: (_, _, _) => _imageFallback(),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSizes.base),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name.localized(context),
                      style: AppTextStyles.displayMedium,
                    ),
                    const SizedBox(height: AppSizes.sm),
                    if (product.shortDescription.localized(context).isNotEmpty)
                      Text(
                        product.shortDescription.localized(context),
                        style: AppTextStyles.bodyMedium,
                      ),
                    const SizedBox(height: AppSizes.base),

                    // Narx (tanlangan variant bo'yicha)
                    if (selected != null) _PriceBlock(variant: selected),
                    const SizedBox(height: AppSizes.lg),

                    // Variant tanlash
                    if (variants.isNotEmpty) ...[
                      Text(
                        AppLocalizations.of(context).selectSize,
                        style: AppTextStyles.labelLarge,
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Wrap(
                        spacing: AppSizes.sm,
                        runSpacing: AppSizes.sm,
                        children: [
                          for (final v in variants)
                            _VariantChip(
                              variant: v,
                              selected: v.id == selected?.id,
                              onTap: () => setState(() => _selected = v),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.lg),
                    ],

                    // To'liq tavsif
                    if (product.description.localized(context).isNotEmpty) ...[
                      Text(
                        AppLocalizations.of(context).description,
                        style: AppTextStyles.labelLarge,
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        product.description.localized(context),
                        style: AppTextStyles.bodyLarge,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),

        // Savatga qo'shish paneli
        _AddToCartBar(
          enabled: selected != null && selected.stock > 0,
          outOfStock: selected != null && selected.stock <= 0,
          onAdd: _addToCart,
        ),
      ],
    );
  }

  Widget _imageFallback() {
    return Container(
      color: AppColors.surfaceAlt,
      child: const Center(
        child: Icon(Icons.spa, color: AppColors.textMuted, size: AppSizes.xl3),
      ),
    );
  }
}

/// Narx bloki — chegirma bo'lsa eski narx chizilgan holda.
class _PriceBlock extends StatelessWidget {
  const _PriceBlock({required this.variant});

  final ProductVariant variant;

  @override
  Widget build(BuildContext context) {
    final hasDiscount = variant.discountPriceTiyin != null;
    final effective = variant.discountPriceTiyin ?? variant.priceTiyin;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(PriceFormatter.format(effective), style: AppTextStyles.priceText),
        if (hasDiscount) ...[
          const SizedBox(width: AppSizes.sm),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              PriceFormatter.format(variant.priceTiyin),
              style: AppTextStyles.priceOld,
            ),
          ),
        ],
      ],
    );
  }
}

/// Variant chip — hajm va narx, tanlangan holatda primary fon.
class _VariantChip extends StatelessWidget {
  const _VariantChip({
    required this.variant,
    required this.selected,
    required this.onTap,
  });

  final ProductVariant variant;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final effective = variant.discountPriceTiyin ?? variant.priceTiyin;
    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.base,
            vertical: AppSizes.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${variant.volumeMl} ml',
                style: AppTextStyles.labelLarge.copyWith(
                  color: selected ? AppColors.surface : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                PriceFormatter.format(effective),
                style: AppTextStyles.bodySmall.copyWith(
                  color: selected ? AppColors.surface : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pastki "Savatga qo'shish" paneli.
class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({
    required this.enabled,
    required this.outOfStock,
    required this.onAdd,
  });

  final bool enabled;
  final bool outOfStock;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSizes.base),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: enabled ? onAdd : null,
          child: Text(outOfStock ? l10n.notAvailable : l10n.addToCartButton),
        ),
      ),
    );
  }
}
