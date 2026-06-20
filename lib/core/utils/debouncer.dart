import 'dart:async';

import 'package:flutter/foundation.dart';

/// Foydalanuvchi tez-tez kiritadigan inputlar uchun debouncer
/// (masalan, qidiruv maydoni). Har chaqiriqda timer qayta o'rnatiladi —
/// belgilangan vaqtdan keyin oxirgi action ishga tushadi.
///
/// Misol:
/// ```dart
/// final _debouncer = Debouncer(milliseconds: 300);
/// onChanged: (q) => _debouncer.run(() => cubit.searchProducts(q));
/// ```
class Debouncer {
  Debouncer({this.milliseconds = 500});

  final int milliseconds;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() => _timer?.cancel();
}
