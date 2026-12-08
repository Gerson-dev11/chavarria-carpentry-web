import 'package:final_project/data/models/carrito.dart';
import 'package:final_project/data/services/cart_service.dart';

class CartRepository {
  final CartService _cartService;

  CartRepository(this._cartService);

  Future<List<CartItem>> fetchCartItems(String userId) async {
    final rows = await _cartService.getCartItems(userId);
    final List<CartItem> items = [];

    for (final row in rows) {
      final p = row['productos'] as Map<String, dynamic>?;
      if (p == null) continue;

      final precioBase = (p['precio'] as num?)?.toDouble() ?? 0.0;
      final descuento = (p['porcentaje_descuento'] as num?)?.toInt() ?? 0;
      final precioFinal = descuento > 0
          ? precioBase * (1 - descuento / 100)
          : precioBase;
      final cantidad = (row['cantidad'] as num?)?.toInt() ?? 1;

      items.add(
        CartItem(
          id: (row['id'] as num).toInt(),
          productoId: (p['id_producto'] as num).toInt(),
          nombre: (p['nombre'] as String?) ?? '',
          cantidad: cantidad > 0 ? cantidad : 1,
          precio: precioFinal,
          imagenUrl: (p['url_imagen'] as String?) ?? '',
          stock: (p['stock'] as num?)?.toInt() ?? 0,
        ),
      );
    }

    return items;
  }

  Future<int> addCartItem({
    required String userId,
    required int productoId,
    required int cantidad,
  }) async {
    final res = await _cartService.addCartItem(
      userId: userId,
      productoId: productoId,
      cantidad: cantidad,
    );
    return (res['id'] as num).toInt();
  }

  Future<void> updateQuantity({
    required String userId,
    required int productoId,
    required int cantidad,
  }) {
    return _cartService.updateCartItemQuantity(
      userId: userId,
      productoId: productoId,
      cantidad: cantidad,
    );
  }

  Future<void> removeCartItem(int itemId) => _cartService.removeCartItem(itemId);

  Future<void> clearCart(String userId) => _cartService.clearCart(userId);
}
