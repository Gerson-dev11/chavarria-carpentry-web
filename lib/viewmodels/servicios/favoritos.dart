import 'package:final_project/repositories/auth_repository.dart';
import 'package:final_project/repositories/favoritos_repository.dart';
import 'package:flutter/foundation.dart';

class FavoritosViewModel extends ChangeNotifier {
  final FavoritosRepository _favoritosRepository;
  final AuthRepository _authRepository;

  FavoritosViewModel(this._favoritosRepository, this._authRepository);

  final Set<int> _favoriteIds = <int>{};
  bool _isLoading = false;
  bool _loaded = false;

  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);
  bool get isLoading => _isLoading;
  bool get hasLoaded => _loaded;

  bool isFavorite(int productoId) => _favoriteIds.contains(productoId);

  Future<void> loadFavorites({bool force = false}) async {
    if (_isLoading) return;
    if (_loaded && !force) return;

    final user = _authRepository.getCurrentUser();
    if (user == null) {
      _favoriteIds.clear();
      _loaded = true;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final ids = await _favoritosRepository.fetchFavoriteIds(user.id);
      _favoriteIds
        ..clear()
        ..addAll(ids);
      _loaded = true;
    } catch (e) {
      debugPrint('Error al cargar favoritos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleFavorite(int productoId) async {
    final user = _authRepository.getCurrentUser();
    if (user == null) {
      throw StateError('Debes iniciar sesión para gestionar favoritos.');
    }

    final estabaEnFavoritos = _favoriteIds.contains(productoId);
    if (estabaEnFavoritos) {
      _favoriteIds.remove(productoId);
    } else {
      _favoriteIds.add(productoId);
    }
    notifyListeners();

    try {
      if (estabaEnFavoritos) {
        await _favoritosRepository.removeFavorite(
          userId: user.id,
          productoId: productoId,
        );
        return false;
      } else {
        await _favoritosRepository.addFavorite(
          userId: user.id,
          productoId: productoId,
        );
        return true;
      }
    } catch (e) {
      if (estabaEnFavoritos) {
        _favoriteIds.add(productoId);
      } else {
        _favoriteIds.remove(productoId);
      }
      notifyListeners();
      rethrow;
    }
  }

  void clear() {
    _favoriteIds.clear();
    _loaded = false;
    notifyListeners();
  }
}
