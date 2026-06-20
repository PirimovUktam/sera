/// Marshrut yo'llari uchun konstantalar.
/// String-literal ishlatish o'rniga shu klassdan foydalaning.
class RouteNames {
  RouteNames._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String verifyOtp = '/verify';

  // Bottom nav
  static const String home = '/home';
  static const String categories = '/categories';
  static const String cart = '/cart';
  static const String orders = '/orders';
  static const String profile = '/profile';

  // Detail
  static const String product = '/product'; // /:id
  static const String category = '/category'; // /:id
  static const String search = '/search';
  static const String favorites = '/favorites';
  static const String editProfile = '/edit-profile';

  // Checkout
  static const String checkout = '/checkout';
  static const String checkoutSuccess = '/checkout/success'; // /:id
  static const String orderDetail = '/order'; // /:id

  // Admin
  static const String admin = '/admin';
  static const String adminProducts = '/admin/products';
  static const String adminProductsAdd = '/admin/products/add';
  static const String adminProductsEdit = '/admin/products/edit'; // /:id
  static const String adminOrders = '/admin/orders';
  static const String adminOrderDetail = '/admin/orders'; // /:id
  static const String adminBanners = '/admin/banners';
}
