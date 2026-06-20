# Sera

**Sera** — O'zbekiston, Qarshi shahri uchun mo'ljallangan kosmetika onlayn-do'koni (asosan yuz kremlari). Flutter asosidagi mobil ilova: mahsulot katalogi, savat, buyurtma berish va admin paneli orqali katalogni boshqarish.

- **Tillar:** o'zbek (`uz`, asosiy), rus (`ru`)
- **Pul birligi:** narxlar **tiyinda** (integer) saqlanadi va manipulyatsiya qilinadi (1 so'm = 100 tiyin). `double` narx **ishlatilmaydi**.
- **Bozor:** O'zbekiston, Qarshi (kelajakda boshqa shaharlarga kengaytirish).

---

## ⚠️ Talablar (muhim — birinchi o'qing)

| Komponent | Versiya | Izoh |
| --------- | ------- | ---- |
| Flutter   | **beta channel** (3.45+) | **Majburiy** — pastdagi sababga qarang |
| Dart      | 3.13+ (beta SDK bilan birga keladi) | Null-safety majburiy |

### Nega beta channel majburiy?

Loyiha kod generatsiyasi (`build_runner` + `freezed` + `json_serializable` + `retrofit_generator`) uchun yangi `dart build` hook infratuzilmasiga bog'liq. Bu infratuzilma transitive bog'liqliklar orqali (`path_provider` → `hooks` → `code_assets`) talab qilinadi va **faqat Flutter beta (3.45+) / Dart 3.13+** da to'liq ishlaydi.

**Stable channel'da `dart run build_runner build` quyidagi xato bilan to'xtaydi:**

```
'dart compile' does not support build hooks, use 'dart build' instead.
```

> **Eslatma:** Bu vaqtinchalik talab. Flutter stable `dart build` ni to'liq qo'llab-quvvatlagach (yo'l xaritasida bor), loyiha stable channel'ga qaytariladi.

### Beta channel'ga o'tish

```bat
flutter channel beta
flutter upgrade
flutter --version
```

`flutter --version` chiqishida `channel beta` va `Dart 3.13+` ko'rinishi kerak.

---

## Boshlang'ich sozlash (birinchi marta)

Loyihani clone qilgandan keyin, quyidagi ketma-ketlikni **aynan shu tartibda** bajaring:

```bat
:: 1. Beta channel (yuqoriga qarang)
flutter channel beta
flutter upgrade

:: 2. Paketlarni o'rnatish
flutter pub get

:: 3. Lokalizatsiya kodini generatsiya qilish (AppLocalizations)
flutter gen-l10n

:: 4. Kod generatsiyasi (freezed / json_serializable / retrofit)
dart run build_runner build --delete-conflicting-outputs

:: 5. Supabase konfiguratsiyasi (pastdagi "Supabase sozlash" bo'limiga qarang)
::    dart_defines.json faylini yarating

:: 6. Ishga tushirish (Supabase kalitlari bilan)
flutter run --dart-define-from-file=dart_defines.json
```

> 3 va 4-qadamlarsiz ilova kompilyatsiya bo'lmaydi: `AppLocalizations` va `*.freezed.dart` / `*.g.dart` fayllari yetishmaydi.
>
> 5-qadamsiz (Supabase kalitlarsiz) ilova ishga tushadi, lekin auth "unauthenticated" holatida qoladi va OTP ishlamaydi (`UnconfiguredAuthRepository` fallback).

---

## Supabase sozlash (lokal development)

Supabase kalitlari `--dart-define` orqali beriladi — ular **kodga yozilmaydi** (maxfiy).

1. Shablon nusxasini oling:
   ```bat
   copy dart_defines.example.json dart_defines.json
   ```
   (PowerShell: `Copy-Item dart_defines.example.json dart_defines.json`)

2. `dart_defines.json` ni o'z Supabase loyiha qiymatlaringiz bilan to'ldiring
   (Supabase dashboard → Settings → API):
   ```json
   {
     "SUPABASE_URL": "https://xxxx.supabase.co",
     "SUPABASE_ANON_KEY": "eyJhbGci..."
   }
   ```
   > `anon public` kalitini ishlating — **`service_role` EMAS** (u mijoz ilovasiga qo'yilmaydi).

3. Ilovani konfiguratsiya bilan ishga tushiring:
   ```bat
   flutter run --dart-define-from-file=dart_defines.json
   ```

> `dart_defines.json` `.gitignore` da — commit qilinmaydi. Faqat `dart_defines.example.json` (bo'sh shablon) versiya nazoratida.

---

## Kod generatsiyasi (build_runner) workflow

`freezed`, `json_serializable`, `retrofit_generator` — barchasi `build_runner` orqali ishlaydi. Model (`*.dart` manba) o'zgartirilganda generatsiyani qayta ishga tushirish kerak.

```bat
:: Bir martalik build (generatsiya qilingan fayllarni qayta yaratadi)
dart run build_runner build --delete-conflicting-outputs

:: Watch rejimi — manba o'zgarganda avtomatik qayta generatsiya
:: (alohida terminalda ishga tushiring)
dart run build_runner watch --delete-conflicting-outputs
```

**Qachon qayta ishga tushirish kerak:**
- `@freezed` modeli qo'shilsa/o'zgartirilsa (`lib/core/models/`, `lib/features/*/data/models/`)
- Retrofit API klassi o'zgartirilsa
- `*.freezed.dart` / `*.g.dart` fayllar "yo'q" yoki "eskirgan" xatosi chiqsa

> Generatsiya qilingan fayllar (`*.freezed.dart`, `*.g.dart`, `lib/l10n/app_localizations*.dart`) **qo'lda tahrirlanmaydi** va `analysis_options.yaml`'da lint tekshiruvidan chiqarilgan.

---

## Lokalizatsiya (gen-l10n) workflow

ARB fayllari: `lib/l10n/app_uz.arb` (template) va `lib/l10n/app_ru.arb`.

```bat
:: ARB o'zgartirilgandan keyin AppLocalizations ni qayta generatsiya qilish
flutter gen-l10n
```

**Yangi matn kaliti qo'shganda:**
1. `lib/l10n/app_uz.arb` ga kalitni qo'shing.
2. `lib/l10n/app_ru.arb` ga ruscha tarjimasini qo'shing.
3. `flutter gen-l10n` ishga tushiring.
4. UI'da `AppLocalizations.of(context).<key>` orqali foydalaning.

> `l10n.yaml` konfiguratsiyasi mavjud — `flutter gen-l10n` shu fayldagi sozlamalardan foydalanadi.

---

## Foydali buyruqlar

> Windows `cmd` uchun. Loyiha ildizidan ishga tushiriladi.

| Vazifa | Buyruq |
| ------ | ------ |
| Paketlarni o'rnatish | `flutter pub get` |
| Statik tahlil (lint) | `flutter analyze` |
| Format | `dart format .` |
| Codegen (bir martalik) | `dart run build_runner build --delete-conflicting-outputs` |
| Codegen (watch — alohida terminal) | `dart run build_runner watch --delete-conflicting-outputs` |
| L10n generatsiyasi | `flutter gen-l10n` |
| Testlar | `flutter test` |
| Bitta test fayli | `flutter test test\path\to\file_test.dart` |
| Debug run (alohida terminal) | `flutter run --dart-define-from-file=dart_defines.json` |
| Android relizi | `flutter build apk --release` |
| Bundle (Play Store) | `flutter build appbundle --release` |
| iOS relizi | `flutter build ipa --release` |

> Watch yoki dev-server (`flutter run`, `build_runner watch`) — uzoq davom etuvchi jarayonlar; alohida terminalda ishga tushiring.

---

## Arxitektura

- **Pattern:** Clean, **Feature-First**.
- **State:** `flutter_bloc` (Cubit) — boshqa state kutubxonalari ishlatilmaydi.
- **Navigation:** `go_router` (`RouteNames` konstantalari orqali, admin guard `redirect` da).
- **DI:** `get_it` (global `sl` alias; `setupServiceLocator()` `main.dart`'da `runApp`'dan oldin).
- **Network:** `dio` + `retrofit` (`ApiClient` orqali; token `StorageService`'dan).
- **Local storage:** `hive` + `hive_flutter` (savat, sevimlilar — `StorageService` orqali).
- **Serialization:** `freezed` + `json_serializable`.
- **L10n:** `flutter_localizations` + `intl` (`uz`, `ru`).

### Qatlam bog'liqlik qoidalari

```
features/<x> ──▶ core
features/<x> ──▶ features/<y>     (faqat bir tomonlama, siklik TAQIQLANGAN)
features/<x>/presentation ──▶ features/<x>/domain
features/<x>/data         ──▶ features/<x>/domain
features/<x>/domain       ──▶ (sof Dart, material.dart YO'Q)
core ──▶ (features ga BOG'LIQ EMAS)
```

### Asosiy konventsiyalar

- Narx maydonlari `int` va `*Tiyin` suffiksi bilan; ko'rsatishdan oldin `PriceFormatter.format(tiyin)`.
- UI tokenlari faqat `lib/core/constants/design_spec.md`'dan (`AppColors`, `AppTextStyles`, `AppSizes`/`AppRadius`).
- Cubit state'lar `sealed`; `Loading` va `Error` holatlari majburiy.
- `domain/` qatlami `material.dart` import qilmaydi.

> Batafsil: `.kiro/steering/structure.md`, `.kiro/steering/tech.md`, `.kiro/steering/product.md`.

---

## Loyiha tuzilishi

```
lib/
├── main.dart                 # Entry point: DI setup → runApp
├── app.dart                  # SeraApp: MultiBlocProvider + MaterialApp.router
├── core/                     # Cross-feature infratuzilma
│   ├── constants/            # design_spec.md, AppColors, AppTextStyles, AppSizes, api_constants
│   ├── di/                   # service_locator.dart (sl)
│   ├── localization/         # LocaleCubit, LocaleStore
│   ├── models/               # Umumiy modellar (LocalizedText, CartItem, Address, ...)
│   ├── network/              # ApiClient, ApiException
│   ├── router/               # app_router.dart, route_names.dart, GoRouterRefreshStream
│   ├── services/             # StorageService (Hive)
│   ├── theme/                # app_theme.dart, app_decorations.dart
│   ├── utils/                # PriceFormatter, AppValidators, Debouncer
│   └── widgets/              # main_shell.dart (bottom-nav)
├── features/                 # Feature-First modullar
│   ├── splash/ auth/ home/ banner/ product/ cart/
│   ├── checkout/ orders/ favorites/ profile/ admin/
│   └── <feature>/{data,domain,presentation}/
└── l10n/                     # ARB + generatsiya qilingan AppLocalizations
```

Har bir feature standart skeletga ega: `data/` (datasources, models, repositories), `domain/` (entities, repositories — sof Dart), `presentation/` (cubit, pages, widgets).

---

## Troubleshooting

| Muammo | Sabab va yechim |
| ------ | --------------- |
| `'dart compile' does not support build hooks` | Stable channel'dasiz. `flutter channel beta && flutter upgrade` (yuqoriga qarang). |
| `Target of URI doesn't exist: 'app_localizations.dart'` | `flutter gen-l10n` ishga tushirilmagan. Uni bajaring. |
| `*.freezed.dart` / `*.g.dart` topilmadi / eskirgan | `dart run build_runner build --delete-conflicting-outputs` ishga tushiring. |
| `Unable to locate asset ... fonts/...` | Shrift fayllari yetishmaydi. `assets/fonts/`'da `CormorantGaramond-VariableFont_wght.ttf` va `DMSans-VariableFont_opsz_wght.ttf` borligini tekshiring, so'ng `flutter pub get` + `flutter clean`. |
| Matn system shriftida ko'rinmoqda (dizayn shrifti emas) | `flutter clean` → `flutter pub get` → qayta build. Shriftlar `pubspec.yaml`'da e'lon qilingan. |
| Codegen build script kompilyatsiya xatosi | `flutter clean` → `flutter pub get` → codegen'ni qayta ishga tushiring. |
| Til o'zgarishi saqlanmayapti | `LocaleCubit` `StorageService` orqali saqlaydi; til tanlash UI hali ulanmagan (rejada). |

---

## Litsenziya va shriftlar

Shriftlar (Cormorant Garamond, DM Sans) SIL Open Font License (OFL) ostida. Litsenziya matnlari: `assets/fonts/OFL-CormorantGaramond.txt`, `assets/fonts/OFL-DMSans.txt`.
