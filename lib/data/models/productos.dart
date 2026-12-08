class Producto {
  final int idProducto;
  final String nombre;
  final String? tipo;
  final String? material;
  final double? precio;
  final DateTime? fechaRegistro;
  final int? idCategoria;
  final String? nombreCategoria;
  final int porcentajeDescuento;
  final String? urlImagen;
  final String? codigoBarras;
  final int stock;
  final bool disponible;
  final String? descripcion;
  final String? dimensiones;
  final double? peso;
  final bool tieneEnvio;
  final String? creadoPor;
  final DateTime? createdAt;

  const Producto({
    required this.idProducto,
    required this.nombre,
    this.tipo,
    this.material,
    this.precio,
    this.fechaRegistro,
    this.idCategoria,
    this.nombreCategoria,
    this.porcentajeDescuento = 0,
    this.urlImagen,
    this.codigoBarras,
    this.stock = 0,
    this.disponible = true,
    this.descripcion,
    this.dimensiones,
    this.peso,
    this.tieneEnvio = true,
    this.creadoPor,
    this.createdAt,
  });

  double get precioFinal {
    final base = precio ?? 0.0;
    if (porcentajeDescuento > 0) {
      return base * (1 - porcentajeDescuento / 100);
    }
    return base;
  }

  bool get estaDisponible => disponible && stock > 0;

  factory Producto.fromMap(Map<String, dynamic> map) {
    final dynamic categoriaObj = map['categorias'] ?? map['categoria'];
    String? categoriaNombre;
    if (categoriaObj is Map<String, dynamic>) {
      categoriaNombre = categoriaObj['nombre'] as String?;
    }

    return Producto(
      idProducto: (map['id_producto'] as num).toInt(),
      nombre: (map['nombre'] as String?) ?? '',
      tipo: map['tipo'] as String?,
      material: map['material'] as String?,
      precio: map['precio'] != null ? (map['precio'] as num).toDouble() : null,
      fechaRegistro: map['fecha_registro'] != null
          ? DateTime.tryParse(map['fecha_registro'].toString())
          : null,
      idCategoria: map['id_categoria'] != null
          ? (map['id_categoria'] as num).toInt()
          : null,
      nombreCategoria: categoriaNombre,
      porcentajeDescuento:
          (map['porcentaje_descuento'] as num?)?.toInt() ?? 0,
      urlImagen: map['url_imagen'] as String?,
      codigoBarras: map['codigo_barras'] as String?,
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      disponible: (map['disponible'] as bool?) ?? true,
      descripcion: map['descripcion'] as String?,
      dimensiones: map['dimensiones'] as String?,
      peso: map['peso'] != null ? (map['peso'] as num).toDouble() : null,
      tieneEnvio: (map['tiene_envio'] as bool?) ?? true,
      creadoPor: map['creado_por'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'id_categoria': idCategoria,
      'precio': precio ?? 0.0,
      'dimensiones': dimensiones,
      'material': material,
      'peso': peso,
      'porcentaje_descuento': porcentajeDescuento,
      'stock': stock,
      'disponible': disponible,
      'tiene_envio': tieneEnvio,
      'url_imagen': urlImagen,
      'codigo_barras': codigoBarras,
    };
  }
}
