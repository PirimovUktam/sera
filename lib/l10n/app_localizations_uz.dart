// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appName => 'Sera';

  @override
  String get appSlogan => 'Go\'zallik sirlari';

  @override
  String get navHome => 'Bosh sahifa';

  @override
  String get navCatalog => 'Katalog';

  @override
  String get navCategories => 'Kategoriya';

  @override
  String get navCart => 'Savat';

  @override
  String get navOrders => 'Buyurtmalar';

  @override
  String get navProfile => 'Profil';

  @override
  String get searchHint => 'Mahsulot qidirish...';

  @override
  String searchResults(int count) {
    return '$count ta natija';
  }

  @override
  String get searchEmpty => 'Hech narsa topilmadi';

  @override
  String get searchEmptyDesc => 'Boshqa so\'z bilan qidirib ko\'ring';

  @override
  String get popularSearches => 'Ommabop qidiruvlar';

  @override
  String get categoryTitle => 'Kategoriyalar';

  @override
  String get noCategories => 'Kategoriyalar yo\'q';

  @override
  String get popularProducts => 'Ommabop mahsulotlar';

  @override
  String get featuredProducts => 'Tavsiya etamiz';

  @override
  String get homeNewProducts => 'Yangi mahsulotlar';

  @override
  String get noProductsYet => 'Hozircha mahsulot yo\'q';

  @override
  String get newArrivals => 'Yangi kelganlar';

  @override
  String get discounts => 'Chegirmalar';

  @override
  String get categoryProductsTitle => 'Mahsulotlar';

  @override
  String get noProductsInCategory => 'Bu kategoriyada mahsulot yo\'q';

  @override
  String get allProducts => 'Barcha mahsulotlar';

  @override
  String productsCount(int count) {
    return '$count ta mahsulot';
  }

  @override
  String get addToCart => 'Savatga';

  @override
  String get addToCartLong => '🛒 Savatga qo\'shish';

  @override
  String get inStock => 'Mavjud';

  @override
  String get outOfStock => 'Tugagan';

  @override
  String get newBadge => 'Yangi';

  @override
  String get saleBadge => 'Chegirma';

  @override
  String get sizeSelect => 'Hajm tanlash';

  @override
  String get selectSize => 'Hajmni tanlang';

  @override
  String get productDetailTitle => 'Mahsulot';

  @override
  String get notAvailable => 'Mavjud emas';

  @override
  String get addToCartButton => 'Savatga qo\'shish';

  @override
  String addedToCartNamed(String name) {
    return '$name savatga qo\'shildi';
  }

  @override
  String get skinType => 'Teri turi';

  @override
  String get ingredients => 'Tarkibi';

  @override
  String get description => 'Tavsif';

  @override
  String get reviews => 'Sharhlar';

  @override
  String get relatedProducts => 'O\'xshash mahsulotlar';

  @override
  String get noReviews => 'Hali sharh yo\'q';

  @override
  String get cartTitle => 'Savatingiz';

  @override
  String get cartEmpty => 'Savat bo\'sh';

  @override
  String get cartEmptyDesc => 'Mahsulotlarni savatga qo\'shing';

  @override
  String get goShopping => 'Xarid qilish';

  @override
  String get subtotal => 'Mahsulotlar';

  @override
  String get delivery => 'Yetkazish';

  @override
  String get free => 'Bepul';

  @override
  String get total => 'Jami';

  @override
  String get promoHint => 'Promo kod kiriting';

  @override
  String get apply => 'Qo\'llash';

  @override
  String get checkout => 'Raslashtirishga o\'tish →';

  @override
  String get clearCart => '🗑️ Savatni tozalash';

  @override
  String get clear => 'Tozalash';

  @override
  String get clearCartTitle => 'Savatni tozalash';

  @override
  String get clearCartConfirm =>
      'Barcha mahsulotlarni savatdan olib tashlamoqchimisiz?';

  @override
  String get dialogCancel => 'Bekor';

  @override
  String get cartEmptyHint => 'Mahsulotlarni savatga qo\'shib, buyurtma bering';

  @override
  String get promoCodeHint => 'Promokod';

  @override
  String get deliveryFee => 'Yetkazib berish';

  @override
  String get discount => 'Chegirma';

  @override
  String get checkoutButton => 'Buyurtma berish';

  @override
  String get promoNotFound => 'Promo kod topilmadi';

  @override
  String get promoDisabled => 'Promo kod faol emas';

  @override
  String get promoNotStarted => 'Promo kod hali kuchga kirmagan';

  @override
  String get promoExpired => 'Promo kodning muddati o\'tgan';

  @override
  String get promoUsageLimit => 'Promo koddan foydalanish limiti tugagan';

  @override
  String promoMinOrderRequired(String amount) {
    return 'Promo uchun kamida $amount buyurtma kerak';
  }

  @override
  String get promoMinOrderNotReached => 'Buyurtma summasi yetarli emas';

  @override
  String get checkoutDeliveryAddress => 'Yetkazib berish manzili';

  @override
  String get checkoutPaymentMethod => 'To\'lov usuli';

  @override
  String get checkoutOrderSummary => 'Buyurtma xulosasi';

  @override
  String get fieldRegion => 'Viloyat';

  @override
  String get fieldDistrictCity => 'Tuman / Shahar';

  @override
  String get fieldStreetHouse => 'Ko\'cha, uy raqami';

  @override
  String get fieldHouseOptional => 'Uy (ixtiyoriy)';

  @override
  String get fieldApartmentOptional => 'Xonadon (ixtiyoriy)';

  @override
  String get fieldDistrict => 'Tuman';

  @override
  String get fieldStreet => 'Ko\'cha';

  @override
  String fieldRequired(String field) {
    return '$field kiritish shart';
  }

  @override
  String get paymentCash => 'Naqd pul';

  @override
  String get paymentCardTransfer => 'Karta o\'tkazma';

  @override
  String summaryItemsCount(int count) {
    return '$count ta mahsulot';
  }

  @override
  String get freeDeliveryNote =>
      '200 000 so\'mdan yuqori buyurtmalarda yetkazish bepul';

  @override
  String get stepAddress => '📍 Manzil';

  @override
  String get stepPayment => '💳 To\'lov';

  @override
  String get stepConfirm => '✅ Tasdiqlash';

  @override
  String get deliveryAddress => 'Yetkazish manzili';

  @override
  String get region => 'Viloyat/Shahar';

  @override
  String get district => 'Tuman';

  @override
  String get street => 'Ko\'cha, uy';

  @override
  String get paymentMethod => 'To\'lov usuli';

  @override
  String get cash => 'Naqd pul';

  @override
  String get cashDesc => 'Yetkazishda to\'lash';

  @override
  String get payme => 'Payme';

  @override
  String get click => 'Click';

  @override
  String get cardTransfer => 'Bank kartaga o\'tkazma';

  @override
  String get cardNotice => 'Quyidagi karta raqamiga summani o\'tkazing';

  @override
  String get placeOrder => '✅ Buyurtma berish';

  @override
  String get orderPlaced => 'Buyurtmangiz qabul qilindi!';

  @override
  String get orderSuccessTitle => 'Buyurtma muvaffaqiyatli!';

  @override
  String get orderSuccessDesc => 'Tez orada siz bilan bog\'lanamiz';

  @override
  String get orderAcceptedTitle => 'Buyurtma qabul qilindi!';

  @override
  String get orderAcceptedDesc => 'Tez orada siz bilan bog\'lanamiz.';

  @override
  String get continueShopping => 'Xarid qilishni davom ettirish';

  @override
  String get myOrders => 'Buyurtmalarim';

  @override
  String get noOrders => 'Buyurtmalar yo\'q';

  @override
  String get noOrdersDesc => 'Birinchi buyurtmangizni bering';

  @override
  String get noOrdersHint => 'Siz hali hech narsa buyurtma qilmagansiz';

  @override
  String get cancelOrderButton => 'Bekor qilish';

  @override
  String get cancelOrderTitle => 'Buyurtmani bekor qilish';

  @override
  String cancelOrderConfirm(String orderNumber) {
    return '$orderNumber buyurtmasini bekor qilmoqchimisiz?';
  }

  @override
  String get no => 'Yo\'q';

  @override
  String get yesCancelOrder => 'Ha, bekor qilish';

  @override
  String get orderDetail => 'Buyurtma batafsili';

  @override
  String get orderDetailTitle => 'Buyurtma tafsiloti';

  @override
  String get orderItemsSection => 'Mahsulotlar';

  @override
  String get paymentMethodLabel => 'To\'lov usuli:';

  @override
  String addressHouse(String house) {
    return 'Uy: $house';
  }

  @override
  String addressApartment(String apartment) {
    return 'Xonadon: $apartment';
  }

  @override
  String get tracking => 'Yetkazish jarayoni';

  @override
  String get cancelOrder => '❌ Buyurtmani bekor qilish';

  @override
  String get statusPending => 'Kutilmoqda';

  @override
  String get statusConfirmed => 'Tasdiqlangan';

  @override
  String get statusProcessing => 'Tayyorlanmoqda';

  @override
  String get statusShipped => 'Jo\'natildi';

  @override
  String get statusDelivering => 'Yetkazilmoqda';

  @override
  String get statusDelivered => 'Yetkazildi';

  @override
  String get statusCancelled => 'Bekor qilindi';

  @override
  String get favorites => 'Sevimlilar';

  @override
  String get noFavorites => 'Sevimlilar yo\'q';

  @override
  String get noFavoritesDesc => 'Yoqtirgan mahsulotlaringizni saqlang';

  @override
  String get profile => 'Profil';

  @override
  String get editProfile => 'Profilni tahrirlash';

  @override
  String get myAddresses => 'Manzillarim';

  @override
  String get notifications => 'Bildirishnomalar';

  @override
  String get language => 'Til';

  @override
  String get selectLanguage => 'Tilni tanlang';

  @override
  String get uzbek => 'O\'zbekcha';

  @override
  String get russian => 'Ruscha';

  @override
  String get help => 'Yordam / FAQ';

  @override
  String get about => 'Ilova haqida';

  @override
  String get logout => 'Chiqish';

  @override
  String get adminPanel => 'Admin Panel';

  @override
  String get adminDesc => 'Do\'konni boshqarish';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get adminProducts => 'Mahsulotlar';

  @override
  String get adminCategories => 'Kategoriyalar';

  @override
  String get adminOrders => 'Buyurtmalar';

  @override
  String get adminBanners => 'Bannerlar';

  @override
  String get totalRevenue => 'Jami daromad';

  @override
  String get users => 'Foydalanuvchilar';

  @override
  String get recentOrders => 'So\'nggi buyurtmalar';

  @override
  String get lowStock => 'Kam qolgan mahsulotlar';

  @override
  String get allGood => 'Barcha mahsulotlar yetarli';

  @override
  String get addNew => '+ Yangi qo\'shish';

  @override
  String get edit => 'Tahrirlash';

  @override
  String get delete => 'O\'chirish';

  @override
  String get save => '💾 Saqlash';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get back => '← Orqaga';

  @override
  String get confirm => 'Tasdiqlash';

  @override
  String get loginTitle => 'Xush kelibsiz!';

  @override
  String get email => 'Email';

  @override
  String get password => 'Parol';

  @override
  String get login => 'Kirish';

  @override
  String get register => 'Ro\'yxatdan o\'tish';

  @override
  String get fullName => 'To\'liq ism';

  @override
  String get phone => 'Telefon';

  @override
  String get welcome => 'Xush kelibsiz';

  @override
  String get loginRequired => 'Iltimos, avval tizimga kiring';

  @override
  String get fillAllFields => 'Barcha maydonlarni to\'ldiring';

  @override
  String get wrongCredentials => 'Email yoki parol noto\'g\'ri';

  @override
  String get registrationSuccess => 'Ro\'yxatdan o\'tdingiz!';

  @override
  String get emailExists => 'Bu email allaqachon ro\'yxatdan o\'tgan';

  @override
  String get minPassword => 'Parol kamida 6 ta belgi bo\'lishi kerak';

  @override
  String get profileSaved => 'Profil saqlandi!';

  @override
  String get addedToCart => 'savatga qo\'shildi!';

  @override
  String get removedFromCart => 'Mahsulot savatdan o\'chirildi';

  @override
  String get cartCleared => 'Savat tozalandi';

  @override
  String get addedToFavorites => 'Sevimlilarga qo\'shildi!';

  @override
  String get removedFromFavorites => 'Sevimlilardan o\'chirildi';

  @override
  String get promoApplied => 'qo\'llandi!';

  @override
  String get promoInvalid => 'Noto\'g\'ri promo kod';

  @override
  String get minOrder => 'Minimal buyurtma';

  @override
  String get productSaved => 'Mahsulot saqlandi!';

  @override
  String get productDeleted => 'Mahsulot o\'chirildi';

  @override
  String get categorySaved => 'Kategoriya saqlandi!';

  @override
  String get categoryDeleted => 'Kategoriya o\'chirildi';

  @override
  String get bannerSaved => 'Banner saqlandi!';

  @override
  String get bannerDeleted => 'Banner o\'chirildi';

  @override
  String get orderStatusUpdated => 'Buyurtma holati yangilandi';

  @override
  String get confirmDelete => 'O\'chirishni xohlaysizmi?';

  @override
  String get requiredFields => 'Majuriy maydonlarni to\'ldiring';

  @override
  String get copied => 'Nusxalandi!';

  @override
  String get errorOccurred => 'Xatolik yuz berdi';

  @override
  String get retry => 'Qayta urinish';

  @override
  String get noInternet => 'Internet aloqasi yo\'q';

  @override
  String get rateLimitError =>
      'Juda ko\'p urinish qilindi. Iltimos, bir necha daqiqadan keyin qayta urinib ko\'ring.';

  @override
  String get loading => 'Yuklanmoqda...';

  @override
  String get price => 'Narx';

  @override
  String get discountPrice => 'Chegirma narxi';

  @override
  String get category => 'Kategoriya';

  @override
  String get stock => 'Ombor soni';

  @override
  String get shortDesc => 'Qisqacha tavsif';

  @override
  String get fullDesc => 'To\'liq tavsif';

  @override
  String get rating => 'Reyting';

  @override
  String get reviewCount => 'Sharhlar soni';

  @override
  String get isNew => 'Yangi mahsulot';

  @override
  String get isFeatured => 'Tanlangan';

  @override
  String get status => 'Holat';

  @override
  String get active => 'Faol';
}
