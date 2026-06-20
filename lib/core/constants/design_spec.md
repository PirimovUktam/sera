# Sera — Design Specification

> **YAGONA MANBA (Single Source of Truth)** — barcha UI generatsiyasi shu hujjatga asoslanadi.
> Har qanday rang, shrift, masofa, radius yoki soya — faqat shu yerdan olinadi.
> Hujjat o'zgarsa, butun UI shu o'zgarishga moslashadi.

---

## 1. Brend

| Maydon  | Qiymat                |
| ------- | --------------------- |
| Nomi    | Sera                  |
| Slogan  | "Go'zallik sirlari"   |
| Tillar  | `uz` (O'zbek, asosiy) |
|         | `ru` (Русский)        |
| Market  | O'zbekiston, Qarshi   |
| Soha    | Kosmetika, yuz kremlari |

---

## 2. Rang palitrasi

### 2.1. Asosiy ranglar (primary)

| Token          | HEX / RGBA                      | Qo'llanma                              |
| -------------- | ------------------------------- | -------------------------------------- |
| `primary`      | `#C9956B`                       | Asosiy aksent: tugma, link, brand      |
| `primaryDark`  | `#A87850`                       | Bosilgan holat, narx (`priceText`)     |
| `primaryLight` | `#F5E6D3`                       | Yumshoq fon, chip, tag                 |
| `primaryGlow`  | `rgba(201, 149, 107, 0.25)`     | Glow effekti, hover halo, shimmer base |

### 2.2. Aksent ranglari (accent)

| Token         | HEX       | Qo'llanma                            |
| ------------- | --------- | ------------------------------------ |
| `accent`      | `#D4A0A6` | Ikkilamchi aksent: badge, highlight  |
| `accentDark`  | `#B8848B` | Aksent bosilgan holat                |
| `accentLight` | `#F5E0E3` | Yumshoq aksent fon                   |

### 2.3. Yuza ranglari (surface / background)

| Token        | HEX       | Qo'llanma                            |
| ------------ | --------- | ------------------------------------ |
| `background` | `#FFFBF7` | Sahifa foni (warm off-white)         |
| `surface`    | `#FFFFFF` | Karta, dialog, sheet foni            |
| `surfaceAlt` | `#F8F4F0` | Ikkilamchi yuza, ajratgich, divider  |

### 2.4. Matn ranglari

| Token           | HEX       | Qo'llanma                            |
| --------------- | --------- | ------------------------------------ |
| `textPrimary`   | `#1A1611` | Sarlavha, asosiy matn                |
| `textSecondary` | `#6B6460` | Ikkilamchi matn, label               |
| `textMuted`     | `#A09890` | Hint, placeholder, eski narx         |
| `border`        | `#E8E0D8` | Chegara, ajratgich                   |

### 2.5. Holat ranglari (semantic)

| Token     | HEX       | Qo'llanma                                  |
| --------- | --------- | ------------------------------------------ |
| `success` | `#5CB85C` | Muvaffaqiyat: buyurtma tasdiqlandi         |
| `error`   | `#D9534F` | Xato: validatsiya, tarmoq xatosi           |
| `warning` | `#F0AD4E` | Ogohlantirish: stok kam                    |
| `info`    | `#5BC0DE` | Informatsion bildirgi                      |

---

## 3. Tipografika

### 3.1. Shrift oilalari

| Rol     | Family                | Vaznlar           | Qo'llanma                                 |
| ------- | --------------------- | ----------------- | ----------------------------------------- |
| Display | Cormorant Garamond    | 400, 500, 600, 700 | Brend sarlavhasi, hero, mahsulot nomi    |
| Body    | DM Sans               | 300, 400, 500, 600, 700 | Asosiy matn, label, tugma, narx     |

### 3.2. Matn stillari

> Barcha o'lchamlar **logical pixel** (Flutter `fontSize`).
> `letterSpacing` qiymati pixelda — `TextStyle.letterSpacing` ga to'g'ridan-to'g'ri beriladi.

| Token             | Family   | Size | Weight | Color           | letterSpacing | Decoration   |
| ----------------- | -------- | ---- | ------ | --------------- | ------------- | ------------ |
| `displayLarge`    | Cormorant Garamond | 28   | w700   | `textPrimary`   | -0.5          | —            |
| `displayMedium`   | Cormorant Garamond | 22   | w600   | `textPrimary`   | -0.3          | —            |
| `displaySmall`    | Cormorant Garamond | 18   | w600   | `textPrimary`   | 0             | —            |
| `bodyLarge`       | DM Sans  | 16   | w400   | `textPrimary`   | 0             | —            |
| `bodyMedium`      | DM Sans  | 14   | w400   | `textSecondary` | 0             | —            |
| `bodySmall`       | DM Sans  | 12   | w400   | `textMuted`     | 0             | —            |
| `labelLarge`      | DM Sans  | 14   | w600   | `textSecondary` | 0.5           | —            |
| `labelMedium`     | DM Sans  | 12   | w600   | `textSecondary` | 0             | —            |
| `priceText`       | DM Sans  | 18   | w700   | `primaryDark`   | 0             | —            |
| `priceOld`        | DM Sans  | 14   | w400   | `textMuted`     | 0             | `lineThrough` |

---

## 4. Spacing (8pt grid)

> Barcha padding/margin/gap qiymatlari ushbu shkaladan tanlanadi.
> 8pt grid'ga rioya qilish vizual ritm va izchillikni ta'minlaydi.

| Token  | Qiymat (px) | Tipik qo'llanma                       |
| ------ | ----------- | ------------------------------------- |
| `xs`   | 4           | Ikona-matn orasi, badge ichi          |
| `sm`   | 8           | Tag ichi, kichik gap                  |
| `md`   | 12          | Karta ichi, list-item gap             |
| `base` | 16          | Asosiy padding, sahifa horizontal pad |
| `lg`   | 20          | Karta padding (keng)                  |
| `xl`   | 24          | Bo'limlar orasi, dialog padding       |
| `2xl`  | 32          | Hero blok ichi, katta bo'lim ajratish |
| `3xl`  | 40          | Sahifa vertical pad                   |
| `4xl`  | 48          | Splash, empty-state                   |
| `5xl`  | 64          | Onboarding, marketing hero            |

---

## 5. Radius

| Token     | Qiymat | Qo'llanma                           |
| --------- | ------ | ----------------------------------- |
| `small`   | 8      | Chip, tag, kichik tugma             |
| `medium`  | 12     | Input, kichik karta                 |
| `large`   | 16     | Mahsulot kartasi, banner            |
| `xLarge`  | 24     | Bottom sheet, dialog, hero karta    |
| `full`    | 999    | Avatar, doira tugma, badge          |

---

## 6. Soyalar (Shadows)

> Format: `offset-X offset-Y blur-radius rgba(...)` — Flutter `BoxShadow` ga moslashtiriladi.
> Spread radius = 0 (har doim).

| Token    | offsetX | offsetY | blur | Color                          | Qo'llanma                       |
| -------- | ------- | ------- | ---- | ------------------------------ | ------------------------------- |
| `small`  | 0       | 2       | 8    | `rgba(0, 0, 0, 0.06)`          | Karta, chip — yengil ko'tarilish |
| `medium` | 0       | 4       | 16   | `rgba(0, 0, 0, 0.08)`          | Mahsulot kartasi, ASR navbar    |
| `large`  | 0       | 8       | 32   | `rgba(0, 0, 0, 0.12)`          | Dialog, bottom sheet, FAB       |
| `glow`   | 0       | 8       | 32   | `rgba(201, 149, 107, 0.18)`    | CTA tugma hover, brand glow     |

---

## 7. Narx formatlash (`formatPrice`)

### 7.1. QAT'IY QOIDA

> **Narxlar `double` emas, faqat `int` (tiyinda) sifatida saqlanadi.**
>
> Server, Hive, Bloc state, modellar — barchasi `int tiyin`.
> Foydalanuvchiga ko'rsatishdan **oldingina** `formatPrice` yordamida so'mga aylantiriladi.

### 7.2. Algoritm

1. Tiyin qiymatini 100 ga butun bo'lib so'mga aylantirish (`~/`).
2. So'm satrini orqadan har 3 raqamga **ASCII space** (`' '`) qo'yish.
3. Oxiriga `' so\'m'` qo'shish.

### 7.3. Misollar

| Kirish (tiyin) | Chiqish        |
| -------------- | -------------- |
| `0`            | `0 so'm`       |
| `100`          | `1 so'm`       |
| `89_99`        | `89 so'm` (89.99 tiyin → 89 so'm; tiyin yaxlitlanmagan, hozircha integer truncation) |
| `8_900_000`    | `89 000 so'm`  |
| `12_345_678_900` | `123 456 789 so'm` |

> Eslatma: `~/` butun bo'linish — tiyin qoldig'i tashlab yuboriladi.
> Agar kelajakda kasrli ko'rsatish kerak bo'lsa, alohida `formatPriceWithKopecks` qo'shiladi.

### 7.4. Reference implementatsiya

```dart
static String formatPrice(int tiyin) {
  final som = tiyin ~/ 100;
  final str = som.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write(' ');
    }
    buffer.write(str[i]);
  }
  return '${buffer.toString()} so\'m';
}
```

### 7.5. Joylashuv

- Fayl: `lib/core/utils/formatters.dart`
- Klass: `Formatters` (statik metodlar)
- Chaqiriq: `Formatters.formatPrice(product.priceTiyin)`

---

## 8. Lokalizatsiya — narx satrini ko'rsatish

Ikki tilda ham bir xil format ishlaydi (`123 456 so'm`), chunki `so'm` so'zi o'zbek tilida ham, rus tilidagi savdo kontekstida ham keng tushuniladi. Agar rus UI da `сум` kerak bo'lsa, `Formatters.formatPrice` ga ixtiyoriy `Locale` parametri qo'shiladi (kelajakdagi kengaytma).

---

## 9. Ishlatish qoidalari (UI generatsiyasi uchun)

1. **Hech qachon** raw HEX, raw `TextStyle(fontSize: 14, ...)` yoki magic number ishlatmang. Faqat `AppColors.*`, `AppTextStyles.*`, `AppSizes.*`, `AppRadius.*`, `AppShadows.*` orqali.
2. **Domain qatlami** (`features/*/domain/`) `material.dart` ni import qilmaydi — rang/shriftga umuman tegmaydi.
3. **Narx maydonlari** har doim `int priceTiyin` deb nomlanadi. `double price` taqiqlangan.
4. Yangi komponent qo'shganda — avval shu hujjatdagi tokenlar yetarli ekanligini tekshiring; yetmasa, hujjatga yangi token qo'shing **va keyin** kodga.
5. `TextStyle.copyWith(color: ...)` ga ruxsat bor, ammo asosiy o'lcham/vazn tokenlardan olinishi shart.

---

## 10. Token → Dart fayl xaritasi

| Token guruhi      | Dart manbai                                  |
| ----------------- | -------------------------------------------- |
| Ranglar           | `lib/core/constants/app_colors.dart`         |
| Matn stillari     | `lib/core/constants/app_text_styles.dart`    |
| Spacing, radius   | `lib/core/constants/app_sizes.dart`          |
| Soyalar, dekoratsiya | `lib/core/theme/app_decorations.dart`     |
| `formatPrice`     | `lib/core/utils/formatters.dart`             |
| Theme yig'ish     | `lib/core/theme/app_theme.dart`              |

---

**Versiya:** 1.0
**Holat:** Yagona manba — har qanday UI ishi shu hujjatdan boshlanadi.
