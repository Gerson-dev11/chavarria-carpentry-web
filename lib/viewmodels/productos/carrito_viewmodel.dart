import 'package:final_project/data/models/carrito.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:final_project/repositories/auth_repository.dart';
import 'package:final_project/repositories/cart_repository.dart';
import 'package:flutter/foundation.dart';

enum AgregadoResultado {
  agregadoNuevo,
  yaExiste,
  sinStock,
  noAutenticado,
  error,
}

class CartViewModel extends ChangeNotifier {
  final CartRepository _cartRepository;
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

  Future<void> loadItemsFromSupabase({bool force = false}) async {
    if (_isLoading) return;
    if (_cargadoInicial && !force) return;

    final user = _authRepository.getCurrentUser();
    if (user == null) {
      _items.clear();
      _cargadoInicial = true;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final fetched = await _cartRepository.fetchCartItems(user.id);
      _items
        ..clear()
        ..addAll(fetched);
      _cargadoInicial = true;
    } catch (e) {
      debugPrint('Error cargando carrito: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<AgregadoResultado> agregarProductoDirectoOptimizado({
    required Producto producto,
    int cantidad = 1,
  }) async {
    final user = _authRepository.getCurrentUser();
    if (user == null) return AgregadoResultado.noAutenticado;

    final index = _items.indexWhere((i) => i.productoId == producto.idProducto);
    if (index != -1) {
      return AgregadoResultado.yaExiste;
    }

    if (!producto.estaDisponible || cantidad > producto.stock) {
      return AgregadoResultado.sinStock;
    }

    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final nuevoItem = CartItem(
      id: tempId,
      productoId: producto.idProducto,
      nombre: producto.nombre,
      cantidad: cantidad,
      precio: producto.precioFinal,
      imagenUrl: producto.urlImagen ?? '',
      stock: producto.stock,
    );

    _items.add(nuevoItem);
    notifyListeners();

    try {
      final realId = await _cartRepository.addCartItem(
        userId: user.id,
        productoId: producto.idProducto,
        cantidad: cantidad,
      );

      final idx = _items.indexWhere((i) => i.id == tempId);
      if (idx != -1) {
        _items[idx] = _items[idx].copyWith(id: realId);
        notifyListeners();
      }
      return AgregadoResultado.agregadoNuevo;
    } catch (e) {
      _items.removeWhere((i) => i.id == tempId);
      notifyListeners();
      debugPrint('Error agregando al carrito: $e');
      return AgregadoResultado.error;
    }
  }

  Future<void> incrementarCantidadItem(int productoId) async {
    final user = _authRepository.getCurrentUser();
    if (user == null) return;

    final index = _items.indexWhere((i) => i.productoId == productoId);
    if (index == -1) return;

    final item = _items[index];
    if (item.cantidad + 1 > item.stock) return;

    final nuevaCantidad = item.cantidad + 1;
    _items[index] = item.copyWith(cantidad: nuevaCantidad);
    notifyListeners();

    try {
      await _cartRepository.updateQuantity(
        userId: user.id,
        productoId: productoId,
        cantidad: nuevaCantidad,
      );
    } catch (e) {
      _items[index] = item;
      notifyListeners();
      debugPrint('Error incrementando cantidad: $e');
    }
  }

  Future<void> decrementarCantidadItem(int productoId) async {
    final user = _authRepository.getCurrentUser();
    if (user == null) return;

    final index = _items.indexWhere((i) => i.productoId == productoId);
    if (index == -1) return;

    final item = _items[index];
    if (item.cantidad <= 1) return;

    final nuevaCantidad = item.cantidad - 1;
    _items[index] = item.copyWith(cantidad: nuevaCantidad);
    notifyListeners();

    try {
      await _cartRepository.updateQuantity(
        userId: user.id,
        productoId: productoId,
        cantidad: nuevaCantidad,
      );
    } catch (e) {
      _items[index] = item;
      notifyListeners();
      debugPrint('Error decrementando cantidad: $e');
    }
  }

  Future<void> eliminarItemDeCarrito(int itemId) async {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index == -1) return;
    final backup = _items[index];

    _items.removeAt(index);
    notifyListeners();

    try {
      await _cartRepository.removeCartItem(itemId);
    } catch (e) {
      _items.insert(index, backup);
      notifyListeners();
      debugPrint('Error eliminando item del carrito: $e');
    }
  }

  Future<void> limpiarCarritoRemoto() async {
    final user = _authRepository.getCurrentUser();
    if (user == null) return;

    final backup = List<CartItem>.from(_items);
    _items.clear();
    notifyListeners();

    try {
      await _cartRepository.clearCart(user.id);
    } catch (e) {
      _items
        ..clear()
        ..addAll(backup);
      notifyListeners();
      rethrow;
    }
  }

  void limpiarCarritoLocal() {
    _items.clear();
    _cargadoInicial = false;
    notifyListeners();
  }
}
