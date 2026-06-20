part of 'admin_order_cubit.dart';

sealed class AdminOrderState extends Equatable {
  const AdminOrderState();

  @override
  List<Object?> get props => [];
}

final class AdminOrderInitial extends AdminOrderState {
  const AdminOrderInitial();
}

final class AdminOrderLoading extends AdminOrderState {
  const AdminOrderLoading();
}

final class AdminOrderLoaded extends AdminOrderState {
  const AdminOrderLoaded(this.orders);

  final List<Order> orders;

  @override
  List<Object?> get props => [orders];
}

final class AdminOrderDetailLoaded extends AdminOrderState {
  const AdminOrderDetailLoaded(this.order);

  final Order order;

  @override
  List<Object?> get props => [order];
}

/// Status yangilanmoqda.
final class AdminOrderUpdating extends AdminOrderState {
  const AdminOrderUpdating();
}

final class AdminOrderError extends AdminOrderState {
  const AdminOrderError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
