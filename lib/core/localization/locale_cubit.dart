import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'locale_store.dart';

/// Ilova tilini boshqaruvchi Cubit.
///
/// - Boshlang'ich qiymat `LocaleStore` (StorageService) dan o'qiladi —
///   ya'ni saqlangan til ishga tushishda tiklanadi.
/// - `setLocale` til kodini saqlaydi va yangi `Locale` emit qiladi —
///   `MaterialApp.router` reaktiv yangilanadi.
///
/// State to'g'ridan-to'g'ri `Locale` — qo'shimcha state klassi shart emas.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._store) : super(Locale(_resolve(_store.language)));

  final LocaleStore _store;

  /// Qo'llab-quvvatlanadigan til kodlari (uz asosiy, ru qo'shimcha).
  static const Set<String> supportedLanguageCodes = {'uz', 'ru'};
  static const String _fallback = 'uz';

  /// Noma'lum kodni xavfsiz fallback'ga tushiradi.
  static String _resolve(String code) =>
      supportedLanguageCodes.contains(code) ? code : _fallback;

  /// Tilni o'zgartiradi: storage'ga saqlaydi va yangi Locale emit qiladi.
  /// Qo'llab-quvvatlanmaydigan kod fallback (uz) bilan almashtiriladi.
  Future<void> setLocale(String languageCode) async {
    final resolved = _resolve(languageCode);
    await _store.setLanguage(resolved);
    emit(Locale(resolved));
  }
}
