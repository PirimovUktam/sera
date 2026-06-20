import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/order_status.dart';

/// Buyurtma holati uchun vizual chip.
/// Dizayn: rangli fon + matn (Filter Chips naqshiga mos).
///
/// Matn `AppLocalizations` dan olinadi (uz/ru). Ranglar va status enum
/// mapping o'zgarmaydi.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = _colors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label(l10n, status),
        style: AppTextStyles.labelMedium.copyWith(color: colors.foreground),
      ),
    );
  }

  /// Status matni — lokalizatsiya kalitlaridan (mavjud ARB infratuzilmasi).
  String _label(AppLocalizations l10n, OrderStatus s) {
    return switch (s) {
      OrderStatus.pending => l10n.statusPending,
      OrderStatus.confirmed => l10n.statusConfirmed,
      OrderStatus.processing => l10n.statusProcessing,
      OrderStatus.shipped => l10n.statusShipped,
      OrderStatus.delivering => l10n.statusDelivering,
      OrderStatus.delivered => l10n.statusDelivered,
      OrderStatus.cancelled => l10n.statusCancelled,
    };
  }

  /// Status ranglari — o'zgarmaydi (dizayn saqlanadi).
  _ChipColors _colors(OrderStatus s) {
    return switch (s) {
      OrderStatus.pending => _ChipColors(
        background: const Color(0xFFFFF3E0),
        foreground: const Color(0xFFE65100),
      ),
      OrderStatus.confirmed => _ChipColors(
        background: const Color(0xFFE3F2FD),
        foreground: const Color(0xFF1565C0),
      ),
      OrderStatus.processing => _ChipColors(
        background: const Color(0xFFF3E5F5),
        foreground: const Color(0xFF6A1B9A),
      ),
      OrderStatus.shipped => _ChipColors(
        background: const Color(0xFFE8F5E9),
        foreground: const Color(0xFF2E7D32),
      ),
      OrderStatus.delivering => _ChipColors(
        background: const Color(0xFFE0F7FA),
        foreground: const Color(0xFF00695C),
      ),
      OrderStatus.delivered => _ChipColors(
        background: const Color(0xFFE8F5E9),
        foreground: AppColors.success,
      ),
      OrderStatus.cancelled => _ChipColors(
        background: const Color(0xFFFFEBEE),
        foreground: AppColors.error,
      ),
    };
  }
}

class _ChipColors {
  const _ChipColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}
