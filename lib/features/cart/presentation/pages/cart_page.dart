import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/models/cart_item.dart';
import '../../../../core/models/promo_validation_result.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/cart_cubit.dart';

/// Savat sahifasi.
///
/// `CartCubit` global provider sifatida `app.dart` da ulangan — bu sahifa
/// faqat holatlarni ko'rsatadi va mavjud metodlarni chaqiradi.
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).navCart),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state is! CartLoaded) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => _confirmClear(context),
                child: Text(
                  AppLocalizations.of(context).clear,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.error,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          return switch (state) {
            CartEmpty() => const _EmptyCartView(),
            CartLoaded() => _LoadedCartView(state: state),
          };
        },
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearCartTitle),
        content: Text(l10n.clearCartConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.dialogCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.clear, style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      unawaited(context.read<CartCubit>().clearCart());
    }
  }
}

// ============================================================================
// Bo'sh holat
// ============================================================================

class _EmptyCartView extends StatelessWidget {
  const _EmptyCartView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 80,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSizes.lg),
            Text(l10n.cartEmpty, style: AppTextStyles.displaySmall),
            const SizedBox(height: AppSizes.sm),
            Text(
              l10n.cartEmptyHint,
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.xl2),
            ElevatedButton(
              onPressed: () => context.go(RouteNames.home),
              child: Text(l10n.goShopping),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Yuklangan holat
// ============================================================================

class _LoadedCartView extends StatelessWidget {
  const _LoadedCartView({required this.state});

  final CartLoaded state;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.base,
              vertical: AppSizes.base,
            ),
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSizes.sm),
            itemBuilder: (context, index) {
              return _CartItemTile(item: state.items[index], index: index);
            },
          ),
        ),
        // BlocBuilder — promoLoading/promoError o'zganda rebuild
        BlocBuilder<CartCubit, CartState>(
          buildWhen: (prev, next) {
            if (prev is CartLoaded && next is CartLoaded) {
              return prev.promoLoading != next.promoLoading ||
                  prev.promoError != next.promoError ||
                  prev.appliedPromo != next.appliedPromo ||
                  prev.discountTiyin != next.discountTiyin ||
                  prev.totalTiyin != next.totalTiyin;
            }
            return false;
          },
          builder: (context, cartState) {
            if (cartState is! CartLoaded) return const SizedBox.shrink();
            return _CartBottomPanel(state: cartState);
          },
        ),
      ],
    );
  }
}

// ============================================================================
// Savat elementi
// ============================================================================

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item, required this.index});

  final CartItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSizes.base),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => context.read<CartCubit>().removeFromCart(index),
      child: Container(
        decoration: AppDecorations.card(),
        padding: const EdgeInsets.all(AppSizes.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rasm
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              child: SizedBox(
                width: 72,
                height: 72,
                child: item.productImage.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: item.productImage,
                        fit: BoxFit.cover,
                        placeholder: (_, _) =>
                            Container(color: AppColors.surfaceAlt),
                        errorWidget: (_, _, _) => _imageFallback(),
                      )
                    : _imageFallback(),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            // Nom, variant, narx
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.productName,
                    style: AppTextStyles.bodyLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.variantName != null &&
                      item.variantName!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(item.variantName!, style: AppTextStyles.bodySmall),
                  ],
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    PriceFormatter.format(item.unitPriceTiyin),
                    style: AppTextStyles.priceText,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            // Miqdor boshqaruvi
            _QtyControl(index: index, qty: item.quantity),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: AppColors.surfaceAlt,
      child: const Center(
        child: Icon(Icons.spa, color: AppColors.textMuted, size: 28),
      ),
    );
  }
}

// ============================================================================
// Miqdor boshqaruvi
// ============================================================================

class _QtyControl extends StatelessWidget {
  const _QtyControl({required this.index, required this.qty});

