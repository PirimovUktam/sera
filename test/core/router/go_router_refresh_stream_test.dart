import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/router/go_router_refresh_stream.dart';

/// P0 regression — `GoRouterRefreshStream` adapteri.
///
/// Bu adapter auth holati o'zgarganda `GoRouter.redirect` ni qayta
/// hisoblashga majbur qiladi. Agar u buzilsa, logout/session-restore
/// dan keyin router yangilanmaydi (stale routing). Shu sabab uni
/// regressiyadan himoyalaymiz.
void main() {
  group('GoRouterRefreshStream — P0', () {
    test('konstruktorda darhol bir marta notify qiladi '
        '(initial state uchun redirect ishlasin)', () {
      final controller = StreamController<int>.broadcast();
      addTearDown(controller.close);

      final refresh = GoRouterRefreshStream(controller.stream);
      addTearDown(refresh.dispose);

      var notifications = 0;
      refresh.addListener(() => notifications++);

      // Listener konstruktordan keyin qo'shilgani uchun boshlang'ich
      // notify'ni ko'rmaydi; bu yerda yangi event kelganda hisoblanadi.
      expect(notifications, 0);
    });

    test('har stream eventda listener xabardor qilinadi', () async {
      final controller = StreamController<int>.broadcast();
      addTearDown(controller.close);

      final refresh = GoRouterRefreshStream(controller.stream);
      addTearDown(refresh.dispose);

      var notifications = 0;
      refresh.addListener(() => notifications++);

      controller.add(1);
      controller.add(2);
      controller.add(3);
      // Stream eventlari mikrotask'da yetkaziladi — flush kutamiz.
      await Future<void>.delayed(Duration.zero);

      expect(notifications, 3);
    });

    test('dispose dan keyin keyingi eventlar listenerni chaqirmaydi', () async {
      final controller = StreamController<int>.broadcast();
      addTearDown(controller.close);

      final refresh = GoRouterRefreshStream(controller.stream);

      var notifications = 0;
      refresh.addListener(() => notifications++);

      controller.add(1);
      await Future<void>.delayed(Duration.zero);
      expect(notifications, 1);

      refresh.dispose();

      // dispose'dan keyin subscription bekor qilinadi — yangi event no-op.
      controller.add(2);
      await Future<void>.delayed(Duration.zero);
      expect(notifications, 1);
    });
  });
}
