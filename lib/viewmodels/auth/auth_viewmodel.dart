import 'dart:async';
import 'package:final_project/data/models/profile.dart';
import 'package:final_project/data/models/users.dart';
import 'package:final_project/repositories/auth_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;
  StreamSubscription<AuthState>? _authSubscription;

  AuthViewModel(this._authRepository) {
    _authSubscription = _authRepository.onAuthStateChange.listen((_) {
      _syncProfile();
    });
  }

  UserProfile? _profile;
  bool _isLoading = false;
  bool _initialized = false;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isInitialized => _initialized;
  bool get isAuthenticated => _authRepository.getCurrentUser() != null;
  String? get currentUserId => _authRepository.getCurrentUser()?.id;
  bool get isAdmin => _profile?.isAdmin ?? false;
  String get displayName =>
      _profile?.nombre ??
      (_authRepository.getCurrentUser()?.email ?? 'Invitado');
  String get email =>
      _profile?.correo ??
      (_authRepository.getCurrentUser()?.email ?? 'invitado@chavarria.com');

  Future<void> initialize() async {
    if (_initialized) return;
    await _syncProfile();
    _initialized = true;
  }

  Future<void> _syncProfile() async {
    final user = _authRepository.getCurrentUser();
    if (user == null) {
      _profile = null;
      notifyListeners();
      return;
    }

    try {
      _profile = await _authRepository.getProfile(user.id);
    } catch (_) {
      _profile = null;
    }
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    final user = _authRepository.getCurrentUser();
    if (user == null) {
      _profile = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();
    try {
      _profile = await _authRepository.getProfile(user.id);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserProfile?> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      _profile = await _authRepository.signIn(
        email: email.trim(),
        password: password,
      );
      return _profile;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<AuthResponse> register(Usuario usuario) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _authRepository.registerUser(usuario);
      await _syncProfile();
      return res;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendPasswordReset(String email) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authRepository.sendPasswordResetEmail(email);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authRepository.signOut();
      _profile = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
