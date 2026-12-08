import 'package:final_project/data/models/profile.dart';
import 'package:final_project/data/models/users.dart';
import 'package:final_project/data/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseAuthService _authService;

  AuthRepository(this._authService);

  Stream<AuthState> get onAuthStateChange => _authService.onAuthStateChange;

  User? getCurrentUser() => _authService.getCurrentUser();

  bool isSessionActive() => _authService.isSessionActive();

  Future<UserProfile?> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _authService.signInWithEmail(
      email: email,
      password: password,
    );
    final user = response.user;
    if (user == null) return null;

    return await getProfile(user.id);
  }

  Future<AuthResponse> registerUser(Usuario usuario) async {
    if (usuario.correo.trim().isNotEmpty &&
        await _authService.isEmailRegistered(usuario.correo.trim())) {
      throw Exception('Ya existe un usuario con ese correo.');
    }

    if (usuario.dui.trim().isNotEmpty &&
        await _authService.isDuiRegistered(usuario.dui.trim())) {
      throw Exception('Ya existe un usuario con ese DUI.');
    }

    final authRes = await _authService.signUpWithEmail(
      email: usuario.correo.trim(),
      password: usuario.password,
      metadata: {
        'nombre': usuario.nombre.trim(),
        'dui': usuario.dui.trim(),
        'direccion': usuario.direccion.trim(),
        'telefono': usuario.telefono1.trim(),
        'telefono_secundario': usuario.telefono2.trim(),
      },
    );

    final user = authRes.user;
    if (user == null) {
      throw Exception('No se pudo crear la cuenta en Supabase Auth.');
    }

    // Si hay sesión activa inmediatamente (sin confirmación por email), aseguramos el perfil
    if (authRes.session != null) {
      await _authService.upsertProfile({
        'id': user.id,
        'nombre': usuario.nombre.trim(),
        'dui': usuario.dui.trim().isEmpty ? null : usuario.dui.trim(),
        'direccion': usuario.direccion.trim(),
        'telefono': usuario.telefono1.trim(),
        'telefono_secundario': usuario.telefono2.trim(),
        'correo': usuario.correo.trim(),
      });
    }

    return authRes;
  }

  Future<void> signOut() => _authService.signOut();

  Future<void> sendPasswordResetEmail(String email) {
    return _authService.resetPasswordForEmail(email.trim());
  }

  Future<UserProfile?> getProfile(String userId) async {
    final data = await _authService.fetchProfile(userId);
    if (data == null) return null;
    return UserProfile.fromMap(data);
  }
}
