class CartItem {
  final int id;
  final int productoId;
  final String nombre;
  final int cantidad;
  final double precio;
  final String imagenUrl;
  final int stock;

  const CartItem({
    required this.id,
    required this.productoId,
    required this.nombre,
    required this.cantidad,
    required this.precio,
    required this.imagenUrl,
    required this.stock,
  });

  double get total => cantidad * precio;

  Map<String, dynamic> toMap() => {
        'id': id,
        'productoId': productoId,
        'nombre': nombre,
        'cantidad': cantidad,
        'precio': precio,
        'imagenUrl': imagenUrl,
        'stock': stock,
      };

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: (map['id'] as num?)?.toInt() ?? 0,
      productoId: (map['productoId'] as num?)?.toInt() ?? 0,
      nombre: map['nombre']?.toString() ?? '',
      cantidad: (map['cantidad'] as num?)?.toInt() ?? 1,
      precio: (map['precio'] as num?)?.toDouble() ?? 0.0,
      imagenUrl: map['imagenUrl']?.toString() ?? '',
      stock: (map['stock'] as num?)?.toInt() ?? 0,
    );
  }

  CartItem copyWith({
    int? id,
    int? productoId,
    String? nombre,
    int? cantidad,
    double? precio,
    String? imagenUrl,
    int? stock,
  }) {
    return CartItem(
      id: id ?? this.id,
      productoId: productoId ?? this.productoId,
      nombre: nombre ?? this.nombre,
      cantidad: cantidad ?? this.cantidad,
      precio: precio ?? this.precio,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      stock: stock ?? this.stock,
    );
  }
}
