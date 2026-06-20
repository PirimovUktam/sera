import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/banner.dart';
import '../../domain/repositories/banner_repository.dart';

part 'banner_state.dart';

class BannerCubit extends Cubit<BannerState> {
  BannerCubit(this._repository) : super(const BannerInitial());

  final BannerRepository _repository;

  Future<void> loadBanners() async {
    emit(const BannerLoading());
    try {
      final list = await _repository.getActiveBanners();
      emit(BannerLoaded(list));
    } catch (e) {
      emit(BannerError(e.toString()));
    }
  }
}
