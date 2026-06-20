import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../localization/locale_cubit.dart';
import '../models/localized_text.dart';

/// `LocalizedText` uchun `BuildContext` ga bog'liq extension.
///
/// Joriy `LocaleCubit` state'idan til kodini o'qib, mos matnni qaytaradi.
/// Hardcode `.uz` yoki `.ru` ishlatish o'rniga shu extension'dan foydalaning.
///
/// Misol:
/// ```dart
/// Text(product.name.localized(context))
/// ```
extension LocalizedTextX on LocalizedText {
  /// Joriy ilovа tiliga mos matnni qaytaradi.
  /// Qo'llab-quvvatlanmaydigan til uchun `uz` (asosiy til) fallback.
  String localized(BuildContext context) {
    final locale = context.read<LocaleCubit>().state;
    return switch (locale.languageCode) {
      'ru' => ru,
      _ => uz, // 'uz' va boshqa barcha kodlar uchun uz (fallback)
    };
  }
}
