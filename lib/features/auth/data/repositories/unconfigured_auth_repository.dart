import 'package:flutter/foundation.dart';

import '../../domain/repositories/auth_repository.dart';
import '../models/user.dart';

/// Supabase konfiguratsiya qilinmaganda (SUPABASE_URL / SUPABASE_ANON_KEY
/// berilmaganda) ishlatiladigan xavfsiz fallback.
///
/// Maqsad: ilova startup'da crash bo'lmasin va auth "unauthenticated"
/// holatiga tushsin. `Supabase.instance` ga umuman tegmaydi.
///
/// `getCurrentUser()` → `null` (unauthenticated). `logout()` → no-op.
/// OTP metodlari konfiguratsiya yo'qligini aniq bildiradi.
class UnconfiguredAuthRepository implements AuthRepository {
  UnconfiguredAuthRepository() {
    if (kDebugMode) {
      debugPrint(
        '[Sera][Auth] DIQQAT: Supabase konfiguratsiya qilinmagan '
        '(SUPABASE_URL / SUPABASE_ANON_KEY yo\'q). '
        'Auth "unauthenticated" holatida ishlaydi. '
        'Ishga tushirishda --dart-define bilan kalitlarni bering:\n'
        '  flutter run --dart-define=SUPABASE_URL=... '
        '--dart-define=SUPABASE_ANON_KEY=...',
      );
    }
  }

  @override
  Future<User?> getCurrentUser() async => null;

  @override
  Stream<User?> authStateChanges() => const Stream<User?>.empty();

  @override
  Future<void> requestOtp(String email) {
    throw StateError('Supabase konfiguratsiya qilinmagan');
  }

  @override
  Future<User> verifyOtp({required String email, required String code}) {
    throw StateError('Supabase konfiguratsiya qilinmagan');
  }

  @override
  Future<void> logout() async {
    // No-op: konfiguratsiya yo'q, tozalanadigan sessiya ham yo'q.
  }

  @override
  Future<User> updateProfile({required String fullName, String? phone}) {
    throw StateError('Supabase konfiguratsiya qilinmagan');
  }
}
