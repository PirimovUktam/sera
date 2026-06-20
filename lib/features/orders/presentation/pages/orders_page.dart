import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/order.dart';
import '../../data/models/order_status.dart';
import '../cubit/orders_cubit.dart';
import '../widgets/order_status_chip.dart';

/// Foydalanuvchi buyurtmalari ro'yxati (Screen 17).
///
/// `OrdersCubit` global provider sifatida `app.dart` da ulangan.
/// Sahifa ochilganda `loadOrders()` chaqiriladi.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrdersCubit>().loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).myOrders)),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          return switch (state) {
            OrdersInitial() || OrdersLoading() => const _OrdersLoading(),
            OrdersError(:final message) => _OrdersError(
              message: message,
              onRetry: () => context.read<OrdersCubit>().loadOrders(),
            ),
            OrdersLoaded(:final orders) when orders.isEmpty =>
              const _OrdersEmpty(),
            OrdersLoaded(:final orders) => _OrdersList(orders: orders),
            // OrderDetailLoaded — bu sahifada kutilmaydi.
            _ => const _OrdersLoading(),
          };
        },
      ),
    );
  }
}

// ============================================================================
// Loading
// ============================================================================

class _OrdersLoading extends StatelessWidget {
  const _OrdersLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

// ============================================================================
// Bo'sh holat
// ============================================================================

class _OrdersEmpty extends StatelessWidget {
  const _OrdersEmpty();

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
              Icons.receipt_long_outlined,
              size: 72,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSizes.lg),
            Text(l10n.noOrders, style: AppTextStyles.displaySmall),
            const SizedBox(height: AppSizes.sm),
            Text(
              l10n.noOrdersHint,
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
// Xato holati
// ============================================================================

class _OrdersError extends StatelessWidget {
  const _OrdersError({required this.message, required this.onRetry});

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
// Buyurtmalar ro'yxati
// ============================================================================

class _OrdersList extends StatelessWidget {
  const _OrdersList({required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<OrdersCubit>().loadOrders(),
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSizes.base),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSizes.sm),
        itemBuilder: (context, index) => _OrderCard(order: orders[index]),
      ),
    );
  }
}

// ============================================================================
// Buyurtma kartasi
// ============================================================================

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  bool get _canCancel =>
      order.status == OrderStatus.pending ||
      order.status == OrderStatus.confirmed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final itemCount = order.items.fold<int>(0, (s, e) => s + e.quantity);

    return GestureDetector(
      onTap: () => context.push('${RouteNames.orderDetail}/${order.id}'),
      child: Container(
        decoration: AppDecorations.card(),
        padding: const EdgeInsets.all(AppSizes.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Buyurtma raqami + status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(order.orderNumber, style: AppTextStyles.labelLarge),
                OrderStatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: AppSizes.xs),

            // Sana
            Text(
              DateFormatter.formatOrderDate(order.createdAt),
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: AppSizes.sm),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: AppSizes.sm),

            // Mahsulotlar soni + jami
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.summaryItemsCount(itemCount),
                  style: AppTextStyles.bodyMedium,
                ),
                Text(
                  PriceFormatter.format(order.totalTiyin),
                  style: AppTextStyles.priceText,
                ),
              ],
            ),

            // Bekor qilish tugmasi (faqat pending/confirmed)
            if (_canCancel) ...[
              const SizedBox(height: AppSizes.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _confirmCancel(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                  child: Text(l10n.cancelOrderButton),
                ),
              ),
            ],
          ],
        ),
      ),
    );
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
