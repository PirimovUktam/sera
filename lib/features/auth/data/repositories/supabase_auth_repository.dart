import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/models/address.dart';
import '../../domain/auth_exceptions.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user.dart';

/// Supabase Auth asosidagi repository (email OTP).
///
/// gotrue API (tasdiqlangan):
///   signInWithOtp({String? email, bool shouldCreateUser = true, ...})
///   verifyOTP({String? email, String? token, required OtpType type, ...})
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final supabase.SupabaseClient _client;

  @override
  Future<User?> getCurrentUser() async {
    final authUser = _client.auth.currentUser;
    if (authUser == null) return null;
    return _mapToUser(authUser);
  }

  @override
  Stream<User?> authStateChanges() {
    // Supabase auth eventlarini domain `User?` ga map qilamiz.
    // signedIn / tokenRefreshed / userUpdated → User
    // signedOut / sessiya muddati tugashi → null
    // Supabase tiplari domainga sizib chiqmaydi.
    return _client.auth.onAuthStateChange.map((data) {
      final authUser = data.session?.user;
      if (authUser == null) return null;
      return _mapToUser(authUser);
    });
  }

  @override
  Future<void> requestOtp(String email) async {
    // shouldCreateUser: true — yangi foydalanuvchi avtomatik yaratiladi
    // (kirish va ro'yxatdan o'tish bir xil oqim).
    try {
      await _client.auth.signInWithOtp(email: email);
    } on supabase.AuthException catch (e) {
      throw _mapAuthError(e);
    }
  }

  @override
  Future<User> verifyOtp({required String email, required String code}) async {
    final supabase.AuthResponse response;
    try {
      response = await _client.auth.verifyOTP(
        email: email,
        token: code,
        type: supabase.OtpType.email,
      );
    } on supabase.AuthException catch (e) {
      throw _mapAuthError(e);
    }
    final authUser = response.user;
    if (authUser == null) {
      throw const supabase.AuthException('OTP tasdiqlanmadi');
    }
    return _mapToUser(authUser);
  }

  @override
  Future<void> logout() async {
    await _client.auth.signOut();
  }

  @override
  Future<User> updateProfile({required String fullName, String? phone}) async {
    // Supabase gotrue: `updateUser` `userMetadata` ni merge qiladi.
    // `full_name` — metadata kaliti (JWT'da ham ko'rinadi).
    // `phone` — Supabase auth'da alohida maydon emas, metadata'da saqlaymiz.
    final data = <String, dynamic>{'full_name': fullName};
    if (phone != null && phone.isNotEmpty) {
      data['phone'] = phone;
    }

    final response = await _client.auth.updateUser(
      supabase.UserAttributes(data: data),
    );

    final authUser = response.user;
    if (authUser == null) {
      throw const supabase.AuthException('Profil yangilanmadi');
    }
    return _mapToUser(authUser);
  }

  // ---- Infra xato → domain xato mappingi ----

  /// Supabase `AuthException` ni domain xatosiga aylantiradi.
  /// Rate-limit (juda ko'p urinish) bo'lsa [AuthRateLimitException],
  /// aks holda asl `AuthException` qaytariladi (xulq o'zgarmaydi).
  Object _mapAuthError(supabase.AuthException e) {
    if (_isRateLimit(e)) return const AuthRateLimitException();
    return e;
  }

  /// Supabase email OTP rate-limit signalini aniqlaydi:
  /// `over_email_send_rate_limit` kodi yoki HTTP 429 statusi.
  bool _isRateLimit(supabase.AuthException e) {
    return e.statusCode == '429' || e.code == 'over_email_send_rate_limit';
  }

  // ---- Mapper: Supabase User → domain User ----
  /// Supabase `auth.users` foydalanuvchisini domain `User` ga aylantiradi.
  /// `addresses` MVP'da bo'sh — profil/manzillar keyingi bosqichda Postgres
  /// `profiles` jadvalidan yuklanadi.
  User _mapToUser(supabase.User authUser) {
    final meta = authUser.userMetadata ?? const {};
    // Admin huquqi `app_metadata.is_admin` dan olinadi — bu maydonni
    // foydalanuvchi O'ZGARTIRA OLMAYDI (faqat service_role / admin API).
    // Server RLS (`is_admin()`) ham aynan shu manbaga tayanadi, shuning uchun
    // client va server bir xil haqiqat manbasidan foydalanadi.
    // `user_metadata` (foydalanuvchi tahrirlaydigan) ADMIN uchun ISHLATILMAYDI.
    final appMeta = authUser.appMetadata;
    return User(
      id: authUser.id,
      fullName: (meta['full_name'] as String?) ?? '',
      email: authUser.email,
      phone: authUser.phone ?? '',
      avatar: meta['avatar_url'] as String?,
      addresses: const <Address>[],
      isAdmin: (appMeta['is_admin'] as bool?) ?? false,
      createdAt: authUser.createdAt,
    );
  }
}
