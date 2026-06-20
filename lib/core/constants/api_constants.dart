/// Tarmoq endpointlari va API uchun konstantalar.
class ApiConstants {
  ApiConstants._();

  /// Asosiy URL. Production'da `--dart-define` orqali o'zgartirilishi mumkin.
  static const String baseUrl = String.fromEnvironment(
    'SERA_BASE_URL',
    defaultValue: 'https://api.sera.uz',
  );

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // ---- Endpointlar ----
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';

  static const String products = '/products';
  static const String categories = '/categories';
  static const String banners = '/banners';
  static const String orders = '/orders';
  static const String reviews = '/reviews';
  static const String promoCodes = '/promo-codes';
}
