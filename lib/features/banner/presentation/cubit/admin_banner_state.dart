part of 'admin_banner_cubit.dart';

/// Admin banner CRUD holatlari.
/// [BannerState] dan alohida — foydalanuvchi karuseli ta'sirlanmaydi.
sealed class AdminBannerState extends Equatable {
  const AdminBannerState();

  @override
  List<Object?> get props => [];
}

/// Boshlang'ich holat.
final class AdminBannerInitial extends AdminBannerState {
  const AdminBannerInitial();
}

/// Ro'yxat yuklanmoqda.
final class AdminBannerLoading extends AdminBannerState {
  const AdminBannerLoading();
}

/// Ro'yxat yuklandi.
final class AdminBannerLoaded extends AdminBannerState {
  const AdminBannerLoaded(this.banners);

  final List<Banner> banners;

  @override
  List<Object?> get props => [banners];
}

/// Banner saqlanmoqda (create yoki update).
final class AdminBannerSaving extends AdminBannerState {
  const AdminBannerSaving();
}

/// Banner o'chirilmoqda.
final class AdminBannerDeleting extends AdminBannerState {
  const AdminBannerDeleting();
}

/// Xato holati (yuklash, saqlash yoki o'chirishda).
final class AdminBannerError extends AdminBannerState {
  const AdminBannerError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
