import 'dart:convert';
import 'package:final_project/repositories/auth_repository.dart';
import 'package:final_project/repositories/favoritos_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gestor de favoritos con persistencia local en navegador (sin autenticación).
class FavoritosViewModel extends ChangeNotifier {
  static const String _prefsKey = 'chavarria_favorite_ids';

  // Se mantienen en constructor por compatibilidad de firmas existentes.
  // ignore: unused_field
  final FavoritosRepository _favoritosRepository;
  // ignore: unused_field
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

    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      _favoriteIds.clear();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is num) {
              _favoriteIds.add(item.toInt());
            }
          }
        }
      }
      _loaded = true;
    } catch (e) {
      debugPrint('Error al cargar favoritos locales: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(_favoriteIds.toList()));
    } catch (e) {
      debugPrint('Error guardando favoritos locales: $e');
    }
  }

  Future<bool> toggleFavorite(int productoId) async {
    final estabaEnFavoritos = _favoriteIds.contains(productoId);
    if (estabaEnFavoritos) {
      _favoriteIds.remove(productoId);
    } else {
      _favoriteIds.add(productoId);
    }
    notifyListeners();
    await _persist();
    return !estabaEnFavoritos;
  }

  void clear() {
    _favoriteIds.clear();
    _loaded = false;
    notifyListeners();
  }
}
