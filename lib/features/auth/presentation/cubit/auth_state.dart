part of 'auth_cubit.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// OTP yuborildi — foydalanuvchi kod kiritish ekraniga o'tadi.
/// `email` keyingi `verifyOtp` chaqiruvi uchun saqlanadi.
final class OtpSent extends AuthState {
  const OtpSent(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class Authenticated extends AuthState {
  const Authenticated(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

final class AuthError extends AuthState {
  const AuthError(this.message, {this.rateLimited = false});

  final String message;

  /// Rate-limit (juda ko'p urinish, Supabase 429 / over_email_send_rate_limit)
  /// holati. `true` bo'lsa UI lokalizatsiya qilingan do'stona xabar ko'rsatadi.
  final bool rateLimited;

  @override
  List<Object?> get props => [message, rateLimited];
}

/// Profil yangilanmoqda — `EditProfilePage` loading state uchun.
final class ProfileUpdating extends AuthState {
  const ProfileUpdating(this.user);

  /// Yangilash davomidagi joriy foydalanuvchi (UI uchun).
  final User user;

  @override
  List<Object?> get props => [user];
}

/// Profil muvaffaqiyatli yangilandi — `EditProfilePage` success snackbar uchun.
final class ProfileUpdated extends AuthState {
  const ProfileUpdated(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

/// Profil yangilashda xato — `EditProfilePage` error snackbar uchun.
final class ProfileUpdateError extends AuthState {
  const ProfileUpdateError(this.user, this.message);

  /// Xato bo'lsa ham joriy foydalanuvchi (UI ni tiklash uchun).
  final User user;
  final String message;

  @override
  List<Object?> get props => [user, message];
}
