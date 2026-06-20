import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/models/address.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../orders/data/models/payment_method.dart';
import '../cubit/checkout_cubit.dart';

/// Checkout sahifasi — 3 bo'lim:
///   1. Yetkazib berish manzili (inline forma)
///   2. To'lov usuli (radio tanlash)
///   3. Buyurtma xulosasi (CartCubit dan)
///
/// `CheckoutCubit` route-scope qilingan (app_router.dart).
/// `CartCubit` global provider — ma'lumot manbai.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  // Manzil maydonlari
  final _regionCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _houseCtrl = TextEditingController();
  final _apartmentCtrl = TextEditingController();

  PaymentMethod _selectedPayment = PaymentMethod.cash;

  @override
  void dispose() {
    _regionCtrl.dispose();
    _districtCtrl.dispose();
    _streetCtrl.dispose();
    _houseCtrl.dispose();
    _apartmentCtrl.dispose();
    super.dispose();
  }

  void _placeOrder() {
    if (!_formKey.currentState!.validate()) return;

    final cartState = context.read<CartCubit>().state;
    if (cartState is! CartLoaded) return;

    final address = Address(
      id: '',
      label: AppLocalizations.of(context).checkoutDeliveryAddress,
      region: _regionCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      street: _streetCtrl.text.trim(),
      house: _houseCtrl.text.trim().isEmpty ? null : _houseCtrl.text.trim(),
      apartment: _apartmentCtrl.text.trim().isEmpty
          ? null
          : _apartmentCtrl.text.trim(),
      isDefault: false,
    );

    context.read<CheckoutCubit>().placeOrder(
      items: cartState.items,
      address: address,
      paymentMethod: _selectedPayment,
      promoCode: cartState.appliedPromo?.code,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CheckoutCubit, CheckoutState>(
      listener: (context, state) {
        if (state is CheckoutSuccess) {
          // Savat faqat bir marta tozalanadi — BlocListener bir marta chaqiriladi.
          unawaited(context.read<CartCubit>().clearCart());
          context.go('${RouteNames.checkoutSuccess}/${state.order.id}');
        } else if (state is CheckoutError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).checkoutButton),
        ),
        body: BlocBuilder<CheckoutCubit, CheckoutState>(
          builder: (context, checkoutState) {
            final l10n = AppLocalizations.of(context);
            final isLoading = checkoutState is CheckoutLoading;
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSizes.base),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ---- 1. Manzil ----
                          _SectionHeader(
                            number: '1',
                            title: l10n.checkoutDeliveryAddress,
                          ),
                          const SizedBox(height: AppSizes.base),
                          _AddressForm(
                            regionCtrl: _regionCtrl,
                            districtCtrl: _districtCtrl,
                            streetCtrl: _streetCtrl,
                            houseCtrl: _houseCtrl,
                            apartmentCtrl: _apartmentCtrl,
                            enabled: !isLoading,
                          ),
                          const SizedBox(height: AppSizes.xl),

                          // ---- 2. To'lov usuli ----
                          _SectionHeader(
                            number: '2',
                            title: l10n.checkoutPaymentMethod,
                          ),
                          const SizedBox(height: AppSizes.base),
                          _PaymentSelector(
                            selected: _selectedPayment,
                            enabled: !isLoading,
                            onChanged: (m) =>
                                setState(() => _selectedPayment = m),
                          ),
                          const SizedBox(height: AppSizes.xl),

                          // ---- 3. Buyurtma xulosasi ----
                          _SectionHeader(
                            number: '3',
                            title: l10n.checkoutOrderSummary,
                          ),
                          const SizedBox(height: AppSizes.base),
                          BlocBuilder<CartCubit, CartState>(
                            builder: (context, cartState) {
                              if (cartState is CartLoaded) {
                                return _OrderSummary(state: cartState);
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                          const SizedBox(height: AppSizes.xl),
                        ],
                      ),
                    ),
                  ),
                ),

                // ---- Buyurtma berish tugmasi ----
                _PlaceOrderBar(isLoading: isLoading, onPressed: _placeOrder),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ============================================================================
// Bo'lim sarlavhasi
// ============================================================================

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.surface,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Text(title, style: AppTextStyles.displaySmall),
      ],
    );
  }
}

// ============================================================================
// Manzil formi
// ============================================================================

class _AddressForm extends StatelessWidget {
  const _AddressForm({
    required this.regionCtrl,
    required this.districtCtrl,
    required this.streetCtrl,
    required this.houseCtrl,
    required this.apartmentCtrl,
    required this.enabled,
  });

