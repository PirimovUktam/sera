import 'dart:async';

import 'package:flutter/foundation.dart';

/// `Stream` ni `Listenable` ga aylantiruvchi adapter.
///
/// `GoRouter.refreshListenable` faqat `Listenable` qabul qiladi; biz esa
/// `AuthCubit.stream` (yoki har qanday Bloc/Cubit stream) bo'yicha redirect'ni
/// qayta hisoblashni xohlaymiz. Har stream eventda `notifyListeners()`
/// chaqiriladi va router redirect'i qayta ishga tushadi.
///
/// Lifecycle: `dispose()` da subscription bekor qilinadi.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    // Boshlang'ich notify — initial state'ga ham redirect ishlasin.
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
