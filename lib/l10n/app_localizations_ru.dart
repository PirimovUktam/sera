// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Sera';

  @override
  String get appSlogan => 'Секреты красоты';

  @override
  String get navHome => 'Главная';

  @override
  String get navCatalog => 'Каталог';

  @override
  String get navCategories => 'Категории';

  @override
  String get navCart => 'Корзина';

  @override
  String get navOrders => 'Заказы';

  @override
  String get navProfile => 'Профиль';

  @override
  String get searchHint => 'Поиск товаров...';

  @override
  String searchResults(int count) {
    return 'Найдено: $count';
  }

  @override
  String get searchEmpty => 'Ничего не найдено';

  @override
  String get searchEmptyDesc => 'Попробуйте другой запрос';

  @override
  String get popularSearches => 'Популярные запросы';

  @override
  String get categoryTitle => 'Категории';

  @override
  String get noCategories => 'Категорий нет';

  @override
  String get popularProducts => 'Популярные товары';

  @override
  String get featuredProducts => 'Рекомендуем';

  @override
  String get homeNewProducts => 'Новые товары';

  @override
  String get noProductsYet => 'Товаров пока нет';

  @override
  String get newArrivals => 'Новинки';

  @override
  String get discounts => 'Скидки';

  @override
  String get categoryProductsTitle => 'Товары';

  @override
  String get noProductsInCategory => 'В этой категории нет товаров';

  @override
  String get allProducts => 'Все товары';

  @override
  String productsCount(int count) {
    return '$count товаров';
  }

  @override
  String get addToCart => 'В корзину';

  @override
  String get addToCartLong => '🛒 Добавить в корзину';

  @override
  String get inStock => 'В наличии';

  @override
  String get outOfStock => 'Нет в наличии';

  @override
  String get newBadge => 'Новинка';

  @override
  String get saleBadge => 'Скидка';

  @override
  String get sizeSelect => 'Выбор объёма';

  @override
  String get selectSize => 'Выберите объём';

  @override
  String get productDetailTitle => 'Товар';

  @override
  String get notAvailable => 'Нет в наличии';

  @override
  String get addToCartButton => 'Добавить в корзину';

  @override
  String addedToCartNamed(String name) {
    return '$name добавлен в корзину';
  }

  @override
  String get skinType => 'Тип кожи';

  @override
  String get ingredients => 'Состав';

  @override
  String get description => 'Описание';

  @override
  String get reviews => 'Отзывы';

  @override
  String get relatedProducts => 'Похожие товары';

  @override
  String get noReviews => 'Отзывов пока нет';

  @override
  String get cartTitle => 'Ваша корзина';

  @override
  String get cartEmpty => 'Корзина пуста';

  @override
  String get cartEmptyDesc => 'Добавьте товары в корзину';

  @override
  String get goShopping => 'За покупками';

  @override
  String get subtotal => 'Товары';

  @override
  String get delivery => 'Доставка';

  @override
  String get free => 'Бесплатно';

  @override
  String get total => 'Итого';

  @override
  String get promoHint => 'Введите промокод';

  @override
  String get apply => 'Применить';

  @override
  String get checkout => 'Оформить заказ →';

  @override
  String get clearCart => '🗑️ Очистить корзину';

  @override
  String get clear => 'Очистить';

  @override
  String get clearCartTitle => 'Очистить корзину';

  @override
  String get clearCartConfirm => 'Удалить все товары из корзины?';

  @override
  String get dialogCancel => 'Отмена';

  @override
  String get cartEmptyHint => 'Добавьте товары в корзину и оформите заказ';

  @override
  String get promoCodeHint => 'Промокод';

  @override
  String get deliveryFee => 'Доставка';

  @override
  String get discount => 'Скидка';

  @override
  String get checkoutButton => 'Оформить заказ';

  @override
  String get promoNotFound => 'Промокод не найден';

  @override
  String get promoDisabled => 'Промокод неактивен';

  @override
  String get promoNotStarted => 'Промокод ещё не действует';

  @override
  String get promoExpired => 'Срок действия промокода истёк';

  @override
  String get promoUsageLimit => 'Лимит использования промокода исчерпан';

  @override
  String promoMinOrderRequired(String amount) {
    return 'Для промокода нужен заказ от $amount';
  }

  @override
  String get promoMinOrderNotReached => 'Сумма заказа недостаточна';

  @override
  String get checkoutDeliveryAddress => 'Адрес доставки';

  @override
  String get checkoutPaymentMethod => 'Способ оплаты';

  @override
  String get checkoutOrderSummary => 'Сводка заказа';

  @override
  String get fieldRegion => 'Область';

  @override
  String get fieldDistrictCity => 'Район / Город';

  @override
  String get fieldStreetHouse => 'Улица, номер дома';

  @override
  String get fieldHouseOptional => 'Дом (необязательно)';

  @override
  String get fieldApartmentOptional => 'Квартира (необязательно)';

  @override
  String get fieldDistrict => 'Район';

  @override
  String get fieldStreet => 'Улица';

  @override
  String fieldRequired(String field) {
    return 'Введите $field';
  }

  @override
  String get paymentCash => 'Наличные';

  @override
  String get paymentCardTransfer => 'Перевод на карту';

  @override
  String summaryItemsCount(int count) {
    return '$count товаров';
  }

  @override
  String get freeDeliveryNote => 'Доставка бесплатно при заказе от 200 000 сум';

  @override
  String get stepAddress => '📍 Адрес';

  @override
  String get stepPayment => '💳 Оплата';

  @override
  String get stepConfirm => '✅ Подтверждение';

  @override
  String get deliveryAddress => 'Адрес доставки';

  @override
  String get region => 'Область/Город';

  @override
  String get district => 'Район';

  @override
  String get street => 'Улица, дом';

  @override
  String get paymentMethod => 'Способ оплаты';

  @override
  String get cash => 'Наличные';

  @override
  String get cashDesc => 'Оплата при доставке';

  @override
  String get payme => 'Payme';

  @override
  String get click => 'Click';

  @override
  String get cardTransfer => 'Перевод на карту';

  @override
  String get cardNotice => 'Переведите сумму на указанный номер карты';

  @override
  String get placeOrder => '✅ Оформить заказ';

  @override
  String get orderPlaced => 'Ваш заказ принят!';

  @override
  String get orderSuccessTitle => 'Заказ оформлен!';

  @override
  String get orderSuccessDesc => 'Мы свяжемся с вами в ближайшее время';

  @override
  String get orderAcceptedTitle => 'Заказ принят!';

  @override
  String get orderAcceptedDesc => 'Мы свяжемся с вами в ближайшее время.';

  @override
  String get continueShopping => 'Продолжить покупки';

  @override
  String get myOrders => 'Мои заказы';

  @override
  String get noOrders => 'Заказов нет';

  @override
  String get noOrdersDesc => 'Оформите ваш первый заказ';

  @override
  String get noOrdersHint => 'Вы ещё ничего не заказывали';

  @override
  String get cancelOrderButton => 'Отменить';

  @override
  String get cancelOrderTitle => 'Отменить заказ';

  @override
  String cancelOrderConfirm(String orderNumber) {
    return 'Отменить заказ $orderNumber?';
  }

  @override
  String get no => 'Нет';

  @override
  String get yesCancelOrder => 'Да, отменить';

  @override
  String get orderDetail => 'Детали заказа';

  @override
  String get orderDetailTitle => 'Детали заказа';

  @override
  String get orderItemsSection => 'Товары';

  @override
  String get paymentMethodLabel => 'Способ оплаты:';

  @override
  String addressHouse(String house) {
    return 'Дом: $house';
  }

  @override
  String addressApartment(String apartment) {
    return 'Квартира: $apartment';
  }

  @override
  String get tracking => 'Отслеживание';

  @override
  String get cancelOrder => '❌ Отменить заказ';

  @override
  String get statusPending => 'Ожидание';

  @override
  String get statusConfirmed => 'Подтверждён';

  @override
  String get statusProcessing => 'Готовится';

  @override
  String get statusShipped => 'Отправлен';

  @override
  String get statusDelivering => 'Доставляется';

  @override
  String get statusDelivered => 'Доставлен';

  @override
  String get statusCancelled => 'Отменён';

  @override
  String get favorites => 'Избранное';

  @override
  String get noFavorites => 'Избранного нет';

  @override
  String get noFavoritesDesc => 'Сохраняйте понравившиеся товары';

  @override
  String get profile => 'Профиль';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get myAddresses => 'Мои адреса';

  @override
  String get notifications => 'Уведомления';

  @override
  String get language => 'Язык';

  @override
  String get selectLanguage => 'Выберите язык';

  @override
  String get uzbek => 'Узбекский';

  @override
  String get russian => 'Русский';

  @override
  String get help => 'Помощь / FAQ';

  @override
  String get about => 'О приложении';

  @override
  String get logout => 'Выйти';

  @override
  String get adminPanel => 'Админ-панель';

  @override
  String get adminDesc => 'Управление магазином';

  @override
  String get dashboard => 'Дашборд';

  @override
  String get adminProducts => 'Товары';

  @override
  String get adminCategories => 'Категории';

  @override
  String get adminOrders => 'Заказы';

  @override
  String get adminBanners => 'Баннеры';

  @override
  String get totalRevenue => 'Общий доход';

  @override
  String get users => 'Пользователи';

  @override
  String get recentOrders => 'Последние заказы';

  @override
  String get lowStock => 'Заканчивающиеся товары';

  @override
  String get allGood => 'Все товары в наличии';

  @override
  String get addNew => '+ Добавить';

  @override
  String get edit => 'Редактировать';

  @override
  String get delete => 'Удалить';

  @override
  String get save => '💾 Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get back => '← Назад';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get loginTitle => 'Добро пожаловать!';

  @override
  String get email => 'Email';

  @override
  String get password => 'Пароль';

  @override
  String get login => 'Войти';

  @override
  String get register => 'Регистрация';

  @override
  String get fullName => 'Полное имя';

  @override
  String get phone => 'Телефон';

  @override
  String get welcome => 'Добро пожаловать';

  @override
  String get loginRequired => 'Пожалуйста, войдите в систему';

  @override
  String get fillAllFields => 'Заполните все поля';

  @override
  String get wrongCredentials => 'Неверный email или пароль';

  @override
  String get registrationSuccess => 'Регистрация прошла успешно!';

  @override
  String get emailExists => 'Этот email уже зарегистрирован';

  @override
  String get minPassword => 'Пароль должен быть не менее 6 символов';

  @override
  String get profileSaved => 'Профиль сохранён!';

  @override
  String get addedToCart => 'добавлен в корзину!';

  @override
  String get removedFromCart => 'Товар удалён из корзины';

  @override
  String get cartCleared => 'Корзина очищена';

  @override
  String get addedToFavorites => 'Добавлено в избранное!';

  @override
  String get removedFromFavorites => 'Удалено из избранного';

  @override
  String get promoApplied => 'применён!';

  @override
  String get promoInvalid => 'Неверный промокод';

  @override
  String get minOrder => 'Минимальный заказ';

  @override
  String get productSaved => 'Товар сохранён!';

  @override
  String get productDeleted => 'Товар удалён';

  @override
  String get categorySaved => 'Категория сохранена!';

  @override
  String get categoryDeleted => 'Категория удалена';

  @override
  String get bannerSaved => 'Баннер сохранён!';

  @override
  String get bannerDeleted => 'Баннер удалён';

  @override
  String get orderStatusUpdated => 'Статус заказа обновлён';

  @override
  String get confirmDelete => 'Вы хотите удалить?';

  @override
  String get requiredFields => 'Заполните обязательные поля';

  @override
  String get copied => 'Скопировано!';

  @override
  String get errorOccurred => 'Произошла ошибка';

  @override
  String get retry => 'Повторить';

  @override
  String get noInternet => 'Нет соединения с интернетом';

  @override
  String get rateLimitError =>
      'Слишком много попыток. Попробуйте снова через несколько минут.';

  @override
  String get loading => 'Загрузка...';

  @override
  String get price => 'Цена';

  @override
  String get discountPrice => 'Цена со скидкой';

  @override
  String get category => 'Категория';

  @override
  String get stock => 'Количество на складе';

  @override
  String get shortDesc => 'Краткое описание';

  @override
  String get fullDesc => 'Полное описание';

  @override
  String get rating => 'Рейтинг';

  @override
  String get reviewCount => 'Количество отзывов';

  @override
  String get isNew => 'Новинка';

  @override
  String get isFeatured => 'Избранный';

  @override
  String get status => 'Статус';

  @override
  String get active => 'Активен';
}
