import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthService {
  SupabaseClient get _client => Supabase.instance.client;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  User? getCurrentUser() => _client.auth.currentUser;

  bool isSessionActive() => _client.auth.currentSession != null;

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      throw Exception('Error de autenticación: ${e.message}');
    }
  }

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      return await _client.auth.signUp(
        email: email,
        password: password,
        data: metadata,
      );
    } on AuthException catch (e) {
      throw Exception('Error al registrarse: ${e.message}');
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> resetPasswordForEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw Exception('Error al enviar correo de recuperación: ${e.message}');
    }
  }

  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    return await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
  }

  Future<void> upsertProfile(Map<String, dynamic> profileData) async {
    await _client.from('profiles').upsert(profileData);
  }

  Future<bool> isDuiRegistered(String dui) async {
    final res = await _client
        .from('profiles')
        .select('id')
        .eq('dui', dui)
        .limit(1);
    return (res as List).isNotEmpty;
  }

  Future<bool> isEmailRegistered(String email) async {
    final res = await _client
        .from('profiles')
        .select('id')
        .eq('correo', email)
        .limit(1);
    return (res as List).isNotEmpty;
  }
}
