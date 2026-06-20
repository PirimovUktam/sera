import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/extensions/localized_text_extension.dart';
import 'package:sera/core/localization/locale_cubit.dart';
import 'package:sera/core/localization/locale_store.dart';
import 'package:sera/core/models/localized_text.dart';

/// `LocaleStore` ning in-memory fake'i — Hive'siz.
class _FakeLocaleStore implements LocaleStore {
  _FakeLocaleStore(this._language);
  String _language;

  @override
  String get language => _language;

  @override
  Future<void> setLanguage(String code) async => _language = code;
}

/// `LocalizedTextX.localized(context)` extension testlari.
///
/// `BuildContext` kerak bo'lgani uchun `testWidgets` ishlatiladi.
/// `LocaleCubit` `BlocProvider` orqali widget daraxtiga ulanadi.
void main() {
  const text = LocalizedText(uz: 'Krem', ru: 'Крем');

  Widget wrap({required String lang, required Widget child}) {
    return BlocProvider<LocaleCubit>(
      create: (_) => LocaleCubit(_FakeLocaleStore(lang)),
      child: child,
    );
  }

  group('LocalizedTextX.localized', () {
    testWidgets('uz locale → uz matn qaytaradi', (tester) async {
      String? result;
      await tester.pumpWidget(
        wrap(
          lang: 'uz',
          child: Builder(
            builder: (context) {
              result = text.localized(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(result, 'Krem');
    });

    testWidgets('ru locale → ru matn qaytaradi', (tester) async {
      String? result;
      await tester.pumpWidget(
        wrap(
          lang: 'ru',
          child: Builder(
            builder: (context) {
              result = text.localized(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(result, 'Крем');
    });

    testWidgets('noma\'lum locale → uz fallback qaytaradi', (tester) async {
      // LocaleCubit noma'lum kodni 'uz' ga tushiradi — shuning uchun
      // bu test LocaleCubit._resolve bilan birgalikda ishlaydi.
      String? result;
      await tester.pumpWidget(
        wrap(
          lang: 'fr', // qo'llab-quvvatlanmaydi → uz fallback
          child: Builder(
            builder: (context) {
              result = text.localized(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(result, 'Krem');
    });
  });
}
