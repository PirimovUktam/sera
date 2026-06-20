import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/order.dart';
import '../../domain/repositories/order_repository.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repository) : super(const OrdersInitial());

  final OrderRepository _repository;

  Future<void> loadOrders() async {
    emit(const OrdersLoading());
    try {
      final orders = await _repository.getMyOrders();
      emit(OrdersLoaded(orders));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  Future<void> loadOrderDetail(String id) async {
    emit(const OrdersLoading());
    try {
      final order = await _repository.getById(id);
      emit(OrderDetailLoaded(order));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  Future<void> cancelOrder(String id) async {
    try {
      await _repository.cancelOrder(id);
      // Ro'yxatni qayta yuklash
      await loadOrders();
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }
}
