import 'package:final_project/data/services/favorites_service.dart';

class FavoritosRepository {
  final FavoritesService _favoritesService;

  FavoritosRepository(this._favoritesService);

  Future<Set<int>> fetchFavoriteIds(String userId) async {
    final ids = await _favoritesService.getFavoriteProductIds(userId);
    return ids.toSet();
  }

  Future<void> addFavorite({
    required String userId,
    required int productoId,
  }) {
    return _favoritesService.addFavorite(
      userId: userId,
      productoId: productoId,
    );
  }

  Future<void> removeFavorite({
    required String userId,
    required int productoId,
  }) {
    return _favoritesService.removeFavorite(
      userId: userId,
      productoId: productoId,
    );
  }
}
