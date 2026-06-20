import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/localized_text_extension.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../product/data/models/product.dart';
import '../../../product/data/models/product_variant.dart';

/// Home gorizontal ro'yxatlarida ishlatiladigan mahsulot kartasi.
///
/// Narx faqat `PriceFormatter.format` orqali ko'rsatiladi. Chegirma bo'lsa
/// eski narx ustidan chizilgan holda chiqadi. Bosilganda `onTap` chaqiriladi
/// (odatda `/product/:id` ga navigatsiya).
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap});

  final Product product;
  final VoidCallback? onTap;

  // ==========================================================================
  // O'LCHAM — YAGONA MANBA (single source of truth)
  //
  // ProductCard ishlatadigan BARCHA ekranlar (Home gorizontal ListView va
  // Category/Search/Favorites grid'lari) shu yerdagi o'lchovlardan foydalanadi.
  // Magic number'lar boshqa fayllarda takrorlanmaydi.
  //
  // Verified runtime measurements (RenderBox.size.height, textScale=1.0):
  //   ┌─────────────────────────────────────────────────────────┐
  //   │ Widget               │ Balandlik │ Izoh                  │
  //   ├─────────────────────────────────────────────────────────┤
  //   │ AspectRatio (rasm)   │ = kenglik │ 1:1 — karta kengligi  │
  //   │ Padding top+bottom   │   16px    │ AppSizes.sm × 2       │
  //   │ Text(title, 2 lines) │   46px    │ bodyLarge             │
  //   │ SizedBox(xs)         │    4px    │                       │
  //   │ Text(price)          │   26px    │ priceText             │
  //   │ Text(oldPrice)       │   20px    │ priceOld (chegirma)   │
  //   │ Zapas                │    8px    │                       │
  //   └─────────────────────────────────────────────────────────┘
  //
  // Karta balandligi = rasm balandligi (kenglikka teng, 1:1) + matn bloki.
  // ==========================================================================

  /// Home gorizontal ro'yxatida kartaning qat'iy kengligi.
  static const double horizontalCardWidth = 160.0;

  /// Rasmdan keyingi matn bloki balandligi (textScale ga proporsional).
  static double _textBlockHeight(BuildContext context) {
    final s = MediaQuery.textScalerOf(context).scale(1.0);
    return 16.0 // Padding top(8) + bottom(8)
        +
        (46.0 * s) // Text(title, maxLines:2)
        +
        4.0 // SizedBox(xs)
        +
        (26.0 * s) // Text(price)
        +
        (20.0 * s) // Text(oldPrice)
        +
        8.0; // zapas
  }

  /// Berilgan karta kengligi uchun to'liq balandlik.
  /// Rasm 1:1 — balandligi kenglikka teng, ustiga matn bloki qo'shiladi.
  static double heightFor(BuildContext context, {required double cardWidth}) {
    return cardWidth + _textBlockHeight(context);
  }

  /// ProductCard grid'lari uchun YAGONA delegate.
  /// `maxWidth` — LayoutBuilder bergan to'liq kenglik (GridView padding'idan
  /// oldin). Hujayra kengligini hisoblab, `mainAxisExtent` ni o'rnatadi —
  /// shuning uchun balandlik ekran kengligiga qarab to'g'ri moslashadi
  /// (childAspectRatio bilan bog'liq overflow yo'q).
  static const int gridCrossAxisCount = 2;

  static SliverGridDelegateWithFixedCrossAxisCount gridDelegate(
    BuildContext context,
    double maxWidth,
  ) {
    const spacing = AppSizes.sm;
    const padding = AppSizes.base;
    final cellWidth =
        (maxWidth - padding * 2 - spacing * (gridCrossAxisCount - 1)) /
        gridCrossAxisCount;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: gridCrossAxisCount,
      crossAxisSpacing: spacing,
      mainAxisSpacing: spacing,
      mainAxisExtent: heightFor(context, cardWidth: cellWidth),
    );
  }

  /// Eng arzon variant (ko'rsatiladigan "dan" narxi uchun).
  ProductVariant? get _cheapestVariant {
    if (product.variants.isEmpty) return null;
    return product.variants.reduce(
      (a, b) => _effective(a) <= _effective(b) ? a : b,
    );
  }

  int _effective(ProductVariant v) => v.discountPriceTiyin ?? v.priceTiyin;

  @override
  Widget build(BuildContext context) {
    final variant = _cheapestVariant;
    final hasDiscount = variant?.discountPriceTiyin != null;
    final imageUrl = product.images.isNotEmpty ? product.images.first : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: horizontalCardWidth,
        margin: const EdgeInsets.only(right: AppSizes.md),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rasm
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.large),
              ),
              child: AspectRatio(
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
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name.localized(context),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyLarge,
                  ),
                  const SizedBox(height: AppSizes.xs),
                  if (variant != null) ...[
                    Text(
                      PriceFormatter.format(_effective(variant)),
                      style: AppTextStyles.priceText,
                    ),
                    if (hasDiscount)
                      Text(
                        PriceFormatter.format(variant.priceTiyin),
                        style: AppTextStyles.priceOld,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: AppColors.surfaceAlt,
      child: const Center(
        child: Icon(Icons.spa, color: AppColors.textMuted, size: AppSizes.xl2),
      ),
    );
  }
}