  final int index;
  final int qty;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _QtyButton(
          icon: Icons.remove,
          onTap: () => context.read<CartCubit>().updateQty(index, -1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
          child: Text('$qty', style: AppTextStyles.labelLarge),
        ),
        _QtyButton(
          icon: Icons.add,
          onTap: () => context.read<CartCubit>().updateQty(index, 1),
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.small),
        onTap: onTap,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 18, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

// ============================================================================
// Pastki panel: totals + promo + checkout tugmasi
// ============================================================================

class _CartBottomPanel extends StatefulWidget {
  const _CartBottomPanel({required this.state});

  final CartLoaded state;

  @override
  State<_CartBottomPanel> createState() => _CartBottomPanelState();
}

class _CartBottomPanelState extends State<_CartBottomPanel> {
  final _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final code = _promoController.text.trim();
    if (code.isEmpty) return;
    // Xato xabarini tozalaymiz
    context.read<CartCubit>().applyPromo(code);
    _promoController.clear();
    FocusScope.of(context).unfocus();
  }

  /// Promo xato holati uchun matn.
  String _promoErrorText(BuildContext context, CartLoaded state) {
    final l10n = AppLocalizations.of(context);
    return switch (state.promoError) {
      PromoInvalidReason.notFound => l10n.promoNotFound,
      PromoInvalidReason.disabled => l10n.promoDisabled,
      PromoInvalidReason.notStarted => l10n.promoNotStarted,
      PromoInvalidReason.expired => l10n.promoExpired,
      PromoInvalidReason.usageLimitReached => l10n.promoUsageLimit,
      PromoInvalidReason.minOrderNotReached =>
        state.promoMinOrderTiyin != null
            ? l10n.promoMinOrderRequired(
                PriceFormatter.format(state.promoMinOrderTiyin!),
              )
            : l10n.promoMinOrderNotReached,
      null => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final hasDiscount = state.discountTiyin > 0;
    final hasPromo = state.appliedPromo != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.base,
        AppSizes.base,
        AppSizes.base,
        AppSizes.base,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Promo qo'llangan bo'lsa — chip
          if (hasPromo) ...[
            Row(
              children: [
                Chip(
                  label: Text(
                    state.appliedPromo!.code,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  backgroundColor: AppColors.primaryLight,
                  deleteIcon: const Icon(
                    Icons.close,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  onDeleted: () => context.read<CartCubit>().removePromo(),
                ),
                const SizedBox(width: AppSizes.sm),
                Text(
                  '− ${PriceFormatter.format(state.discountTiyin)}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.sm),
          ],

          // Promo kiritish maydoni (promo qo'llanmagan bo'lsa)
          if (!hasPromo) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _promoController,
                        textCapitalization: TextCapitalization.characters,
                        enabled: !state.promoLoading,
                        decoration:
                            AppDecorations.textField(
                              hint: l10n.promoCodeHint,
                            ).copyWith(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.base,
                                vertical: AppSizes.sm,
                              ),
                              // Xato bo'lsa qizil chegara
                              enabledBorder: state.promoError != null
                                  ? OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.medium,
                                      ),
                                      borderSide: const BorderSide(
                                        color: AppColors.error,
                                      ),
                                    )
                                  : null,
                            ),
                        onSubmitted: (_) => _applyPromo(),
                      ),
                      // Inline xato xabari
                      if (state.promoError != null) ...[
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          _promoErrorText(context, state),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                SizedBox(
                  height: 48,
                  child: state.promoLoading
                      ? const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSizes.base,
                          ),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : OutlinedButton(
                          onPressed: _applyPromo,
                          child: Text(l10n.apply),
                        ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.base),
          ],

          // Totals
          _TotalRow(
            label: l10n.subtotal,
            value: PriceFormatter.format(state.subtotalTiyin),
          ),
          const SizedBox(height: AppSizes.xs),
          _TotalRow(
            label: l10n.deliveryFee,
            value: PriceFormatter.format(state.deliveryFeeTiyin),
          ),
          if (hasDiscount) ...[
            const SizedBox(height: AppSizes.xs),
            _TotalRow(
              label: l10n.discount,
              value: '− ${PriceFormatter.format(state.discountTiyin)}',
              valueColor: AppColors.success,
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSizes.sm),
            child: Divider(color: AppColors.border),
          ),
          _TotalRow(
            label: l10n.total,
            value: PriceFormatter.format(state.totalTiyin),
            labelStyle: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
            valueStyle: AppTextStyles.priceText,
          ),
          const SizedBox(height: AppSizes.base),

          // Checkout tugmasi
          ElevatedButton(
            onPressed: () => context.push(RouteNames.checkout),
            child: Text(l10n.checkoutButton),
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.labelStyle,
    this.valueStyle,
    this.valueColor,
  });

  final String label;
  final String value;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle ?? AppTextStyles.bodyMedium),
        Text(
          value,
          style: (valueStyle ?? AppTextStyles.bodyMedium).copyWith(
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
