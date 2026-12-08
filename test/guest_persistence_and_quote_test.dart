import 'package:final_project/data/models/productos.dart';
import 'package:final_project/data/services/local_demo_services.dart';
import 'package:final_project/repositories/auth_repository.dart';
import 'package:final_project/repositories/cart_repository.dart';
import 'package:final_project/repositories/favoritos_repository.dart';
import 'package:final_project/repositories/pedidos_repository.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/favoritos.dart';
import 'package:final_project/viewmodels/servicios/viewmodel_pedidos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'Guest visitor can add to cart/favorites, persist across reload, revalidate and submit quote',
    () async {
      SharedPreferences.setMockInitialValues({});

      final authRepo = AuthRepository(LocalAuthService());
      final cartRepo = CartRepository(LocalCartService());
      final favRepo = FavoritosRepository(LocalFavoritesService());
      final pedidosRepo = PedidosRepository(LocalPedidosService());

      final producto = Producto.fromMap({
        'id_producto': 1,
        'nombre': 'Mesa de Comedor Roble',
        'precio': 420.0,
        'porcentaje_descuento': 15,
        'stock': 6,
        'disponible': true,
        'categorias': {'nombre': 'Comedor'},
      });

      // 1. Add to favorites and cart without authentication
      final favVM1 = FavoritosViewModel(favRepo, authRepo);
      final cartVM1 = CartViewModel(cartRepo, authRepo);

      final favAdded = await favVM1.toggleFavorite(producto.idProducto);
      expect(favAdded, isTrue);

      final cartRes = await cartVM1.agregarProductoDirectoOptimizado(
        producto: producto,
        cantidad: 2,
      );
      expect(cartRes, AgregadoResultado.agregadoNuevo);

      // Duplicate prevention
      final dupRes = await cartVM1.agregarProductoDirectoOptimizado(
        producto: producto,
        cantidad: 1,
      );
      expect(dupRes, AgregadoResultado.yaExiste);

      // 2. Simulate browser refresh with fresh ViewModels
      final favVM2 = FavoritosViewModel(favRepo, authRepo);
      final cartVM2 = CartViewModel(cartRepo, authRepo);

      await favVM2.loadFavorites(force: true);
      await cartVM2.loadItemsFromSupabase(force: true);

      expect(favVM2.isFavorite(1), isTrue);
      expect(cartVM2.items.length, 1);
      expect(cartVM2.cantidad, 2);
      expect(cartVM2.total, closeTo(714.0, 0.01)); // 420 * 0.85 * 2

      // 3. Revalidate against updated catalog price before quoting
      final updatedProducto = Producto.fromMap({
        'id_producto': 1,
        'nombre': 'Mesa de Comedor Roble',
        'precio': 400.0,
        'porcentaje_descuento': 10,
        'stock': 6,
        'disponible': true,
        'categorias': {'nombre': 'Comedor'},
      });
      await cartVM2.revalidateWithProducts([updatedProducto]);
      expect(cartVM2.total, closeTo(720.0, 0.01)); // 400 * 0.90 * 2

      // 4. Submit quote without authentication
      final pedidosVM = PedidosViewModel(pedidosRepo, authRepo);
      final pedido = await pedidosVM.submitQuoteOrder(
        items: cartVM2.items,
        nombreContacto: 'María López',
        telefonoContacto: '7123-4567',
        direccionEntrega: 'San Miguel',
      );
      expect(pedido.idPedido, greaterThan(0));
      expect(pedido.total, closeTo(720.0, 0.01));
    },
  );
}
