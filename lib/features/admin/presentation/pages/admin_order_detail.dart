import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../orders/data/models/order.dart';
import '../../../orders/data/models/order_status.dart';
import '../../../orders/presentation/cubit/admin_order_cubit.dart';
import '../../../orders/presentation/widgets/order_status_chip.dart';

/// Admin: bitta buyurtma tafsiloti va status o'zgartirish.
class AdminOrderDetail extends StatefulWidget {
  const AdminOrderDetail({super.key, required this.orderId});

  final String orderId;

  @override
  State<AdminOrderDetail> createState() => _AdminOrderDetailState();
}

class _AdminOrderDetailState extends State<AdminOrderDetail> {
  @override
  void initState() {
    super.initState();
    context.read<AdminOrderCubit>().loadDetail(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buyurtma tafsiloti (Admin)')),
      body: BlocConsumer<AdminOrderCubit, AdminOrderState>(
        listener: (context, state) {
          if (state is AdminOrderError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is AdminOrderLoading || state is AdminOrderUpdating) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AdminOrderError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.xl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppSizes.base),
                    ElevatedButton(
                      onPressed: () => context
                          .read<AdminOrderCubit>()
                          .loadDetail(widget.orderId),
                      child: const Text('Qayta urinish'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is AdminOrderDetailLoaded) {
            return _OrderDetailBody(order: state.order);
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _OrderDetailBody extends StatelessWidget {
  const _OrderDetailBody({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- Header: raqam + status ----
          Container(
            width: double.infinity,
            decoration: AppDecorations.card(),
            padding: const EdgeInsets.all(AppSizes.base),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style: AppTextStyles.displaySmall,
                      ),
                      const SizedBox(height: AppSizes.xs),
                      Text(
                        DateFormatter.formatOrderDate(order.createdAt),
                        style: AppTextStyles.bodySmall,
                      ),
                      if (order.userName.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.xs),
                        Text(order.userName, style: AppTextStyles.bodyMedium),
                      ],
                      if (order.userPhone.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(order.userPhone, style: AppTextStyles.bodySmall),
                      ],
                    ],
                  ),
                ),
                OrderStatusChip(status: order.status),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.sm),

          // ---- Status o'zgartirish ----
          Container(
            width: double.infinity,
            decoration: AppDecorations.card(),
            padding: const EdgeInsets.all(AppSizes.base),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status o\'zgartirish', style: AppTextStyles.labelLarge),
                const SizedBox(height: AppSizes.sm),
                Wrap(
                  spacing: AppSizes.sm,
                  runSpacing: AppSizes.sm,
                  children: OrderStatus.values
                      .where((s) => s != order.status)
                      .map(
                        (s) => OutlinedButton(
                          onPressed: () => _confirmUpdate(context, order.id, s),
                          child: OrderStatusChip(status: s),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.sm),

          // ---- Manzil ----
          Container(
            width: double.infinity,
            decoration: AppDecorations.card(),
            padding: const EdgeInsets.all(AppSizes.base),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Yetkazib berish manzili',
                  style: AppTextStyles.labelLarge,
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  '${order.address.region}, ${order.address.district}',
                  style: AppTextStyles.bodyLarge,
                ),
                Text(order.address.street, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.sm),

          // ---- Mahsulotlar ----
          Container(
            width: double.infinity,
            decoration: AppDecorations.card(),
            padding: const EdgeInsets.all(AppSizes.base),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mahsulotlar', style: AppTextStyles.labelLarge),
                const SizedBox(height: AppSizes.sm),
                ...order.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.sm),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.productName} × ${item.quantity}',
                            style: AppTextStyles.bodyMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          PriceFormatter.format(
                            item.unitPriceTiyin * item.quantity,
                          ),
                          style: AppTextStyles.labelLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(color: AppColors.border),
                _SummaryRow(
                  label: 'Mahsulotlar',
                  value: PriceFormatter.format(order.subtotalTiyin),
                ),
                _SummaryRow(
                  label: 'Yetkazib berish',
                  value: PriceFormatter.format(order.deliveryFeeTiyin),
                ),
                if (order.discountTiyin > 0)
                  _SummaryRow(
                    label: 'Chegirma',
                    value: '− ${PriceFormatter.format(order.discountTiyin)}',
                    valueColor: AppColors.success,
                  ),
                const Divider(color: AppColors.border),
                _SummaryRow(
                  label: 'Jami',
                  value: PriceFormatter.format(order.totalTiyin),
                  bold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.xl),
        ],
      ),
    );
  }

  Future<void> _confirmUpdate(
    BuildContext context,
    String id,
    OrderStatus newStatus,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Statusni o\'zgartirish'),
        content: Row(
          children: [
            OrderStatusChip(status: newStatus),
            const SizedBox(width: AppSizes.sm),
            const Text('ga o\'tkazilsinmi?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bekor'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ha'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AdminOrderCubit>().updateStatus(id, newStatus);
    }
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold ? AppTextStyles.labelLarge : AppTextStyles.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style.copyWith(color: valueColor)),
        ],
      ),
    );
  }
}
