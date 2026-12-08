class UserProfile {
  final String id;
  final String nombre;
  final String correo;
  final String? dui;
  final String? direccion;
  final String? telefono;
  final String? telefonoSecundario;
  final String role;
  final DateTime? createdAt;

  const UserProfile({
    required this.id,
    required this.nombre,
    required this.correo,
    this.dui,
    this.direccion,
    this.telefono,
    this.telefonoSecundario,
    this.role = 'customer',
    this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: (map['id'] as String?) ?? '',
      nombre: (map['nombre'] as String?) ?? 'Cliente',
      correo: (map['correo'] as String?) ?? '',
      dui: map['dui'] as String?,
      direccion: map['direccion'] as String?,
      telefono: map['telefono'] as String?,
      telefonoSecundario: map['telefono_secundario'] as String?,
      role: (map['role'] as String?) ?? 'customer',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }
}
