import 'package:final_project/data/models/categoria.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:final_project/repositories/productos_usuario.dart';
import 'package:flutter/foundation.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductRepository _repository;

  ProductViewModel(this._repository);

  List<Producto> _todos = [];
  List<Producto> _visibles = [];
  List<Categoria> _categorias = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Producto> get productos => _visibles;
  List<Producto> get todosLosProductos => _todos;
  List<Categoria> get categorias => _categorias;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Producto> get productosEnOferta => _visibles
      .where((p) => p.porcentajeDescuento > 0 && p.estaDisponible)
      .toList();

  List<Producto> get productosSinOferta => _visibles
      .where((p) => p.porcentajeDescuento == 0 && p.estaDisponible)
      .toList();

  Future<void> loadProducts({bool force = false}) async {
    if (_isLoading) return;
    if (_todos.isNotEmpty && !force) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.fetchProducts(),
        _repository.fetchCategories(),
      ]);
      _todos = results[0] as List<Producto>;
      _categorias = results[1] as List<Categoria>;
      _visibles = List<Producto>.from(_todos);
    } catch (e) {
      _errorMessage = 'Error al cargar productos: $e';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Producto?> getProductById(int id) async {
    for (final p in _todos) {
      if (p.idProducto == id) return p;
    }
    return _repository.getProductById(id);
  }

  Future<Producto> createProduct(Producto producto) async {
    final created = await _repository.createProduct(producto);
    _todos = [created, ..._todos];
    _visibles = List<Producto>.from(_todos);
    notifyListeners();
    return created;
  }

  Future<Producto> updateProduct(Producto producto) async {
    final updated = await _repository.updateProduct(producto);
    _todos = _todos
        .map((p) => p.idProducto == updated.idProducto ? updated : p)
        .toList();
    _visibles = _visibles
        .map((p) => p.idProducto == updated.idProducto ? updated : p)
        .toList();
    notifyListeners();
    return updated;
  }

  Future<void> deleteProduct(int id) async {
    await _repository.removeProduct(id);
    _todos = _todos.where((p) => p.idProducto != id).toList();
    _visibles = _visibles.where((p) => p.idProducto != id).toList();
    notifyListeners();
  }

  Future<String> uploadProductImage({
    required Uint8List bytes,
    required String fileName,
    String contentType = 'image/jpeg',
  }) {
    return _repository.uploadProductImage(
      bytes: bytes,
      fileName: fileName,
      contentType: contentType,
    );
  }

  void buscar(String query) {
    final texto = query.toLowerCase().trim();

    if (texto.isEmpty) {
      _visibles = List<Producto>.from(_todos);
    } else {
      _visibles = _todos.where((p) {
        final nombre = p.nombre.toLowerCase();
        final categoria = p.nombreCategoria?.toLowerCase() ?? '';
        final material = p.material?.toLowerCase() ?? '';
        return nombre.contains(texto) ||
            categoria.contains(texto) ||
            material.contains(texto);
      }).toList();
    }

    notifyListeners();
  }

  List<Producto> filtrarEnMemoria({
    String query = '',
    String? categoria,
    String? ordenPrecio,
    bool soloOfertas = false,
  }) {
    final q = query.trim().toLowerCase();
    var lista = _todos.where((p) {
      if (q.isNotEmpty) {
        final matchNombre = p.nombre.toLowerCase().contains(q);
        final matchCat =
            (p.nombreCategoria ?? '').toLowerCase().contains(q);
        final matchMat = (p.material ?? '').toLowerCase().contains(q);
        if (!matchNombre && !matchCat && !matchMat) return false;
      }

      if (categoria != null &&
          categoria.isNotEmpty &&
          categoria != 'Todos') {
        final catProducto = (p.nombreCategoria ?? '').toLowerCase().trim();
        if (catProducto != categoria.toLowerCase().trim()) return false;
      }

      if (soloOfertas && p.porcentajeDescuento <= 0) {
        return false;
      }

      return true;
    }).toList();

    if (ordenPrecio == 'asc') {
      lista.sort((a, b) => a.precioFinal.compareTo(b.precioFinal));
    } else if (ordenPrecio == 'desc') {
      lista.sort((a, b) => b.precioFinal.compareTo(a.precioFinal));
    }

    return lista;
  }

  List<String> obtenerCategorias() {
    if (_categorias.isNotEmpty) {
      return _categorias.map((c) => c.nombre).toList();
    }
    final cats = _todos
        .map((p) => p.nombreCategoria?.trim() ?? '')
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    cats.sort();
    return cats;
  }

  void limpiarBusqueda() {
    if (_visibles.length == _todos.length) return;
    _visibles = List<Producto>.from(_todos);
    notifyListeners();
  }
}
