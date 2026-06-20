part of 'banner_cubit.dart';

sealed class BannerState extends Equatable {
  const BannerState();

  @override
  List<Object?> get props => [];
}

final class BannerInitial extends BannerState {
  const BannerInitial();
}

final class BannerLoading extends BannerState {
  const BannerLoading();
}

final class BannerLoaded extends BannerState {
  const BannerLoaded(this.banners);

  final List<Banner> banners;

  @override
  List<Object?> get props => [banners];
}

final class BannerError extends BannerState {
  const BannerError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
