import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';

class PasswordResetViewModel {
  final AuthViewModel _authViewModel;

  PasswordResetViewModel(this._authViewModel);

  Future<void> enviarEnlaceRecuperacion(String correo) {
    return _authViewModel.sendPasswordReset(correo.trim());
  }
}
