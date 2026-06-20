# Sera App — Texnik Qoidalar

> Loyiha kontekstida har sessiyada avtomatik ulanadi.
> Har qanday yangi kod va o'zgartirish shu qoidalarga qat'iy mos kelishi shart.

## Loyiha konteksti

- **Nomi:** Sera — kosmetika e-commerce (yuz kremlari)
- **Market:** O'zbekiston, Qarshi shahri
- **Tillar:** uz (asosiy), ru — ingliz **TAQIQLANGAN**
- **Narxlar:** TIYINDA (int) — `double` TAQIQLANGAN, 1 so'm = 100 tiyin

## Stack (o'zgarmas)

- Flutter 3.x, Dart 3.x, null-safety majburiy
- **State:** `flutter_bloc` (Cubit) — boshqa hech narsa
- **Navigation:** `go_router`
- **L10n:** `flutter_localizations` (uz, ru)
- **Serializatsiya:** `freezed` + `json_serializable`
- **DI:** `get_it` (`sl` alias)
- **Local storage:** Hive (StorageService orqali)
- **Networking:** Dio + Retrofit (ApiClient orqali)

## Qat'iy cheklovlar

1. Narxlar **faqat `int`** va **TIYINDA** — `double price` taqiqlangan, maydon nomi `*Tiyin` suffix bilan
2. **Domain qatlamiga `package:flutter/material.dart` import TAQIQLANGAN** — `features/*/domain/` faqat sof Dart va modellar
3. **Siklik importlar TAQIQLANGAN** — `core` qatlami `features` ga bog'liq emas; `features` o'rtasidagi import faqat **bir tomonlama**
4. **Feature-First arxitektura MAJBURIY** — `features/<name>/{data,domain,presentation}/`
5. **Barcha rang, shrift, o'lcham, radius, soya** — faqat `lib/core/constants/design_spec.md` dan; raw HEX yoki `TextStyle(fontSize: 14, ...)` taqiqlangan
6. **Margin / padding / radius** — 8pt grid'dan (`AppSizes.xs..xl5`, `AppRadius.small..full`); ad-hoc qiymat taqiqlangan
7. **Loading va Error holatlari** — barcha cubit va data-bog'liq widget'larda majburiy

## Naming

| Element | Konvensiya |
|---|---|
| Fayl nomlari | `snake_case` |
| Klasslar | `PascalCase` |
| Sahifa widget'lari | `*Page` (`HomePage`, `LoginPage`) |
| Karta widget'lari | `*Card` |
| Tugma widget'lari | `*Button` |
| Cubit | `*Cubit` |
| State | `*State` (sealed class) |
| Repository | `*Repository` (interface), `*RepositoryImpl` yoki `Hive*Repository` |

## Foydalanish kalitlari

- Narx formatlash: **`PriceFormatter.format(tiyin)`** — boshqa joyda format qilish taqiqlangan
- Sana formatlash: `DateFormatter.formatOrderDate(isoDate)`
- Validatorlar: `AppValidators.email/phone/password/required`
- Debouncer: `Debouncer(milliseconds: 300)` — qidiruvda majburiy

## Arxitektura qoidalari

- **Banner** alohida feature: `features/banner/` (Home cubit'iga qo'shilmaydi)
- **Checkout qadamlari** (address → payment → confirm) **faqat UI**'da (`PageView` yoki `Stepper`); `CheckoutCubit` qadamlarni boshqarmaydi
- **Admin guard:** `GoRouter.redirect` da `isAdmin` tekshiriladi (`/admin/...` route'lariga)
- **Banner model** nomi `flutter/material.dart` `Banner` widget bilan to'qnashadi — `import '...' hide Banner;` yoki `as app` prefix ishlatish

## Kod yozishda tekshiruv ro'yxati

Har yangi widget yoki kod yozayotganda:

- [ ] Narx maydoni `int *Tiyin` deb nomlanganmi?
- [ ] `material.dart` domain qatlamiga import qilinmaganmi?
- [ ] Padding/margin `AppSizes.*` dan olinganmi?
- [ ] Rang `AppColors.*` dan, shrift `AppTextStyles.*` dan olinganmi?
- [ ] Cubit'da `Loading` va `Error` state'lar bormi?
- [ ] Matn `AppLocalizations.of(context).key` orqali olinmoqdami (yoki to'g'ridan-to'g'ri uz hardcode'mi va u keyinroq lokalizatsiyaga ko'chirilishi kerakmi)?
- [ ] Fayl nomi `snake_case`, klass `PascalCase` mi?

## Muhim fayllar (yagona manbalar)

| Fayl | Maqsad |
|---|---|
| `lib/core/constants/design_spec.md` | UI tokenlar (rang, shrift, o'lcham, soya, narx format) |
| `lib/core/theme/app_theme.dart` | `ThemeData` — design_spec'ga bog'langan |
| `lib/core/utils/formatters.dart` | `PriceFormatter`, `DateFormatter` |
| `lib/core/router/route_names.dart` | Marshrutlar — string-literal taqiqlangan |
| `lib/l10n/app_uz.arb`, `app_ru.arb` | Tarjima manbalari |
| `lib/core/di/service_locator.dart` | `sl<T>()` ro'yxatga olish nuqtasi |
