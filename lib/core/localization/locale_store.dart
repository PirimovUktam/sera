/// Til (locale) kodini saqlash uchun tor interfeys.
///
/// `StorageService` shu interfeysni amalga oshiradi. `LocaleCubit` faqat shu
/// shartnomaga bog'lanadi — bu uni Hive'siz, izolyatsiyada test qilish
/// imkonini beradi (mavjud repository abstraksiyalari bilan bir uslubda).
abstract class LocaleStore {
  /// Saqlangan til kodi. Default odatda `uz`.
  String get language;

  /// Tanlangan til kodini saqlaydi.
  Future<void> setLanguage(String languageCode);
}
