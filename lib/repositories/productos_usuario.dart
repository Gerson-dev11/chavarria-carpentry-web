import 'dart:typed_data';
import 'package:final_project/data/models/categoria.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:final_project/data/services/products_service.dart';

class ProductRepository {
  final ProductService _productService;

  ProductRepository(this._productService);

  Future<List<Producto>> fetchProducts() async {
    final data = await _productService.getProducts();
    return data.map(Producto.fromMap).toList();
  }

  Future<List<Categoria>> fetchCategories() async {
    final data = await _productService.getCategories();
    return data.map(Categoria.fromMap).toList();
  }

  Future<Producto> createProduct(Producto producto) async {
    final created = await _productService.addProduct(producto.toPayload());
    return Producto.fromMap(created);
  }

  Future<void> removeProduct(int id) async {
    await _productService.deleteProduct(id);
  }

  Future<Producto> updateProduct(Producto producto) async {
    final updated = await _productService.updateProduct(
      producto.idProducto,
      producto.toPayload(),
    );
    return Producto.fromMap(updated);
  }

  Future<Producto?> getProductById(int id) async {
    final data = await _productService.getProductById(id);
    if (data == null) return null;
    return Producto.fromMap(data);
  }

  Future<String> uploadProductImage({
    required Uint8List bytes,
    required String fileName,
    String contentType = 'image/jpeg',
  }) {
    return _productService.uploadProductImage(
      bytes: bytes,
      fileName: fileName,
      contentType: contentType,
    );
  }
}
