class Categoria {
  final int idCategoria;
  final String nombre;
  final String? descripcion;

  const Categoria({
    required this.idCategoria,
    required this.nombre,
    this.descripcion,
  });

  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      idCategoria: (map['id_categoria'] as num).toInt(),
      nombre: (map['nombre'] as String?) ?? '',
      descripcion: map['descripcion'] as String?,
    );
  }
}
