part of 'home_cubit.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.featured,
    required this.newArrivals,
    required this.discounted,
  });

  final List<Product> featured;
  final List<Product> newArrivals;
  final List<Product> discounted;

  @override
  List<Object?> get props => [featured, newArrivals, discounted];
}

final class HomeError extends HomeState {
  const HomeError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
