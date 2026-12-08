class RegisterValidators {
  static final RegExp _nameRegExp = RegExp(r'^[a-zA-ZÀ-ÿ\s]+$');
  static final RegExp _duiRegExp = RegExp(r'^\d{8}-\d$');
  static final RegExp _emailRegExp =
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  static final RegExp _phoneRegExp = RegExp(r'^[67]\d{7}$');

  static String? validarNombre(String? nombre) {
    final val = nombre?.trim() ?? '';
    if (val.isEmpty) return 'El nombre es obligatorio.';
    return _nameRegExp.hasMatch(val)
        ? null
        : 'El nombre no debe contener números ni símbolos.';
  }

  static String? validarDui(String? dui) {
    final val = dui?.trim() ?? '';
    if (val.isEmpty) return 'El DUI es obligatorio.';
    return _duiRegExp.hasMatch(val)
        ? null
        : 'Formato de DUI inválido. Ej: 12345678-9';
  }

  static String? validarDireccion(String? direccion) {
    if (direccion == null || direccion.trim().isEmpty) {
      return 'La dirección es obligatoria.';
    }
    return null;
  }

  static String? validarTelefono(String? tel) {
    final val = tel?.trim() ?? '';
    if (val.isEmpty) return 'El teléfono es obligatorio.';
    return _phoneRegExp.hasMatch(val)
        ? null
        : 'El teléfono debe tener 8 dígitos y comenzar con 6 o 7.';
  }

  static String? validarCorreo(String? correo) {
    final val = correo?.trim() ?? '';
    if (val.isEmpty) return 'El correo es obligatorio.';
    return _emailRegExp.hasMatch(val) ? null : 'Correo electrónico inválido.';
  }

  static String? validarContrasena(String? pass) {
    final val = pass ?? '';
    if (val.length < 6) {
      return 'La contraseña debe tener mínimo 6 caracteres.';
    }
    return null;
  }
}
