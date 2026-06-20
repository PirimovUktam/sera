import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../l10n/app_localizations.dart';

/// Buyurtma muvaffaqiyatli qabul qilindi ekrani (Screen 16).
///
/// Dizayn: yashil check icon, "Buyurtma qabul qilindi!" sarlavha,
/// buyurtma raqami, ikkita tugma — "Buyurtmalarim" va "Xarid qilish".
class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      // Orqaga bosilganda checkout'ga qaytmaslik — home'ga o'tish.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(RouteNames.home);
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Yashil check icon (dizayn: to'ldirilgan yashil doira)
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
                const SizedBox(height: AppSizes.xl),

                // Sarlavha
                Text(
                  l10n.orderAcceptedTitle,
                  style: AppTextStyles.displayMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.sm),

                // Tasdiq xabari
                Text(
                  l10n.orderAcceptedDesc,
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.base),

                // Buyurtma raqami (orderId — UUID; kelajakda orderNumber ko'rsatiladi)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.base,
                    vertical: AppSizes.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                  child: Text(
                    '#$orderId',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSizes.xl2),

                // Buyurtmalarim tugmasi
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.go(RouteNames.orders),
                    child: Text(l10n.myOrders),
                  ),
                ),
                const SizedBox(height: AppSizes.sm),

                // Xarid qilish tugmasi (secondary)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.go(RouteNames.home),
                    child: Text(l10n.continueShopping),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
