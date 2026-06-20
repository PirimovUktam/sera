import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../orders/data/models/order.dart';
import '../../../orders/presentation/cubit/admin_order_cubit.dart';
import '../../../orders/presentation/widgets/order_status_chip.dart';

/// Admin: barcha buyurtmalar ro'yxati.
class AdminOrders extends StatefulWidget {
  const AdminOrders({super.key});

  @override
  State<AdminOrders> createState() => _AdminOrdersState();
}

class _AdminOrdersState extends State<AdminOrders> {
  @override
  void initState() {
    super.initState();
    final s = context.read<AdminOrderCubit>().state;
    if (s is AdminOrderInitial) {
      context.read<AdminOrderCubit>().loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buyurtmalar (Admin)')),
      body: BlocBuilder<AdminOrderCubit, AdminOrderState>(
        builder: (context, state) {
          if (state is AdminOrderLoading || state is AdminOrderInitial) {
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
                      onPressed: () =>
                          context.read<AdminOrderCubit>().loadAll(),
                      child: const Text('Qayta urinish'),
                    ),
                  ],
                ),
              ),
            );
          }
          final orders = state is AdminOrderLoaded ? state.orders : <Order>[];
          if (orders.isEmpty) {
            return const Center(child: Text('Buyurtmalar yo\'q'));
          }
          return RefreshIndicator(
            onRefresh: () => context.read<AdminOrderCubit>().loadAll(),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSizes.base),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSizes.sm),
              itemBuilder: (context, index) => _OrderListTile(
                order: orders[index],
                onTap: () => context.push(
                  '${RouteNames.adminOrders}/${orders[index].id}',
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrderListTile extends StatelessWidget {
  const _OrderListTile({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: AppDecorations.card(),
        padding: const EdgeInsets.all(AppSizes.base),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.orderNumber, style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    order.userName.isNotEmpty ? order.userName : order.userId,
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    DateFormatter.formatOrderDate(order.createdAt),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                OrderStatusChip(status: order.status),
                const SizedBox(height: AppSizes.xs),
                Text(
                  PriceFormatter.format(order.totalTiyin),
                  style: AppTextStyles.priceText,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
