import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/models/cart_item.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/order.dart';
import '../../data/models/order_status.dart';
import '../../data/models/payment_method.dart';
import '../cubit/orders_cubit.dart';
import '../widgets/order_status_chip.dart';

/// Buyurtma tafsiloti sahifasi (Screen 14).
///
/// `OrdersCubit` route darajasida scope qilingan (app_router.dart) va
/// `loadOrderDetail(id)` allaqachon chaqirilgan — global OrdersCubit (ro'yxat)
/// bilan to'qnashmaydi (H2). Bu sahifa faqat holatlarni ko'rsatadi.
class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).orderDetailTitle),
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          return switch (state) {
            OrdersLoading() ||
            OrdersInitial() => const Center(child: CircularProgressIndicator()),
            OrdersError(:final message) => _DetailError(
              message: message,
              onRetry: () =>
                  context.read<OrdersCubit>().loadOrderDetail(orderId),
            ),
            OrderDetailLoaded(:final order) => _OrderDetailView(order: order),
            // OrdersLoaded — bu sahifada kutilmaydi; xavfsiz fallback.
            _ => const Center(child: CircularProgressIndicator()),
          };
        },
      ),
    );
  }
}

// ============================================================================
// Xato holati
// ============================================================================

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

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
// Buyurtma tafsiloti ko'rinishi
// ============================================================================

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView({required this.order});

  final Order order;

  bool get _canCancel =>
      order.status == OrderStatus.pending ||
      order.status == OrderStatus.confirmed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- Buyurtma raqami + status ----
          _Section(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.orderNumber, style: AppTextStyles.displaySmall),
                    const SizedBox(height: AppSizes.xs),
                    Text(
                      DateFormatter.formatOrderDate(order.createdAt),
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
                OrderStatusChip(status: order.status),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.sm),

          // ---- Yetkazib berish manzili ----
          _Section(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(
                  icon: Icons.location_on_outlined,
                  title: l10n.checkoutDeliveryAddress,
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  '${order.address.region}, ${order.address.district}',
                  style: AppTextStyles.bodyLarge,
                ),
                Text(order.address.street, style: AppTextStyles.bodyMedium),
                if (order.address.house != null ||
                    order.address.apartment != null)
                  Text(
                    [
                      if (order.address.house != null)
                        l10n.addressHouse(order.address.house!),
                      if (order.address.apartment != null)
                        l10n.addressApartment(order.address.apartment!),
                    ].join(', '),
                    style: AppTextStyles.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.sm),

          // ---- To'lov usuli ----
          _Section(
            child: Row(
              children: [
                const Icon(
                  Icons.payment_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSizes.sm),
                Text(l10n.paymentMethodLabel, style: AppTextStyles.bodyMedium),
                const SizedBox(width: AppSizes.xs),
                Text(
                  _paymentLabel(l10n, order.paymentMethod),
                  style: AppTextStyles.labelLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.sm),

          // ---- Mahsulotlar ----
          _Section(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(
                  icon: Icons.shopping_bag_outlined,
                  title: l10n.orderItemsSection,
                ),
                const SizedBox(height: AppSizes.sm),
                ...order.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.sm),
                    child: _OrderItemRow(item: item),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.sm),

          // ---- Buyurtma xulosasi ----
          _Section(
            child: Column(
              children: [
                _SummaryRow(
                  label: l10n.subtotal,
                  value: PriceFormatter.format(order.subtotalTiyin),
                ),
                const SizedBox(height: AppSizes.xs),
                _SummaryRow(
                  label: l10n.deliveryFee,
                  value: PriceFormatter.format(order.deliveryFeeTiyin),
                ),
                if (order.discountTiyin > 0) ...[
                  const SizedBox(height: AppSizes.xs),
                  _SummaryRow(
                    label: l10n.discount,
                    value: '− ${PriceFormatter.format(order.discountTiyin)}',
                    valueColor: AppColors.success,
                  ),
                ],
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSizes.sm),
                  child: Divider(color: AppColors.border),
                ),
                _SummaryRow(
                  label: l10n.total,
                  value: PriceFormatter.format(order.totalTiyin),
                  labelStyle: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  valueStyle: AppTextStyles.priceText,
                ),
              ],
            ),
          ),

          // ---- Bekor qilish tugmasi ----
          if (_canCancel) ...[
            const SizedBox(height: AppSizes.base),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _confirmCancel(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                child: Text(l10n.cancelOrderTitle),
              ),
            ),
          ],
          const SizedBox(height: AppSizes.xl),
        ],
      ),
    );
  }

  String _paymentLabel(AppLocalizations l10n, PaymentMethod m) {
    return switch (m) {
      PaymentMethod.cash => l10n.paymentCash,
      PaymentMethod.payme => l10n.payme,
      PaymentMethod.click => l10n.click,
      PaymentMethod.cardTransfer => l10n.paymentCardTransfer,
    };
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cancelOrderTitle),
        content: Text(l10n.cancelOrderConfirm(order.orderNumber)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.no),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.yesCancelOrder,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      unawaited(context.read<OrdersCubit>().cancelOrder(order.id));
    }
  }
}

// ============================================================================
// Mahsulot qatori
// ============================================================================

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final lineTotal = item.unitPriceTiyin * item.quantity;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Rasm
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.small),
          child: SizedBox(
            width: 56,
            height: 56,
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
        // Nom + variant + narx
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
              if (item.variantName != null && item.variantName!.isNotEmpty)
                Text(item.variantName!, style: AppTextStyles.bodySmall),
              const SizedBox(height: AppSizes.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${item.quantity} × ${PriceFormatter.format(item.unitPriceTiyin)}',
                    style: AppTextStyles.bodyMedium,
                  ),
                  Text(
                    PriceFormatter.format(lineTotal),
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _imageFallback() {
    return Container(
      color: AppColors.surfaceAlt,
      child: const Center(
        child: Icon(Icons.spa, color: AppColors.textMuted, size: 24),
      ),
    );
  }
}

// ============================================================================
// Yordamchi widget'lar
// ============================================================================

class _Section extends StatelessWidget {
  const _Section({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: AppDecorations.card(),
      padding: const EdgeInsets.all(AppSizes.base),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: AppSizes.xs),
        Text(title, style: AppTextStyles.labelLarge),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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