  final TextEditingController regionCtrl;
  final TextEditingController districtCtrl;
  final TextEditingController streetCtrl;
  final TextEditingController houseCtrl;
  final TextEditingController apartmentCtrl;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: AppDecorations.card(),
      padding: const EdgeInsets.all(AppSizes.base),
      child: Column(
        children: [
          _Field(
            controller: regionCtrl,
            hint: l10n.fieldRegion,
            enabled: enabled,
            validator: (v) =>
                AppValidators.required(v, l10n.fieldRegion) == null
                ? null
                : l10n.fieldRequired(l10n.fieldRegion),
          ),
          const SizedBox(height: AppSizes.sm),
          _Field(
            controller: districtCtrl,
            hint: l10n.fieldDistrictCity,
            enabled: enabled,
            validator: (v) =>
                AppValidators.required(v, l10n.fieldDistrict) == null
                ? null
                : l10n.fieldRequired(l10n.fieldDistrict),
          ),
          const SizedBox(height: AppSizes.sm),
          _Field(
            controller: streetCtrl,
            hint: l10n.fieldStreetHouse,
            enabled: enabled,
            validator: (v) =>
                AppValidators.required(v, l10n.fieldStreet) == null
                ? null
                : l10n.fieldRequired(l10n.fieldStreet),
          ),
          const SizedBox(height: AppSizes.sm),
          Row(
            children: [
              Expanded(
                child: _Field(
                  controller: houseCtrl,
                  hint: l10n.fieldHouseOptional,
                  enabled: enabled,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: _Field(
                  controller: apartmentCtrl,
                  hint: l10n.fieldApartmentOptional,
                  enabled: enabled,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    this.enabled = true,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final bool enabled;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      decoration: AppDecorations.textField(hint: hint),
      validator: validator,
    );
  }
}

// ============================================================================
// To'lov usuli tanlash
// ============================================================================

class _PaymentSelector extends StatelessWidget {
  const _PaymentSelector({
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final PaymentMethod selected;
  final bool enabled;
  final ValueChanged<PaymentMethod> onChanged;

  String _label(AppLocalizations l10n, PaymentMethod method) {
    return switch (method) {
      PaymentMethod.cash => l10n.paymentCash,
      PaymentMethod.payme => l10n.payme,
      PaymentMethod.click => l10n.click,
      PaymentMethod.cardTransfer => l10n.paymentCardTransfer,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: AppDecorations.card(),
      child: Column(
        children: PaymentMethod.values.map((method) {
          final isSelected = method == selected;
          return InkWell(
            onTap: enabled ? () => onChanged(method) : null,
            borderRadius: BorderRadius.circular(AppRadius.large),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.base,
                vertical: AppSizes.sm,
              ),
              child: Row(
                children: [
                  // RadioGroup deprecated bo'lgani uchun custom radio indicator.
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textMuted,
                        width: isSelected ? 6 : 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Text(
                    _label(l10n, method),
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: isSelected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ============================================================================
// Buyurtma xulosasi
// ============================================================================

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.state});

  final CartLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasDiscount = state.discountTiyin > 0;
    final itemCount = state.items.fold<int>(0, (s, e) => s + e.quantity);

    return Container(
      decoration: AppDecorations.card(),
      padding: const EdgeInsets.all(AppSizes.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.summaryItemsCount(itemCount),
            style: AppTextStyles.labelLarge,
          ),
          const SizedBox(height: AppSizes.sm),
          const Divider(color: AppColors.border),
          const SizedBox(height: AppSizes.sm),
          _SummaryRow(
            label: l10n.subtotal,
            value: PriceFormatter.format(state.subtotalTiyin),
          ),
          const SizedBox(height: AppSizes.xs),
          _SummaryRow(
            label: l10n.deliveryFee,
            value: PriceFormatter.format(state.deliveryFeeTiyin),
          ),
          if (hasDiscount) ...[
            const SizedBox(height: AppSizes.xs),
            _SummaryRow(
              label: l10n.discount,
              value: '− ${PriceFormatter.format(state.discountTiyin)}',
              valueColor: AppColors.success,
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSizes.sm),
            child: Divider(color: AppColors.border),
          ),
          _SummaryRow(
            label: l10n.total,
            value: PriceFormatter.format(state.totalTiyin),
            labelStyle: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
            valueStyle: AppTextStyles.priceText,
          ),
        ],
      ),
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

// ============================================================================
// Pastki tugma paneli
// ============================================================================

class _PlaceOrderBar extends StatelessWidget {
  const _PlaceOrderBar({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.base),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.surface,
                  ),
                )
              : Text(AppLocalizations.of(context).checkoutButton),
        ),
      ),
    );
  }
}
