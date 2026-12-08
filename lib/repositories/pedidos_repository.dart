import 'package:final_project/data/models/carrito.dart';
import 'package:final_project/data/models/pedido.dart';
import 'package:final_project/data/services/pedidos.dart';

class PedidosRepository {
  final PedidosService _pedidosService;

  PedidosRepository(this._pedidosService);

  Future<Pedido> createQuoteOrder({
    required String userId,
    required List<CartItem> items,
    String? direccionEntrega,
    String? telefonoContacto,
    String? notas,
  }) async {
    final subtotal = items.fold<double>(0.0, (sum, item) => sum + item.total);

    final pedidoData = {
      'user_id': userId,
      'estado': 'Pendiente de confirmación',
      'subtotal': subtotal,
      'total': subtotal,
      'direccion_entrega': direccionEntrega,
      'telefono_contacto': telefonoContacto,
      'notas': notas,
    };

    final itemsData = items
        .map((item) => {
              'producto_id': item.productoId,
              'nombre_producto': item.nombre,
              'cantidad': item.cantidad,
              'precio_unitario': item.precio,
              'subtotal': item.total,
            })
        .toList();

    final created = await _pedidosService.createPedido(
      pedidoData: pedidoData,
      itemsData: itemsData,
    );

    return Pedido.fromMap(created);
  }

  Future<List<Pedido>> fetchUserOrders(String userId) async {
    final rows = await _pedidosService.getUserPedidos(userId);
    return rows.map(Pedido.fromMap).toList();
  }
}
