# Loyiha tuzilishi — Sera

## Yuqori darajadagi tuzilish

```
sera/
├── android/, ios/, web/, windows/, macos/, linux/   # Platform proyektlari
├── assets/
│   ├── images/
│   ├── icons/
│   └── lottie/
├── lib/
│   ├── main.dart                                     # Entry point: DI setup → runApp
│   ├── app.dart                                      # SeraApp: MultiBlocProvider + MaterialApp.router
│   ├── core/                                         # Cross-feature infratuzilma
│   ├── features/                                     # Feature-First modullar
│   └── l10n/                                         # ARB + generatsiya qilingan AppLocalizations
├── test/
├── analysis_options.yaml
├── l10n.yaml
├── pubspec.yaml
└── .kiro/                                            # Steering, specs, skills
    ├── steering/
    ├── specs/
    └── skills/
```

## `lib/core/` — umumiy qatlam

`core` **`features` ga bog'liq emas**. Faqat bir tomonlama: `features → core`.

```
lib/core/
├── constants/
│   ├── api_constants.dart        # API endpoint yo'llari
│   ├── app_colors.dart           # AppColors (design_spec dan)
│   ├── app_sizes.dart            # AppSizes, AppRadius (8pt grid)
│   ├── app_text_styles.dart      # AppTextStyles
│   └── design_spec.md            # YAGONA MANBA — UI tokenlar
├── di/
│   └── service_locator.dart      # sl = GetIt.instance, setupServiceLocator()
├── extensions/                   # Dart/Flutter kengaytmalari
├── models/
│   ├── localized_text.dart       # uz/ru matn jufti modeli
│   └── *.freezed.dart, *.g.dart  # Codegen natijalari (qo'lda tahrirlanmaydi)
├── network/
│   ├── api_client.dart           # Dio + Retrofit yig'uvchi
│   └── api_exception.dart        # Tarmoq xatolari modeli
├── router/
│   ├── app_router.dart           # GoRouter + admin guard (redirect)
│   └── route_names.dart          # Marshrut konstantalari
├── services/
│   └── storage_service.dart      # Hive + SharedPreferences fasadasi
├── theme/
│   ├── app_decorations.dart      # AppShadows va dekoratsiya
│   └── app_theme.dart            # ThemeData yig'uvchi
├── utils/
│   ├── debouncer.dart            # Debouncer (300ms — qidiruvda majburiy)
│   ├── formatters.dart           # PriceFormatter, DateFormatter
│   └── validators.dart           # AppValidators
└── widgets/
    └── main_shell.dart           # Bottom-nav skaffold (ShellRoute)
```

## `lib/features/` — Feature-First arxitektura

Har bir feature **uchta qatlam** ichidagi standart skeletga ega: `data/`, `domain/`, `presentation/`.

```
lib/features/<feature>/
├── data/
│   ├── datasources/              # Remote (Retrofit) yoki local (Hive)
│   ├── models/                   # DTO (freezed + json_serializable)
│   └── repositories/             # *RepositoryImpl yoki Hive*Repository
├── domain/                       # *** material.dart import TAQIQLANGAN ***
│   ├── entities/                 # Sof Dart modellari
│   └── repositories/             # *Repository abstrakt interfeyslari
└── presentation/
    ├── cubit/                    # *Cubit + *State (sealed; Loading va Error majburiy)
    ├── pages/                    # *Page widgetlari (sahifa darajasi)
    └── widgets/                  # Sahifa ichidagi karta/tugmalar (*Card, *Button)
```

### Mavjud featurelar

| Feature     | Maqsadi                                                                          |
| ----------- | -------------------------------------------------------------------------------- |
| `splash/`   | Ilova ochilishida sessiya tekshiruvi va navigatsiya.                             |
| `auth/`     | Login, registratsiya, sessiya holati.                                            |
| `home/`     | Mahsulot ro'yxati, kategoriya, qidiruv. **`banner` Home cubit'iga qo'shilmaydi.**|
| `banner/`   | **Alohida feature** — banner karuseli; `Banner` modeli `material.Banner` bilan to'qnashadi (`hide Banner` yoki `as app` prefiks). |
| `product/`  | Mahsulot tafsiloti, ProductCubit.                                                |
| `cart/`     | Savat (Hive lokal): `HiveCartRepository`, `CartCubit`.                           |
| `checkout/` | Buyurtma yaratish. **Qadamlar (manzil → to'lov → tasdiqlash) faqat UI'da** (PageView/Stepper); `CheckoutCubit` qadamlarni boshqarmaydi. |
| `orders/`   | Foydalanuvchi buyurtmalari va tafsilot.                                          |
| `favorites/`| Sevimlilar (lokal `StorageService` orqali).                                      |
| `profile/`  | Profil ko'rinishi va tahriri.                                                    |
| `admin/`    | Admin panel: mahsulot, buyurtma, banner boshqaruvi. **`GoRouter.redirect` orqali `isAdmin` guardi.** |

## `lib/l10n/`

```
lib/l10n/
├── app_uz.arb                    # Template (l10n.yaml da ko'rsatilgan)
├── app_ru.arb                    # Rus tarjimalari
├── app_localizations.dart        # Generatsiya — qo'lda tahrirlanmaydi
├── app_localizations_uz.dart     # Generatsiya
└── app_localizations_ru.dart     # Generatsiya
```

Yangi matn qo'shganda: ikkala ARB faylga ham yozing, so'ng `flutter gen-l10n`.

## Bog'liqlik qoidalari

```
features/<x> ──▶ core
features/<x> ──▶ features/<y>     (faqat bir tomonlama, siklik TAQIQLANGAN)
features/<x>/presentation ──▶ features/<x>/domain
features/<x>/data         ──▶ features/<x>/domain
features/<x>/domain       ──▶ (sof Dart, material.dart YO'Q)
core ──▶ (features ga BOG'LIQ EMAS)
```

## Codegen artefaktlari

- `*.freezed.dart`, `*.g.dart` — `build_runner` natijasi, **qo'lda tahrirlanmaydi**.
- O'zgarish kerak bo'lsa — manba `.dart` faylini o'zgartiring va codegen'ni qayta ishga tushiring.

## Yangi feature qo'shish — qisqa cheklist

1. `lib/features/<name>/{data,domain,presentation}/` skeletini yarating.
2. `domain/entities` da sof modellar, `domain/repositories` da abstrakt interfeys.
3. `data/repositories` da implementatsiya (`*RepositoryImpl` yoki `Hive*Repository`).
4. `presentation/cubit` da `*Cubit` + sealed `*State` (`Initial`/`Loading`/`Loaded`/`Error`).
5. `service_locator.dart` ga registratsiya qo'shing (repositorylar `registerLazySingleton`).
6. `app.dart` da `BlocProvider` (agar global kerak bo'lsa).
7. `route_names.dart` ga marshrut va `app_router.dart` ga `GoRoute` qo'shing.
8. Lokalizatsiya kalitlarini `app_uz.arb` va `app_ru.arb` ga qo'shing.
9. Domain qatlamida `material.dart` yo'qligini va siklik importlar paydo bo'lmaganligini tekshiring.
