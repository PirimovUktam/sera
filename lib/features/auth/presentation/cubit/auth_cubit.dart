import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/user.dart';
import '../../domain/auth_exceptions.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial()) {
    // Real vaqt auth holati o'zgarishlariga obuna (bir marta).
    // Token muddati tugashi, tashqi signOut, token yangilanishi shu yerga
    // keladi va AuthCubit holatini sinxronlaydi (polling yo'q).
    _authSub = _repository.authStateChanges().listen(_onAuthStateChanged);
  }

  final AuthRepository _repository;
  StreamSubscription<User?>? _authSub;

  /// Backend auth eventiga reaksiya:
  ///   user != null → Authenticated
  ///   user == null → Unauthenticated
  ///
  /// `OtpSent` va `AuthLoading` — vaqtinchalik UI oqim holatlari. Stream'dan
  /// kelgan `null` event bu transient holatlarni buzmasligi kerak (OTP
  /// kiritish davomida foydalanuvchi hali authenticated emas — bu normal).
  void _onAuthStateChanged(User? user) {
    if (isClosed) return;
    if (user != null) {
      emit(Authenticated(user));
      return;
    }
    // user == null: faqat allaqachon Authenticated bo'lgan sessiya
    // tugaganda Unauthenticated ga o'tamiz (tashqi signOut / token expiry).
    // OtpSent / AuthLoading / AuthInitial oqim holatlarini buzmaymiz —
    // ular checkAuth/requestOtp tomonidan boshqariladi.
    if (state is Authenticated) {
      emit(const Unauthenticated());
    }
  }

  /// Session restore — startup'da chaqiriladi.
  Future<void> checkAuth() async {
    emit(const AuthLoading());
    try {
      final user = await _repository.getCurrentUser();
      if (user == null) {
        emit(const Unauthenticated());
      } else {
        emit(Authenticated(user));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  /// Email manziliga OTP yuboradi. Muvaffaqiyatda `OtpSent` emit qiladi —
  /// UI kod kiritish ekraniga o'tadi.
  Future<void> requestOtp(String email) async {
    emit(const AuthLoading());
    try {
      await _repository.requestOtp(email);
      emit(OtpSent(email));
    } on AuthRateLimitException {
      emit(const AuthError('', rateLimited: true));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  /// OTP kodini tekshiradi va sessiya yaratadi.
  Future<void> verifyOtp({required String email, required String code}) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.verifyOtp(email: email, code: code);
      emit(Authenticated(user));
    } on AuthRateLimitException {
      emit(const AuthError('', rateLimited: true));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } finally {
      emit(const Unauthenticated());
    }
  }

  /// Foydalanuvchi profilini yangilaydi.
  ///
  /// Oqim:
  ///   `ProfileUpdating(currentUser)` → repository →
  ///   `ProfileUpdated(newUser)` + `Authenticated(newUser)`  (muvaffaqiyat)
  ///   `ProfileUpdateError(currentUser, message)`             (xato)
  ///
  /// `Authenticated` emit qilinishi router'ga ta'sir qilmaydi (redirect
  /// faqat `Unauthenticated` yoki `AuthInitial`/`AuthLoading` bilan
  /// ishlaydi). `EditProfilePage` `ProfileUpdated` ni tinglab snackbar
  /// ko'rsatadi va orqaga qaytadi.
  Future<void> updateProfile({required String fullName, String? phone}) async {
    final current = state;
    final currentUser = current is Authenticated ? current.user : null;
    if (currentUser == null) return;

    emit(ProfileUpdating(currentUser));
    try {
      final updated = await _repository.updateProfile(
        fullName: fullName,
        phone: phone,
      );
      // Avval ProfileUpdated — EditProfilePage snackbar ko'rsatishi uchun.
      emit(ProfileUpdated(updated));
      // Keyin Authenticated — global user state yangilanadi.
      emit(Authenticated(updated));
    } catch (e) {
      emit(ProfileUpdateError(currentUser, e.toString()));
      // Xato bo'lsa ham authenticated qolamiz.
      emit(Authenticated(currentUser));
    }
  }

  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }
}
