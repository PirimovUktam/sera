import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/order.dart';
import '../../data/models/order_status.dart';
import '../../domain/repositories/order_repository.dart';

part 'admin_order_state.dart';

/// Admin buyurtmalar boshqaruvi uchun alohida Cubit.
///
/// Mavjud [OrdersCubit] (foydalanuvchi oqimi) ga tegmaydi.
/// Route darajasida scope qilinadi (app_router.dart).
class AdminOrderCubit extends Cubit<AdminOrderState> {
  AdminOrderCubit(this._repository) : super(const AdminOrderInitial());

  final OrderRepository _repository;

  /// Barcha buyurtmalarni yuklaydi (RLS: admin kirishi talab qilinadi).
  Future<void> loadAll() async {
    emit(const AdminOrderLoading());
    try {
      final orders = await _repository.getAllOrders();
      emit(AdminOrderLoaded(orders));
    } catch (e) {
      emit(AdminOrderError(e.toString()));
    }
  }

  /// Bitta buyurtma tafsilotini yuklaydi.
  Future<void> loadDetail(String id) async {
    emit(const AdminOrderLoading());
    try {
      final order = await _repository.getById(id);
      emit(AdminOrderDetailLoaded(order));
    } catch (e) {
      emit(AdminOrderError(e.toString()));
    }
  }

  /// Buyurtma statusini yangilaydi va tafsilotni yangilaydi.
  Future<void> updateStatus(String id, OrderStatus status) async {
    emit(const AdminOrderUpdating());
    try {
      final updated = await _repository.updateOrderStatus(id, status);
      emit(AdminOrderDetailLoaded(updated));
    } catch (e) {
      emit(AdminOrderError(e.toString()));
    }
  }
}
