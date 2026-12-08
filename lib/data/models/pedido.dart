class PedidoItem {
  final int id;
  final int pedidoId;
  final int productoId;
  final String nombreProducto;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;

  const PedidoItem({
    required this.id,
    required this.pedidoId,
    required this.productoId,
    required this.nombreProducto,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  factory PedidoItem.fromMap(Map<String, dynamic> map) {
    return PedidoItem(
      id: (map['id'] as num?)?.toInt() ?? 0,
      pedidoId: (map['pedido_id'] as num?)?.toInt() ?? 0,
      productoId: (map['producto_id'] as num?)?.toInt() ?? 0,
      nombreProducto: (map['nombre_producto'] as String?) ?? 'Producto',
      cantidad: (map['cantidad'] as num?)?.toInt() ?? 1,
      precioUnitario: (map['precio_unitario'] as num?)?.toDouble() ?? 0.0,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Pedido {
  final int idPedido;
  final String userId;
  final String estado;
  final double subtotal;
  final double total;
  final String? direccionEntrega;
  final String? telefonoContacto;
  final String? notas;
  final DateTime? createdAt;
  final List<PedidoItem> items;

  const Pedido({
    required this.idPedido,
    required this.userId,
    required this.estado,
    required this.subtotal,
    required this.total,
    this.direccionEntrega,
    this.telefonoContacto,
    this.notas,
    this.createdAt,
    this.items = const [],
  });

  factory Pedido.fromMap(Map<String, dynamic> map) {
    final rawItems = map['pedido_items'] as List<dynamic>? ?? const [];
    return Pedido(
      idPedido: (map['id_pedido'] as num).toInt(),
      userId: (map['user_id'] as String?) ?? '',
      estado: (map['estado'] as String?) ?? 'Pendiente de confirmación',
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      direccionEntrega: map['direccion_entrega'] as String?,
      telefonoContacto: map['telefono_contacto'] as String?,
      notas: map['notas'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(PedidoItem.fromMap)
          .toList(),
    );
  }
}
