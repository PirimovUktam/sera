import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/localization/locale_cubit.dart';
import 'package:sera/core/localization/locale_store.dart';

/// In-memory fake — Hive'siz LocaleStore.
class _FakeLocaleStore implements LocaleStore {
  _FakeLocaleStore(this._language);

  String _language;
  int setCallCount = 0;

  @override
  String get language => _language;

  @override
  Future<void> setLanguage(String languageCode) async {
    setCallCount++;
    _language = languageCode;
  }
}

void main() {
  group('LocaleCubit — F4', () {
    test('boshlang\'ich locale storage dan tiklanadi (ru)', () {
      final store = _FakeLocaleStore('ru');
      final cubit = LocaleCubit(store);
      expect(cubit.state, const Locale('ru'));
    });

    test('boshlang\'ich locale storage dan tiklanadi (uz)', () {
      final store = _FakeLocaleStore('uz');
      final cubit = LocaleCubit(store);
      expect(cubit.state, const Locale('uz'));
    });

    test('noma\'lum saqlangan kod fallback uz ga tushadi', () {
      final store = _FakeLocaleStore('en');
      final cubit = LocaleCubit(store);
      expect(cubit.state, const Locale('uz'));
    });

    test('setLocale yangi Locale emit qiladi', () async {
      final store = _FakeLocaleStore('uz');
      final cubit = LocaleCubit(store);

      // Emit'ni setLocale chaqiruvidan OLDIN kuzatamiz (race yo'q).
      final expectation = expectLater(cubit.stream, emits(const Locale('ru')));

      await cubit.setLocale('ru');
      await expectation;

      expect(cubit.state, const Locale('ru'));
      await cubit.close();
    });

    test('setLocale o\'zgarishni storage ga saqlaydi', () async {
      final store = _FakeLocaleStore('uz');
      final cubit = LocaleCubit(store);

      await cubit.setLocale('ru');

      expect(store.language, 'ru');
      expect(store.setCallCount, 1);
      await cubit.close();
    });

    test(
      'setLocale qo\'llab-quvvatlanmaydigan kodni fallback ga tushiradi',
      () async {
        final store = _FakeLocaleStore('uz');
        final cubit = LocaleCubit(store);

        await cubit.setLocale('fr');

        expect(cubit.state, const Locale('uz'));
        expect(store.language, 'uz');
        await cubit.close();
      },
    );
  });
}
