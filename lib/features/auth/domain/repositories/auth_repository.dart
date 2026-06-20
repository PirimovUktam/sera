import '../../data/models/user.dart';

/// Auth domain repository interfeysi.
/// Domain qatlami `material.dart` ni import qilmaydi.
///
/// Email OTP oqimi (parolsiz). Kirish va ro'yxatdan o'tish bir xil oqim:
/// `requestOtp` → email kod, `verifyOtp` → sessiya yaratiladi.
abstract class AuthRepository {
  /// Joriy sessiyadagi foydalanuvchi (session restore). Yo'q bo'lsa `null`.
  Future<User?> getCurrentUser();

  /// Auth holati o'zgarishlari oqimi (real vaqt).
  ///
  /// Backend sessiya o'zgarishlarini (`signedIn`, `signedOut`, token
  /// yangilanishi, sessiya muddati tugashi) domain `User?` ga map qiladi:
  /// foydalanuvchi mavjud → `User`, sessiya yo'q → `null`.
  ///
  /// Domain toza qoladi — Supabase tiplari bu yerga sizib chiqmaydi.
  Stream<User?> authStateChanges();

  /// Email manziliga OTP (kod) yuboradi.
  Future<void> requestOtp(String email);

  /// OTP kodini tekshiradi va sessiya yaratadi. Yangi foydalanuvchi bo'lsa
  /// ham, mavjud bo'lsa ham bir xil — natijada `User` qaytadi.
  Future<User> verifyOtp({required String email, required String code});

  /// Foydalanuvchi profilini yangilaydi.
  /// Supabase `auth.users.userMetadata` ga `full_name` va `phone` yoziladi.
  /// Muvaffaqiyatda yangilangan `User` qaytadi.
  Future<User> updateProfile({required String fullName, String? phone});

  /// Sessiyani tugatadi.
  Future<void> logout();
}
