# Mahsulot — Sera

## Qisqacha

**Sera** — O'zbekiston, Qarshi shahri uchun mo'ljallangan kosmetika onlayn-do'koni (asosan yuz kremlari). Mobil ilova foydalanuvchilarga mahsulot katalogi, savat, buyurtma berish va admin paneli orqali katalogni boshqarish imkonini beradi.

## Maqsadli auditoriya va bozor

- **Mintaqa:** O'zbekiston, Qarshi shahri (boshqa shaharlarga kengaytirish kelajakda).
- **Foydalanuvchilar:** mijozlar (oddiy harid) va admin (katalog, buyurtmalar boshqaruvi).
- **Mahsulot kategoriyasi:** kosmetika, asosan yuz kremlari.

## Tillar

- **Asosiy:** o'zbek (`uz`).
- **Qo'shimcha:** rus (`ru`).
- **Ingliz tili — TAQIQLANGAN** (UI matni, log, kommentariya — mahalliy tillarda).

## Pul birligi

- Narxlar **tiyinda** (integer) saqlanadi va manipulyatsiya qilinadi.
- 1 so'm = 100 tiyin.
- `double` tipidagi narx **TAQIQLANGAN**. Maydon nomi `*Tiyin` suffiksi bilan yoziladi (masalan, `priceTiyin`).
- Foydalanuvchiga ko'rsatishdan oldin **`PriceFormatter.format(tiyin)`** orqali formatlanadi.

## Asosiy foydalanuvchi oqimlari

| Oqim         | Qisqa tavsif                                                                       |
| ------------ | ---------------------------------------------------------------------------------- |
| Splash/Auth  | Ilova ochilishi, sessiya tekshiruvi, login/registratsiya.                          |
| Home         | Banner karuseli, mahsulot ro'yxati, kategoriya, qidiruv.                           |
| Product      | Mahsulot tafsiloti, narx, savatga qo'shish, sevimlilarga qo'shish.                 |
| Cart         | Savat (Hive lokal), miqdorni o'zgartirish, jami narx.                              |
| Checkout     | UI qadamlari: manzil → to'lov → tasdiqlash (faqat UI, cubit qadamlarni boshqarmaydi). |
| Orders       | Foydalanuvchi buyurtmalari, holati, tafsilot.                                      |
| Favorites    | Sevimli mahsulotlar (lokal saqlash).                                               |
| Profile      | Profil tahriri, chiqish.                                                           |
| Admin        | Mahsulotlar, buyurtmalar, bannerlarni boshqarish (admin guard orqali himoyalangan).|

## Mahsulot tamoyillari

1. **Bir manba — bir haqiqat:** Dizayn tokenlari `lib/core/constants/design_spec.md` da. UI faqat shu hujjatdagi tokenlardan quriladi.
2. **Loading va Error holatlari** — har bir data-bog'liq ekranda majburiy.
3. **Lokalizatsiya** — barcha foydalanuvchiga ko'rinadigan matn `AppLocalizations` orqali (yoki keyinchalik ko'chiriladigan tarzda uz/ru'da).
4. **Mahalliy kontekst** — sana, narx, telefon raqami formatlari O'zbekiston standartiga moslashtirilgan.
