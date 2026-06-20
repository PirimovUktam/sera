/// Supabase ulanish konfiguratsiyasi (placeholder).
///
/// Qiymatlar `--dart-define` orqali beriladi (maxfiy kalitlar kodga
/// yozilmaydi):
///
/// ```
/// flutter run \
///   --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=eyJhbGci...
/// ```
///
/// Eslatma: bu faqat konfiguratsiya placeholder'i. Supabase initializatsiyasi
/// va auth oqimi keyingi bosqichlarda qo'shiladi — bu fayl hozir hech qayerda
/// chaqirilmaydi.
class SupabaseConfig {
  const SupabaseConfig._();

  /// Supabase loyiha URL'i. Default bo'sh — runtime'da `--dart-define` bilan
  /// beriladi.
  static const String url = String.fromEnvironment('SUPABASE_URL');

  /// Supabase anon (public) kaliti. Default bo'sh.
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Konfiguratsiya berilganligini tekshirish (initializatsiyadan oldin).
  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
