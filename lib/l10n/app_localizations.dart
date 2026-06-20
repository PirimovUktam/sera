import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @appName.
  ///
  /// In uz, this message translates to:
  /// **'Sera'**
  String get appName;

  /// No description provided for @appSlogan.
  ///
  /// In uz, this message translates to:
  /// **'Go\'zallik sirlari'**
  String get appSlogan;

  /// No description provided for @navHome.
  ///
  /// In uz, this message translates to:
  /// **'Bosh sahifa'**
  String get navHome;

  /// No description provided for @navCatalog.
  ///
  /// In uz, this message translates to:
  /// **'Katalog'**
  String get navCatalog;

  /// No description provided for @navCategories.
  ///
  /// In uz, this message translates to:
  /// **'Kategoriya'**
  String get navCategories;

  /// No description provided for @navCart.
  ///
  /// In uz, this message translates to:
  /// **'Savat'**
  String get navCart;

  /// No description provided for @navOrders.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar'**
  String get navOrders;

  /// No description provided for @navProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @searchHint.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot qidirish...'**
  String get searchHint;

  /// No description provided for @searchResults.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta natija'**
  String searchResults(int count);

  /// No description provided for @searchEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hech narsa topilmadi'**
  String get searchEmpty;

  /// No description provided for @searchEmptyDesc.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa so\'z bilan qidirib ko\'ring'**
  String get searchEmptyDesc;

  /// No description provided for @popularSearches.
  ///
  /// In uz, this message translates to:
  /// **'Ommabop qidiruvlar'**
  String get popularSearches;

  /// No description provided for @categoryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kategoriyalar'**
  String get categoryTitle;

  /// No description provided for @noCategories.
  ///
  /// In uz, this message translates to:
  /// **'Kategoriyalar yo\'q'**
  String get noCategories;

  /// No description provided for @popularProducts.
  ///
  /// In uz, this message translates to:
  /// **'Ommabop mahsulotlar'**
  String get popularProducts;

  /// No description provided for @featuredProducts.
  ///
  /// In uz, this message translates to:
  /// **'Tavsiya etamiz'**
  String get featuredProducts;

  /// No description provided for @homeNewProducts.
  ///
  /// In uz, this message translates to:
  /// **'Yangi mahsulotlar'**
  String get homeNewProducts;

  /// No description provided for @noProductsYet.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha mahsulot yo\'q'**
  String get noProductsYet;

  /// No description provided for @newArrivals.
  ///
  /// In uz, this message translates to:
  /// **'Yangi kelganlar'**
  String get newArrivals;

  /// No description provided for @discounts.
  ///
  /// In uz, this message translates to:
  /// **'Chegirmalar'**
  String get discounts;

  /// No description provided for @categoryProductsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlar'**
  String get categoryProductsTitle;

  /// No description provided for @noProductsInCategory.
  ///
  /// In uz, this message translates to:
  /// **'Bu kategoriyada mahsulot yo\'q'**
  String get noProductsInCategory;

  /// No description provided for @allProducts.
  ///
  /// In uz, this message translates to:
  /// **'Barcha mahsulotlar'**
  String get allProducts;

  /// No description provided for @productsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot'**
  String productsCount(int count);

  /// No description provided for @addToCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatga'**
  String get addToCart;

  /// No description provided for @addToCartLong.
  ///
  /// In uz, this message translates to:
  /// **'🛒 Savatga qo\'shish'**
  String get addToCartLong;

  /// No description provided for @inStock.
  ///
  /// In uz, this message translates to:
  /// **'Mavjud'**
  String get inStock;

  /// No description provided for @outOfStock.
  ///
  /// In uz, this message translates to:
  /// **'Tugagan'**
  String get outOfStock;

  /// No description provided for @newBadge.
  ///
  /// In uz, this message translates to:
  /// **'Yangi'**
  String get newBadge;

  /// No description provided for @saleBadge.
  ///
  /// In uz, this message translates to:
  /// **'Chegirma'**
  String get saleBadge;

  /// No description provided for @sizeSelect.
  ///
  /// In uz, this message translates to:
  /// **'Hajm tanlash'**
  String get sizeSelect;

  /// No description provided for @selectSize.
  ///
  /// In uz, this message translates to:
  /// **'Hajmni tanlang'**
  String get selectSize;

  /// No description provided for @productDetailTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot'**
  String get productDetailTitle;

  /// No description provided for @notAvailable.
  ///
  /// In uz, this message translates to:
  /// **'Mavjud emas'**
  String get notAvailable;

  /// No description provided for @addToCartButton.
  ///
  /// In uz, this message translates to:
  /// **'Savatga qo\'shish'**
  String get addToCartButton;

  /// No description provided for @addedToCartNamed.
  ///
  /// In uz, this message translates to:
  /// **'{name} savatga qo\'shildi'**
  String addedToCartNamed(String name);

  /// No description provided for @skinType.
  ///
  /// In uz, this message translates to:
  /// **'Teri turi'**
  String get skinType;

  /// No description provided for @ingredients.
  ///
  /// In uz, this message translates to:
  /// **'Tarkibi'**
  String get ingredients;

  /// No description provided for @description.
  ///
  /// In uz, this message translates to:
  /// **'Tavsif'**
  String get description;

  /// No description provided for @reviews.
  ///
  /// In uz, this message translates to:
  /// **'Sharhlar'**
  String get reviews;

  /// No description provided for @relatedProducts.
  ///
  /// In uz, this message translates to:
  /// **'O\'xshash mahsulotlar'**
  String get relatedProducts;

  /// No description provided for @noReviews.
  ///
  /// In uz, this message translates to:
  /// **'Hali sharh yo\'q'**
  String get noReviews;

  /// No description provided for @cartTitle.
  ///
  /// In uz, this message translates to:
  /// **'Savatingiz'**
  String get cartTitle;

  /// No description provided for @cartEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Savat bo\'sh'**
  String get cartEmpty;

  /// No description provided for @cartEmptyDesc.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlarni savatga qo\'shing'**
  String get cartEmptyDesc;

  /// No description provided for @goShopping.
  ///
  /// In uz, this message translates to:
  /// **'Xarid qilish'**
  String get goShopping;

  /// No description provided for @subtotal.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlar'**
  String get subtotal;

  /// No description provided for @delivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish'**
  String get delivery;

  /// No description provided for @free.
  ///
  /// In uz, this message translates to:
  /// **'Bepul'**
  String get free;

  /// No description provided for @total.
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get total;

  /// No description provided for @promoHint.
  ///
  /// In uz, this message translates to:
  /// **'Promo kod kiriting'**
  String get promoHint;

  /// No description provided for @apply.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'llash'**
  String get apply;

  /// No description provided for @checkout.
  ///
  /// In uz, this message translates to:
  /// **'Raslashtirishga o\'tish →'**
  String get checkout;

  /// No description provided for @clearCart.
  ///
  /// In uz, this message translates to:
  /// **'🗑️ Savatni tozalash'**
  String get clearCart;

  /// No description provided for @clear.
  ///
  /// In uz, this message translates to:
  /// **'Tozalash'**
  String get clear;

  /// No description provided for @clearCartTitle.
  ///
  /// In uz, this message translates to:
  /// **'Savatni tozalash'**
  String get clearCartTitle;

  /// No description provided for @clearCartConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Barcha mahsulotlarni savatdan olib tashlamoqchimisiz?'**
  String get clearCartConfirm;

  /// No description provided for @dialogCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor'**
  String get dialogCancel;

  /// No description provided for @cartEmptyHint.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlarni savatga qo\'shib, buyurtma bering'**
  String get cartEmptyHint;

  /// No description provided for @promoCodeHint.
  ///
  /// In uz, this message translates to:
  /// **'Promokod'**
  String get promoCodeHint;

  /// No description provided for @deliveryFee.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish'**
  String get deliveryFee;

  /// No description provided for @discount.
  ///
  /// In uz, this message translates to:
  /// **'Chegirma'**
  String get discount;

  /// No description provided for @checkoutButton.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma berish'**
  String get checkoutButton;

  /// No description provided for @promoNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Promo kod topilmadi'**
  String get promoNotFound;

  /// No description provided for @promoDisabled.
  ///
  /// In uz, this message translates to:
  /// **'Promo kod faol emas'**
  String get promoDisabled;

  /// No description provided for @promoNotStarted.
  ///
  /// In uz, this message translates to:
  /// **'Promo kod hali kuchga kirmagan'**
  String get promoNotStarted;

  /// No description provided for @promoExpired.
  ///
  /// In uz, this message translates to:
  /// **'Promo kodning muddati o\'tgan'**
  String get promoExpired;

  /// No description provided for @promoUsageLimit.
  ///
  /// In uz, this message translates to:
  /// **'Promo koddan foydalanish limiti tugagan'**
  String get promoUsageLimit;

  /// No description provided for @promoMinOrderRequired.
  ///
  /// In uz, this message translates to:
  /// **'Promo uchun kamida {amount} buyurtma kerak'**
  String promoMinOrderRequired(String amount);

  /// No description provided for @promoMinOrderNotReached.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma summasi yetarli emas'**
  String get promoMinOrderNotReached;

  /// No description provided for @checkoutDeliveryAddress.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish manzili'**
  String get checkoutDeliveryAddress;

  /// No description provided for @checkoutPaymentMethod.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov usuli'**
  String get checkoutPaymentMethod;

  /// No description provided for @checkoutOrderSummary.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma xulosasi'**
  String get checkoutOrderSummary;

  /// No description provided for @fieldRegion.
  ///
  /// In uz, this message translates to:
  /// **'Viloyat'**
  String get fieldRegion;

  /// No description provided for @fieldDistrictCity.
  ///
  /// In uz, this message translates to:
  /// **'Tuman / Shahar'**
  String get fieldDistrictCity;

  /// No description provided for @fieldStreetHouse.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'cha, uy raqami'**
  String get fieldStreetHouse;

  /// No description provided for @fieldHouseOptional.
  ///
  /// In uz, this message translates to:
  /// **'Uy (ixtiyoriy)'**
  String get fieldHouseOptional;

  /// No description provided for @fieldApartmentOptional.
  ///
  /// In uz, this message translates to:
  /// **'Xonadon (ixtiyoriy)'**
  String get fieldApartmentOptional;

  /// No description provided for @fieldDistrict.
  ///
  /// In uz, this message translates to:
  /// **'Tuman'**
  String get fieldDistrict;

  /// No description provided for @fieldStreet.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'cha'**
  String get fieldStreet;

  /// No description provided for @fieldRequired.
  ///
  /// In uz, this message translates to:
  /// **'{field} kiritish shart'**
  String fieldRequired(String field);

  /// No description provided for @paymentCash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd pul'**
  String get paymentCash;

  /// No description provided for @paymentCardTransfer.
  ///
  /// In uz, this message translates to:
  /// **'Karta o\'tkazma'**
  String get paymentCardTransfer;

  /// No description provided for @summaryItemsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot'**
  String summaryItemsCount(int count);

  /// No description provided for @freeDeliveryNote.
  ///
  /// In uz, this message translates to:
  /// **'200 000 so\'mdan yuqori buyurtmalarda yetkazish bepul'**
  String get freeDeliveryNote;

  /// No description provided for @stepAddress.
  ///
  /// In uz, this message translates to:
  /// **'📍 Manzil'**
  String get stepAddress;

  /// No description provided for @stepPayment.
  ///
  /// In uz, this message translates to:
  /// **'💳 To\'lov'**
  String get stepPayment;

  /// No description provided for @stepConfirm.
  ///
  /// In uz, this message translates to:
  /// **'✅ Tasdiqlash'**
  String get stepConfirm;

  /// No description provided for @deliveryAddress.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish manzili'**
  String get deliveryAddress;

  /// No description provided for @region.
  ///
  /// In uz, this message translates to:
  /// **'Viloyat/Shahar'**
  String get region;

  /// No description provided for @district.
  ///
  /// In uz, this message translates to:
  /// **'Tuman'**
  String get district;

  /// No description provided for @street.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'cha, uy'**
  String get street;

  /// No description provided for @paymentMethod.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov usuli'**
  String get paymentMethod;

  /// No description provided for @cash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd pul'**
  String get cash;

  /// No description provided for @cashDesc.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazishda to\'lash'**
  String get cashDesc;

  /// No description provided for @payme.
  ///
  /// In uz, this message translates to:
  /// **'Payme'**
  String get payme;

  /// No description provided for @click.
  ///
  /// In uz, this message translates to:
  /// **'Click'**
  String get click;

  /// No description provided for @cardTransfer.
  ///
  /// In uz, this message translates to:
  /// **'Bank kartaga o\'tkazma'**
  String get cardTransfer;

  /// No description provided for @cardNotice.
  ///
  /// In uz, this message translates to:
  /// **'Quyidagi karta raqamiga summani o\'tkazing'**
  String get cardNotice;

  /// No description provided for @placeOrder.
  ///
  /// In uz, this message translates to:
  /// **'✅ Buyurtma berish'**
  String get placeOrder;

  /// No description provided for @orderPlaced.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmangiz qabul qilindi!'**
  String get orderPlaced;

  /// No description provided for @orderSuccessTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma muvaffaqiyatli!'**
  String get orderSuccessTitle;

  /// No description provided for @orderSuccessDesc.
  ///
  /// In uz, this message translates to:
  /// **'Tez orada siz bilan bog\'lanamiz'**
  String get orderSuccessDesc;

  /// No description provided for @orderAcceptedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma qabul qilindi!'**
  String get orderAcceptedTitle;

  /// No description provided for @orderAcceptedDesc.
  ///
  /// In uz, this message translates to:
  /// **'Tez orada siz bilan bog\'lanamiz.'**
  String get orderAcceptedDesc;

  /// No description provided for @continueShopping.
  ///
  /// In uz, this message translates to:
  /// **'Xarid qilishni davom ettirish'**
  String get continueShopping;

  /// No description provided for @myOrders.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalarim'**
  String get myOrders;

  /// No description provided for @noOrders.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar yo\'q'**
  String get noOrders;

  /// No description provided for @noOrdersDesc.
  ///
  /// In uz, this message translates to:
  /// **'Birinchi buyurtmangizni bering'**
  String get noOrdersDesc;

  /// No description provided for @noOrdersHint.
  ///
  /// In uz, this message translates to:
  /// **'Siz hali hech narsa buyurtma qilmagansiz'**
  String get noOrdersHint;

  /// No description provided for @cancelOrderButton.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cancelOrderButton;

  /// No description provided for @cancelOrderTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani bekor qilish'**
  String get cancelOrderTitle;

  /// No description provided for @cancelOrderConfirm.
  ///
  /// In uz, this message translates to:
  /// **'{orderNumber} buyurtmasini bekor qilmoqchimisiz?'**
  String cancelOrderConfirm(String orderNumber);

  /// No description provided for @no.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'q'**
  String get no;

  /// No description provided for @yesCancelOrder.
  ///
  /// In uz, this message translates to:
  /// **'Ha, bekor qilish'**
  String get yesCancelOrder;

  /// No description provided for @orderDetail.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma batafsili'**
  String get orderDetail;

  /// No description provided for @orderDetailTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma tafsiloti'**
  String get orderDetailTitle;

  /// No description provided for @orderItemsSection.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlar'**
  String get orderItemsSection;

  /// No description provided for @paymentMethodLabel.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov usuli:'**
  String get paymentMethodLabel;

  /// No description provided for @addressHouse.
  ///
  /// In uz, this message translates to:
  /// **'Uy: {house}'**
  String addressHouse(String house);

  /// No description provided for @addressApartment.
  ///
  /// In uz, this message translates to:
  /// **'Xonadon: {apartment}'**
  String addressApartment(String apartment);

  /// No description provided for @tracking.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish jarayoni'**
  String get tracking;

  /// No description provided for @cancelOrder.
  ///
  /// In uz, this message translates to:
  /// **'❌ Buyurtmani bekor qilish'**
  String get cancelOrder;

  /// No description provided for @statusPending.
  ///
  /// In uz, this message translates to:
  /// **'Kutilmoqda'**
  String get statusPending;

  /// No description provided for @statusConfirmed.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlangan'**
  String get statusConfirmed;

  /// No description provided for @statusProcessing.
  ///
  /// In uz, this message translates to:
  /// **'Tayyorlanmoqda'**
  String get statusProcessing;

  /// No description provided for @statusShipped.
  ///
  /// In uz, this message translates to:
  /// **'Jo\'natildi'**
  String get statusShipped;

  /// No description provided for @statusDelivering.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazilmoqda'**
  String get statusDelivering;

  /// No description provided for @statusDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazildi'**
  String get statusDelivered;

  /// No description provided for @statusCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilindi'**
  String get statusCancelled;

  /// No description provided for @favorites.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilar'**
  String get favorites;

  /// No description provided for @noFavorites.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilar yo\'q'**
  String get noFavorites;

  /// No description provided for @noFavoritesDesc.
  ///
  /// In uz, this message translates to:
  /// **'Yoqtirgan mahsulotlaringizni saqlang'**
  String get noFavoritesDesc;

  /// No description provided for @profile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profilni tahrirlash'**
  String get editProfile;

  /// No description provided for @myAddresses.
  ///
  /// In uz, this message translates to:
  /// **'Manzillarim'**
  String get myAddresses;

  /// No description provided for @notifications.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar'**
  String get notifications;

  /// No description provided for @language.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In uz, this message translates to:
  /// **'Tilni tanlang'**
  String get selectLanguage;

  /// No description provided for @uzbek.
  ///
  /// In uz, this message translates to:
  /// **'O\'zbekcha'**
  String get uzbek;

  /// No description provided for @russian.
  ///
  /// In uz, this message translates to:
  /// **'Ruscha'**
  String get russian;

  /// No description provided for @help.
  ///
  /// In uz, this message translates to:
  /// **'Yordam / FAQ'**
  String get help;

  /// No description provided for @about.
  ///
  /// In uz, this message translates to:
  /// **'Ilova haqida'**
  String get about;

  /// No description provided for @logout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get logout;

  /// No description provided for @adminPanel.
  ///
  /// In uz, this message translates to:
  /// **'Admin Panel'**
  String get adminPanel;

  /// No description provided for @adminDesc.
  ///
  /// In uz, this message translates to:
  /// **'Do\'konni boshqarish'**
  String get adminDesc;

  /// No description provided for @dashboard.
  ///
  /// In uz, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @adminProducts.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlar'**
  String get adminProducts;

  /// No description provided for @adminCategories.
  ///
  /// In uz, this message translates to:
  /// **'Kategoriyalar'**
  String get adminCategories;

  /// No description provided for @adminOrders.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar'**
  String get adminOrders;

  /// No description provided for @adminBanners.
  ///
  /// In uz, this message translates to:
  /// **'Bannerlar'**
  String get adminBanners;

  /// No description provided for @totalRevenue.
  ///
  /// In uz, this message translates to:
  /// **'Jami daromad'**
  String get totalRevenue;

  /// No description provided for @users.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchilar'**
  String get users;

  /// No description provided for @recentOrders.
  ///
  /// In uz, this message translates to:
  /// **'So\'nggi buyurtmalar'**
  String get recentOrders;

  /// No description provided for @lowStock.
  ///
  /// In uz, this message translates to:
  /// **'Kam qolgan mahsulotlar'**
  String get lowStock;

  /// No description provided for @allGood.
  ///
  /// In uz, this message translates to:
  /// **'Barcha mahsulotlar yetarli'**
  String get allGood;

  /// No description provided for @addNew.
  ///
  /// In uz, this message translates to:
  /// **'+ Yangi qo\'shish'**
  String get addNew;

  /// No description provided for @edit.
  ///
  /// In uz, this message translates to:
  /// **'Tahrirlash'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In uz, this message translates to:
  /// **'💾 Saqlash'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In uz, this message translates to:
  /// **'← Orqaga'**
  String get back;

  /// No description provided for @confirm.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash'**
  String get confirm;

  /// No description provided for @loginTitle.
  ///
  /// In uz, this message translates to:
  /// **'Xush kelibsiz!'**
  String get loginTitle;

  /// No description provided for @email.
  ///
  /// In uz, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In uz, this message translates to:
  /// **'Parol'**
  String get password;

  /// No description provided for @login.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get login;

  /// No description provided for @register.
  ///
  /// In uz, this message translates to:
  /// **'Ro\'yxatdan o\'tish'**
  String get register;

  /// No description provided for @fullName.
  ///
  /// In uz, this message translates to:
  /// **'To\'liq ism'**
  String get fullName;

  /// No description provided for @phone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get phone;

  /// No description provided for @welcome.
  ///
  /// In uz, this message translates to:
  /// **'Xush kelibsiz'**
  String get welcome;

  /// No description provided for @loginRequired.
  ///
  /// In uz, this message translates to:
  /// **'Iltimos, avval tizimga kiring'**
  String get loginRequired;

  /// No description provided for @fillAllFields.
  ///
  /// In uz, this message translates to:
  /// **'Barcha maydonlarni to\'ldiring'**
  String get fillAllFields;

  /// No description provided for @wrongCredentials.
  ///
  /// In uz, this message translates to:
  /// **'Email yoki parol noto\'g\'ri'**
  String get wrongCredentials;

  /// No description provided for @registrationSuccess.
  ///
  /// In uz, this message translates to:
  /// **'Ro\'yxatdan o\'tdingiz!'**
  String get registrationSuccess;

  /// No description provided for @emailExists.
  ///
  /// In uz, this message translates to:
  /// **'Bu email allaqachon ro\'yxatdan o\'tgan'**
  String get emailExists;

  /// No description provided for @minPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parol kamida 6 ta belgi bo\'lishi kerak'**
  String get minPassword;

  /// No description provided for @profileSaved.
  ///
  /// In uz, this message translates to:
  /// **'Profil saqlandi!'**
  String get profileSaved;

  /// No description provided for @addedToCart.
  ///
  /// In uz, this message translates to:
  /// **'savatga qo\'shildi!'**
  String get addedToCart;

  /// No description provided for @removedFromCart.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot savatdan o\'chirildi'**
  String get removedFromCart;

  /// No description provided for @cartCleared.
  ///
  /// In uz, this message translates to:
  /// **'Savat tozalandi'**
  String get cartCleared;

  /// No description provided for @addedToFavorites.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilarga qo\'shildi!'**
  String get addedToFavorites;

  /// No description provided for @removedFromFavorites.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilardan o\'chirildi'**
  String get removedFromFavorites;

  /// No description provided for @promoApplied.
  ///
  /// In uz, this message translates to:
  /// **'qo\'llandi!'**
  String get promoApplied;

  /// No description provided for @promoInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Noto\'g\'ri promo kod'**
  String get promoInvalid;

  /// No description provided for @minOrder.
  ///
  /// In uz, this message translates to:
  /// **'Minimal buyurtma'**
  String get minOrder;

  /// No description provided for @productSaved.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot saqlandi!'**
  String get productSaved;

  /// No description provided for @productDeleted.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot o\'chirildi'**
  String get productDeleted;

  /// No description provided for @categorySaved.
  ///
  /// In uz, this message translates to:
  /// **'Kategoriya saqlandi!'**
  String get categorySaved;

  /// No description provided for @categoryDeleted.
  ///
  /// In uz, this message translates to:
  /// **'Kategoriya o\'chirildi'**
  String get categoryDeleted;

  /// No description provided for @bannerSaved.
  ///
  /// In uz, this message translates to:
  /// **'Banner saqlandi!'**
  String get bannerSaved;

  /// No description provided for @bannerDeleted.
  ///
  /// In uz, this message translates to:
  /// **'Banner o\'chirildi'**
  String get bannerDeleted;

  /// No description provided for @orderStatusUpdated.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma holati yangilandi'**
  String get orderStatusUpdated;

  /// No description provided for @confirmDelete.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirishni xohlaysizmi?'**
  String get confirmDelete;

  /// No description provided for @requiredFields.
  ///
  /// In uz, this message translates to:
  /// **'Majuriy maydonlarni to\'ldiring'**
  String get requiredFields;

  /// No description provided for @copied.
  ///
  /// In uz, this message translates to:
  /// **'Nusxalandi!'**
  String get copied;

  /// No description provided for @errorOccurred.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi'**
  String get errorOccurred;

  /// No description provided for @retry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get retry;

  /// No description provided for @noInternet.
  ///
  /// In uz, this message translates to:
  /// **'Internet aloqasi yo\'q'**
  String get noInternet;

  /// No description provided for @rateLimitError.
  ///
  /// In uz, this message translates to:
  /// **'Juda ko\'p urinish qilindi. Iltimos, bir necha daqiqadan keyin qayta urinib ko\'ring.'**
  String get rateLimitError;

  /// No description provided for @loading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda...'**
  String get loading;

  /// No description provided for @price.
  ///
  /// In uz, this message translates to:
  /// **'Narx'**
  String get price;

  /// No description provided for @discountPrice.
  ///
  /// In uz, this message translates to:
  /// **'Chegirma narxi'**
  String get discountPrice;

  /// No description provided for @category.
  ///
  /// In uz, this message translates to:
  /// **'Kategoriya'**
  String get category;

  /// No description provided for @stock.
  ///
  /// In uz, this message translates to:
  /// **'Ombor soni'**
  String get stock;

  /// No description provided for @shortDesc.
  ///
  /// In uz, this message translates to:
  /// **'Qisqacha tavsif'**
  String get shortDesc;

  /// No description provided for @fullDesc.
  ///
  /// In uz, this message translates to:
  /// **'To\'liq tavsif'**
  String get fullDesc;

  /// No description provided for @rating.
  ///
  /// In uz, this message translates to:
  /// **'Reyting'**
  String get rating;

  /// No description provided for @reviewCount.
  ///
  /// In uz, this message translates to:
  /// **'Sharhlar soni'**
  String get reviewCount;

  /// No description provided for @isNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangi mahsulot'**
  String get isNew;

  /// No description provided for @isFeatured.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan'**
  String get isFeatured;

  /// No description provided for @status.
  ///
  /// In uz, this message translates to:
  /// **'Holat'**
  String get status;

  /// No description provided for @active.
  ///
  /// In uz, this message translates to:
  /// **'Faol'**
  String get active;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
