import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/banner.dart';
import '../../domain/repositories/banner_repository.dart';

part 'admin_banner_state.dart';

/// Admin banner boshqaruvi uchun alohida Cubit.
///
/// Mavjud [BannerCubit] (foydalanuvchi karuseli) ga CRUD holatlari
/// qo'shilmaydi — bu cubit admin-only.
/// Route darajasida scope qilinadi (app_router.dart da [BlocProvider]).
class AdminBannerCubit extends Cubit<AdminBannerState> {
  AdminBannerCubit(this._repository) : super(const AdminBannerInitial());

  final BannerRepository _repository;

  /// Barcha bannerlarni yuklaydi (aktiv va nofaol).
  Future<void> loadAll() async {
    emit(const AdminBannerLoading());
    try {
      final list = await _repository.getAllBanners();
      emit(AdminBannerLoaded(list));
    } catch (e) {
      emit(AdminBannerError(e.toString()));
    }
  }

  /// Yangi banner yaratadi va ro'yxatni yangilaydi.
  Future<void> create(BannerInput input) async {
    emit(const AdminBannerSaving());
    try {
      await _repository.createBanner(input);
      await loadAll();
    } catch (e) {
      emit(AdminBannerError(e.toString()));
    }
  }

  /// Mavjud bannerni yangilaydi va ro'yxatni yangilaydi.
  Future<void> update(String id, BannerInput input) async {
    emit(const AdminBannerSaving());
    try {
      await _repository.updateBanner(id, input);
      await loadAll();
    } catch (e) {
      emit(AdminBannerError(e.toString()));
    }
  }

  /// Bannerni o'chiradi va ro'yxatni yangilaydi.
  Future<void> delete(String id) async {
    emit(const AdminBannerDeleting());
    try {
      await _repository.deleteBanner(id);
      // Ro'yxatni reload qilish — o'chirilgan banner yo'qoladi.
      await loadAll();
    } catch (e) {
      emit(AdminBannerError(e.toString()));
    }
  }
}
