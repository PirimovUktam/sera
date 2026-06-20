import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../localization/locale_store.dart';
import '../models/cart_item.dart';

/// Lokal saqlash servisi (Hive asosida).
///
/// Box'lar:
/// - `settings` — til, auth token kabi kalit/qiymat juftliklari
/// - `cart` — savatdagi elementlar (JSON encoded)
/// - `favorites` — sevimli mahsulotlar id'lari ro'yxati
///
/// Eslatma: CartItem freezed klassi `fromJson` / `toJson` ni qo'llab-quvvatlaydi
/// (json_serializable orqali). Box'da JSON Map sifatida saqlanadi —
/// shu yo'l Hive TypeAdapter generatsiyasiga ehtiyojni qoldirmaydi.
class StorageService implements LocaleStore {
  StorageService._();

  static const String _settingsBoxName = 'settings';
  static const String _cartBoxName = 'cart';
  static const String _favoritesBoxName = 'favorites';

  static const String _kLanguage = 'lang';
  static const String _kAuthToken = 'token';
  static const String _kCartItems = 'items';
  static const String _kFavoriteIds = 'ids';

  late Box<dynamic> _settingsBox;
  late Box<dynamic> _cartBox;
  late Box<dynamic> _favoritesBox;

  /// Ilova ishga tushganda main.dart dan chaqiriladi.
  static Future<StorageService> create() async {
    final s = StorageService._();
    await s._init();
    return s;
  }

  Future<void> _init() async {
    await Hive.initFlutter();
    _settingsBox = await Hive.openBox<dynamic>(_settingsBoxName);
    _cartBox = await Hive.openBox<dynamic>(_cartBoxName);
    _favoritesBox = await Hive.openBox<dynamic>(_favoritesBoxName);
  }

  // ============================================================
  // Settings
  // ============================================================

  /// Tanlangan til kodi. Default: `uz`.
  @override
  String get language =>
      _settingsBox.get(_kLanguage, defaultValue: 'uz') as String;

  @override
  Future<void> setLanguage(String lang) => _settingsBox.put(_kLanguage, lang);

  String? get authToken => _settingsBox.get(_kAuthToken) as String?;

  Future<void> setAuthToken(String? token) async {
    if (token == null) {
      await _settingsBox.delete(_kAuthToken);
    } else {
      await _settingsBox.put(_kAuthToken, token);
    }
  }

  // ============================================================
  // Cart
  // ============================================================

  List<CartItem> getCartItems() {
    final raw = _cartBox.get(_kCartItems);
    if (raw is! String || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((m) => CartItem.fromJson(Map<String, dynamic>.from(m)))
        .toList(growable: false);
  }

  Future<void> saveCartItems(List<CartItem> items) {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    return _cartBox.put(_kCartItems, encoded);
  }

  Future<void> clearCart() => _cartBox.delete(_kCartItems);

  // ============================================================
  // Favorites
  // ============================================================

  List<String> getFavoriteIds() {
    final raw = _favoritesBox.get(_kFavoriteIds);
    if (raw is! List) return const [];
    return raw.whereType<String>().toList(growable: false);
  }

  Future<void> _saveFavoriteIds(List<String> ids) =>
      _favoritesBox.put(_kFavoriteIds, ids);

  /// Sevimlilarga qo'shadi yoki olib tashlaydi.
  /// Yangi ro'yxatni qaytaradi.
  Future<List<String>> toggleFavorite(String productId) async {
    final current = getFavoriteIds();
    final List<String> next;
    if (current.contains(productId)) {
      next = current.where((id) => id != productId).toList(growable: false);
    } else {
      next = [...current, productId];
    }
    await _saveFavoriteIds(next);
    return next;
  }

  bool isFavorite(String productId) => getFavoriteIds().contains(productId);
}
