/// Format helperlari.
/// Eslatma: narxlar tizimda TIYINDA (int) saqlanadi. 1 so'm = 100 tiyin.
class PriceFormatter {
  PriceFormatter._();

  /// Tiyindan so'mga aylantirib, ming ajratgich bilan formatlaydi.
  /// Misol: 8 900 000 tiyin → "89 000 so'm".
  static String format(int tiyin) {
    final som = tiyin ~/ 100;
    final str = som.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(str[i]);
    }
    return '${buffer.toString()} so\'m';
  }

  /// So'mdan tiyinga aylantiradi.
  /// Misol: 89 000 so'm → 8 900 000 tiyin.
  static int toTiyin(int som) => som * 100;

  /// Chegirma summasini foizdan tiyinga aylantirib qaytaradi.
  /// Misol: original = 10 000 000 tiyin, percent = 15 → 1 500 000 tiyin.
  /// `int` da xatosiz hisob uchun: a*b ~/ 100 (yaxlitlash bilan).
  static int calculateDiscount(int originalTiyin, int percent) {
    return (originalTiyin * percent + 50) ~/ 100;
  }
}

/// Sana formatlash.
class DateFormatter {
  DateFormatter._();

  /// ISO-8601 stringni "DD.MM.YYYY HH:MM" ko'rinishida qaytaradi.
  /// Buyurtma kartasi va ro'yxati uchun.
  static String formatOrderDate(String isoDate) {
    final date = DateTime.parse(isoDate);
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$d.$m.${date.year} $h:$min';
  }
}
