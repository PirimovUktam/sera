/// Form maydonlari uchun validator'lar.
/// Xato matnlari hozir uz tilida qattiq kodlangan.
/// Keyinchalik AppLocalizations bilan almashtiriladi.
class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$',
  );

  // Uzbek telefon: +998 va 9 raqam.
  static final RegExp _phoneRegex = RegExp(r'^\+?998\d{9}$');

  // Telefon kiritishda probelni, tireni va qavslarni olib tashlash uchun.
  static final RegExp _phoneCleanRegex = RegExp(r'[\s\-\(\)]');

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email kiriting';
    if (!_emailRegex.hasMatch(value)) {
      return 'Noto\'g\'ri email format';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.isEmpty) return 'Telefon kiriting';
    final cleaned = value.replaceAll(_phoneCleanRegex, '');
    if (!_phoneRegex.hasMatch(cleaned)) {
      return 'Noto\'g\'ri telefon format';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Parol kiriting';
    if (value.length < 6) return 'Kamida 6 ta belgi';
    return null;
  }

  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName kiritish shart';
    }
    return null;
  }
}
