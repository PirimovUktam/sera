import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../product/data/models/product.dart';
import '../../../product/domain/repositories/product_repository.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeInitial());

  final ProductRepository _repository;

  Future<void> loadHomeData() async {
    emit(const HomeLoading());
    try {
      final results = await Future.wait([
        _repository.getFeatured(),
        _repository.getNewArrivals(),
        _repository.getDiscounted(),
      ]);
      emit(
        HomeLoaded(
          featured: results[0],
          newArrivals: results[1],
          discounted: results[2],
        ),
      );
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> refresh() => loadHomeData();
}
