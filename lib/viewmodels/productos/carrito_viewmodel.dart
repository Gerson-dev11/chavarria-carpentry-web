import 'dart:convert';
import 'package:final_project/data/models/carrito.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:final_project/repositories/auth_repository.dart';
import 'package:final_project/repositories/cart_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AgregadoResultado {
  agregadoNuevo,
  yaExiste,
  sinStock,
  noAutenticado,
  error,
}

/// Gestor del carrito de cotización con persistencia local en navegador.
class CartViewModel extends ChangeNotifier {
  static const String _prefsKey = 'chavarria_cart_items';

  // Se mantienen en constructor por compatibilidad de firmas existentes.
  // ignore: unused_field
  final CartRepository _cartRepository;
  // ignore: unused_field
  final AuthRepository _authRepository;

  CartViewModel(this._cartRepository, this._authRepository);

  final List<CartItem> _items = [];
  List<CartItem> get items => List.unmodifiable(_items);

  bool _cargadoInicial = false;
  bool get cargadoInicial => _cargadoInicial;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.total);
  double get total => subtotal;
  int get cantidad => _items.fold(0, (acc, item) => acc + item.cantidad);

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_items.map((e) => e.toMap()).toList());
      await prefs.setString(_prefsKey, encoded);
    } catch (e) {
      debugPrint('Error guardando carrito local: $e');
    }
  }

  Future<void> loadItemsFromSupabase({bool force = false}) async {
    if (_isLoading) return;
    if (_cargadoInicial && !force) return;

    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      _items.clear();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final entry in decoded) {
            if (entry is Map<String, dynamic>) {
              _items.add(CartItem.fromMap(entry));
            } else if (entry is Map) {
              _items.add(CartItem.fromMap(Map<String, dynamic>.from(entry)));
            }
          }
        }
      }
      _cargadoInicial = true;
    } catch (e) {
      debugPrint('Error cargando carrito local: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Revalida precios y disponibilidad contra el catálogo vigente antes de cotizar.
  Future<void> revalidateWithProducts(List<Producto> latestProducts) async {
    if (latestProducts.isEmpty || _items.isEmpty) return;

    final byId = {for (final p in latestProducts) p.idProducto: p};
    bool changed = false;

    for (int i = 0; i < _items.length; i++) {
      final current = _items[i];
      final fresh = byId[current.productoId];
      if (fresh == null) continue;

      final updatedStock = fresh.estaDisponible ? fresh.stock : 0;
      final updatedQty = updatedStock > 0
          ? current.cantidad.clamp(1, updatedStock)
          : current.cantidad;
      final updatedPrice = fresh.precioFinal;

      if (updatedStock != current.stock ||
          updatedQty != current.cantidad ||
          updatedPrice != current.precio ||
          fresh.nombre != current.nombre) {
        _items[i] = current.copyWith(
          nombre: fresh.nombre,
          precio: updatedPrice,
          stock: updatedStock,
          cantidad: updatedQty,
          imagenUrl: fresh.urlImagen ?? current.imagenUrl,
        );
        changed = true;
      }
    }

    if (changed) {
      notifyListeners();
      await _persist();
    }
  }

  Future<AgregadoResultado> agregarProductoDirectoOptimizado({
    required Producto producto,
    int cantidad = 1,
  }) async {
    final index = _items.indexWhere((i) => i.productoId == producto.idProducto);
    if (index != -1) {
      return AgregadoResultado.yaExiste;
    }

    if (!producto.estaDisponible || cantidad > producto.stock) {
      return AgregadoResultado.sinStock;
    }

    final nuevoItem = CartItem(
      id: DateTime.now().microsecondsSinceEpoch,
      productoId: producto.idProducto,
      nombre: producto.nombre,
      cantidad: cantidad,
      precio: producto.precioFinal,
      imagenUrl: producto.urlImagen ?? '',
      stock: producto.stock,
    );

    _items.add(nuevoItem);
    notifyListeners();
    await _persist();
    return AgregadoResultado.agregadoNuevo;
  }

  Future<void> incrementarCantidadItem(int productoId) async {
    final index = _items.indexWhere((i) => i.productoId == productoId);
    if (index == -1) return;

    final item = _items[index];
    if (item.cantidad + 1 > item.stock) return;

    _items[index] = item.copyWith(cantidad: item.cantidad + 1);
    notifyListeners();
    await _persist();
  }

  Future<void> decrementarCantidadItem(int productoId) async {
    final index = _items.indexWhere((i) => i.productoId == productoId);
    if (index == -1) return;

    final item = _items[index];
    if (item.cantidad <= 1) return;

    _items[index] = item.copyWith(cantidad: item.cantidad - 1);
    notifyListeners();
    await _persist();
  }

  Future<void> eliminarItemDeCarrito(int itemId) async {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index == -1) return;

    _items.removeAt(index);
    notifyListeners();
    await _persist();
  }

  Future<void> limpiarCarritoRemoto() async {
    _items.clear();
    notifyListeners();
    await _persist();
  }

  void limpiarCarritoLocal() {
    _items.clear();
    _cargadoInicial = false;
    notifyListeners();
  }
}
