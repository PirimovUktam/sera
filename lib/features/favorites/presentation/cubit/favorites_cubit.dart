import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/storage_service.dart';

part 'favorites_state.dart';

/// Sevimlilar cubit'i — faqat mahsulot ID ro'yxatini boshqaradi.
///
/// Mahsulot ma'lumotlarini (Product obyektlari) yuklash `FavoritesPage`
/// ning o'z mas'uliyati: u `ProductRepository.getByIds` ni chaqiradi.
/// Bu cubit `StorageService` ga bog'liq — `ProductRepository` inject
/// qilinmaydi (features o'rtasidagi coupling minimal).
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._storage) : super(const FavoritesInitial());

  /// Test uchun — StorageService siz, boshlang'ich holat bilan.
  @visibleForTesting
  FavoritesCubit.forTest() : _storage = null, super(const FavoritesLoaded([]));

  final StorageService? _storage;

  void loadFavorites() {
    emit(FavoritesLoaded(_storage!.getFavoriteIds()));
  }

  Future<void> toggleFavorite(String productId) async {
    try {
      final next = await _storage!.toggleFavorite(productId);
      emit(FavoritesLoaded(next));
    } catch (e) {
      emit(FavoritesError(e.toString()));
    }
  }

  /// Mahsulot sevimlilarda borligini tekshiradi.
  /// State `FavoritesLoaded` bo'lmasa `false` qaytaradi (xavfsiz).
  bool isFavorite(String productId) {
    final s = state;
    if (s is FavoritesLoaded) return s.productIds.contains(productId);
    return false;
  }
}
