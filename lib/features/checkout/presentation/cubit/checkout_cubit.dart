import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/address.dart';
import '../../../../core/models/cart_item.dart';
import '../../../orders/data/models/order.dart';
import '../../../orders/data/models/payment_method.dart';
import '../../../orders/domain/repositories/order_repository.dart';

part 'checkout_state.dart';

/// CheckoutCubit FAQAT ma'lumot holatini boshqaradi.
/// UI dagi qadamlar (address → payment → confirm) PageView/Stepper bilan
/// boshqariladi va bu cubit ichida emas.
class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(this._repository) : super(const CheckoutInitial());

  final OrderRepository _repository;

  Future<void> placeOrder({
    required List<CartItem> items,
    required Address address,
    required PaymentMethod paymentMethod,
    String? promoCode,
    String? notes,
  }) async {
    emit(const CheckoutLoading());
    try {
      final order = await _repository.placeOrder(
        items: items,
        address: address,
        paymentMethod: paymentMethod,
        promoCode: promoCode,
        notes: notes,
      );
      emit(CheckoutSuccess(order));
    } catch (e) {
      emit(CheckoutError(e.toString()));
    }
  }

  void reset() => emit(const CheckoutInitial());
}
