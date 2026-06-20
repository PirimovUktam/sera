# Texnik stack — Sera

## Asosiy stack

| Sohasi        | Tanlov                                  | Izoh                                          |
| ------------- | --------------------------------------- | --------------------------------------------- |
| Framework     | Flutter 3.x                             | `uses-material-design: true`                  |
| Til           | Dart 3.x (`sdk: ^3.10.8`)               | Null-safety **majburiy**                      |
| State         | `flutter_bloc` ^9.1.1 (Cubit)           | Boshqa state kutubxonalari **TAQIQLANGAN**    |
| Equality      | `equatable` ^2.0.7                      | State/value object'larda                      |
| DI            | `get_it` ^7.7.0                         | Global `sl` alias                             |
| Routing       | `go_router` ^16.3.0                     | `RouteNames` orqali, string-literal taqiqlangan |
| Network       | `dio` ^5.9.0 + `retrofit` ^4.7.3        | `ApiClient` orqali, token `StorageService` dan |
| Local storage | `hive` ^2.2.3 + `hive_flutter` ^1.1.0   | Savat, sevimlilar; `StorageService` orqali    |
| Prefs         | `shared_preferences` ^2.5.3             | Kichik flag/sozlamalar                        |
| Serialization | `freezed` ^3.2.3 + `json_serializable` ^6.11.1 | Modellar uchun                          |
| L10n          | `flutter_localizations` + `intl`        | `lib/l10n/app_uz.arb` (template), `app_ru.arb` |
| UI media      | `cached_network_image`, `shimmer`, `carousel_slider`, `smooth_page_indicator`, `lottie`, `flutter_rating_bar`, `badges` | |
| Test          | `flutter_test`, `bloc_test` ^10.0.0     |                                                |
| Lints         | `flutter_lints` ^6.0.0                  | `analysis_options.yaml` orqali                |

## Codegen

`freezed`, `json_serializable`, `retrofit_generator` — barchasi `build_runner` orqali ishlaydi.

## Umumiy buyruqlar (Windows cmd)

> Loyihaning ildizidan ishga tushiriladi. `&` cmd'da buyruq ajratuvchi.

| Vazifa                                       | Buyruq                                                                         |
| -------------------------------------------- | ------------------------------------------------------------------------------ |
| Paketlarni o'rnatish                         | `flutter pub get`                                                              |
| Statik tahlil (lint)                         | `flutter analyze`                                                              |
| Format                                       | `dart format .`                                                                |
| Codegen (bir martalik)                       | `dart run build_runner build --delete-conflicting-outputs`                     |
| Codegen (watch — alohida terminalda)         | `dart run build_runner watch --delete-conflicting-outputs`                     |
| L10n generatsiyasi                           | `flutter gen-l10n`                                                             |
| Testlar                                      | `flutter test`                                                                 |
| Bitta test fayli                             | `flutter test test\path\to\file_test.dart`                                     |
| Debug run (alohida terminalda)               | `flutter run`                                                                  |
| Android relizi                               | `flutter build apk --release`                                                  |
| Bundle (Play Store)                          | `flutter build appbundle --release`                                            |
| iOS relizi                                   | `flutter build ipa --release`                                                  |
| `pubspec.lock` ni yangilash                  | `flutter pub upgrade`                                                          |

> **Eslatma:** Watch yoki dev-server (`flutter run`, `build_runner watch`) — agent terminalida emas, foydalanuvchi terminalida ishga tushiriladi.

## Kod konvensiyalari

- **Null-safety:** har doim majburiy.
- **Importlar:** `package:` importlari avval, keyin nisbiy importlar; alifbo tartibida.
- **Domain qatlami** (`features/<x>/domain/`) `package:flutter/material.dart` ni **import qilmaydi** — faqat sof Dart va modellar.
- **`features` o'rtasidagi importlar bir tomonlama**, siklik bog'liqlik **taqiqlangan**.
- **`core` qatlami `features` ga bog'liq emas.**
- **Naming:** fayllar `snake_case`, klasslar `PascalCase`, sahifalar `*Page`, kartalar `*Card`, tugmalar `*Button`, cubitlar `*Cubit`, state'lar `*State` (sealed), repository — interfeys `*Repository`, implementatsiya `*RepositoryImpl` yoki `Hive*Repository`.

## Dizayn tokenlari (faqat shu manbalar)

| Maqsad         | Manba                                          |
| -------------- | ---------------------------------------------- |
| Spec           | `lib/core/constants/design_spec.md`            |
| Ranglar        | `AppColors` (`lib/core/constants/app_colors.dart`) |
| Matn stillari  | `AppTextStyles` (`lib/core/constants/app_text_styles.dart`) |
| O'lchamlar     | `AppSizes`, `AppRadius` (`lib/core/constants/app_sizes.dart`) |
| Soya/dekoratsiya | `lib/core/theme/app_decorations.dart`        |
| Theme yig'ish  | `lib/core/theme/app_theme.dart`                |

Raw HEX, ad-hoc `TextStyle(fontSize: ...)`, magic spacing qiymatlari — **taqiqlangan**.

## Format va validatsiya yordamchilari

- **Narx:** `PriceFormatter.format(tiyin)` (`lib/core/utils/formatters.dart`).
- **Sana:** `DateFormatter.formatOrderDate(isoDate)`.
- **Validatorlar:** `AppValidators.email/phone/password/required` (`lib/core/utils/validators.dart`).
- **Debounce:** qidiruvda majburiy — `Debouncer(milliseconds: 300)`.

## Networking

- `ApiClient` — yagona Dio yig'uvchi; auth token har bir so'rovga `StorageService.authToken` dan olinadi.
- Xatolar `ApiException` ga mapping qilinadi.
- API yo'l konstantalari `lib/core/constants/api_constants.dart` da.

## DI

- Bitta global `sl = GetIt.instance`.
- `setupServiceLocator()` `main.dart` da `runApp` dan **oldin** chaqiriladi.
- Servislar `registerSingleton`, repositorylar `registerLazySingleton`.

## Lokalizatsiya

- ARB fayllari: `lib/l10n/app_uz.arb` (template), `app_ru.arb`.
- Kalit qo'shganda — har ikkala faylni yangilang va `flutter gen-l10n` ishga tushiring.
- Ekranda `AppLocalizations.of(context).<key>` orqali olinadi.
