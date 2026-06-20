import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/supabase_config.dart';
import 'core/di/service_locator.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase / Crashlytics — XAVFSIZ init: xato bo'lsa ilova ishga tushishini
  // BLOKLAMAYDI (Supabase kritik yo'l). Faqat crash-reporting o'chiq qoladi.
  await _initCrashReporting();

  // Supabase'ni faqat konfiguratsiya berilgan bo'lsa init qilamiz
  // (kalitlar --dart-define orqali). Bu testlarni va konfiguratsiyasiz
  // ishga tushirishni buzmaydi.
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  }

  await setupServiceLocator();
  runApp(const SeraApp());
}

/// Firebase'ni ishga tushiradi va Crashlytics global xato ushlagichlarini
/// sozlaydi. Har qanday xato yutib yuboriladi — ilova startup'i buzilmaydi.
Future<void> _initCrashReporting() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    final crashlytics = FirebaseCrashlytics.instance;
    // Debug build'larda hisobot yig'ishni o'chiramiz (faqat release'da yoqiladi).
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);

    // Flutter framework xatolari → Crashlytics.
    FlutterError.onError = crashlytics.recordFlutterFatalError;

    // Framework tashqarisidagi async/platforma xatolari → Crashlytics.
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (_) {
    // Firebase init muvaffaqiyatsiz (config yo'q / platforma qo'llab-quvvatlamaydi)
    // — ilova baribir ishga tushadi, faqat crash-reporting nofaol qoladi.
  }
}
