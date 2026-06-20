/// Auth domain xatolari (sof Dart — `material.dart` import qilinmaydi).
///
/// Infra (Supabase) tiplari domain/presentation qatlamiga sizib chiqmasligi
/// uchun repository infra xatolarini shu domain xatolariga map qiladi.
library;

/// Email OTP yuborish/tekshirishda rate-limit (juda ko'p urinish) xatosi.
///
/// Supabase `over_email_send_rate_limit` kodi yoki HTTP 429 statusiga mos
/// keladi. Presentation qatlami buni aniqlab, foydalanuvchiga lokalizatsiya
/// qilingan do'stona xabar ko'rsatadi (xom exception matni emas).
class AuthRateLimitException implements Exception {
  const AuthRateLimitException([this.message = 'Too many requests']);

  final String message;

  @override
  String toString() => 'AuthRateLimitException: $message';
}
