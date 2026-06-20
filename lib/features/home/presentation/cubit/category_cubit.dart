import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/category.dart';
import '../../domain/repositories/category_repository.dart';

part 'category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit(this._repository) : super(const CategoryInitial());

  final CategoryRepository _repository;

  Future<void> loadCategories() async {
    emit(const CategoryLoading());
    try {
      final list = await _repository.getCategories();
      emit(CategoriesLoaded(list));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }
}
