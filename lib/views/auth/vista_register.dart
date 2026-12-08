import 'package:final_project/data/models/users.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/auth/viewmodel_register.dart';
import 'package:final_project/views/home/widgets/custom_appbar_home.dart';
import 'package:final_project/views/home/widgets/custom_footer.dart';
import 'package:final_project/views/home/widgets/custom_showdialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _duiController = TextEditingController();
  final _direccionController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _confirmarController = TextEditingController();
  final _searchController = TextEditingController();
  bool _aceptaTerminos = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _duiController.dispose();
    _direccionController.dispose();
    _telefonoController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    _confirmarController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_aceptaTerminos) {
      showFeedbackDialog(
        context: context,
        title: 'Acepta los términos',
        message: 'Debes aceptar los Términos y Condiciones antes de continuar.',
        isSuccess: false,
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final authVM = context.read<AuthViewModel>();
    final usuario = Usuario(
      nombre: _nombreController.text.trim(),
      dui: _duiController.text.trim(),
      correo: _correoController.text.trim(),
      telefono1: _telefonoController.text.trim(),
      telefono2: '',
      direccion: _direccionController.text.trim(),
      password: _contrasenaController.text,
    );

    try {
      final res = await authVM.register(usuario);
      if (!mounted) return;

      final requiereConfirmacion = res.session == null;
      showFeedbackDialog(
        context: context,
        title: 'Registro exitoso',
        message: requiereConfirmacion
            ? 'Tu cuenta fue creada. Revisa tu correo para confirmar tu cuenta antes de iniciar sesión.'
            : 'Tu cuenta fue creada correctamente.',
        isSuccess: true,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go(requiereConfirmacion ? '/login' : '/');
            },
            child: Text(requiereConfirmacion ? 'Iniciar sesión' : 'Continuar'),
          ),
        ],
      );
    } catch (e) {
      if (!mounted) return;
      showFeedbackDialog(
        context: context,
        title: 'Error en el registro',
        message: e.toString().replaceAll('Exception: ', ''),
        isSuccess: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4E3D0),
      drawer: UniversalTopBar.buildDrawer(context),
      endDrawer: UniversalTopBar.buildCartDrawer(context),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: UniversalTopBar(
          useSliver: false,
          appBarColor: const Color.fromARGB(255, 51, 51, 51),
          allProducts: const [],
          searchController: _searchController,
          onSearchSubmitted: (q) =>
              context.go('/catalogo?q=${Uri.encodeComponent(q)}'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back),
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/');
                                }
                              },
                            ),
                            const Expanded(
                              child: Center(
                                child: Text(
                                  'Regístrate',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          runSpacing: 16,
                          spacing: 16,
                          alignment: WrapAlignment.center,
                          children: [
                            _buildTextField(
                              controller: _nombreController,
                              label: 'Nombre Completo',
                              validator: RegisterValidators.validarNombre,
                            ),
                            _buildTextField(
                              controller: _duiController,
                              label: 'DUI (ej. 12345678-9)',
                              keyboardType: TextInputType.number,
                              validator: RegisterValidators.validarDui,
                              onChanged: (value) {
                                if (value.length == 8 && !value.contains('-')) {
                                  _duiController.text = '$value-';
                                  _duiController.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(
                                      offset: _duiController.text.length,
                                    ),
                                  );
                                }
                              },
                            ),
                            _buildTextField(
                              controller: _direccionController,
                              label: 'Dirección',
                              validator: RegisterValidators.validarDireccion,
                            ),
                            _buildTextField(
                              controller: _telefonoController,
                              label: 'Teléfono (ej. 71234567)',
                              keyboardType: TextInputType.phone,
                              validator: RegisterValidators.validarTelefono,
                            ),
                            _buildTextField(
                              controller: _correoController,
                              label: 'Correo',
                              keyboardType: TextInputType.emailAddress,
                              validator: RegisterValidators.validarCorreo,
                            ),
                            _buildTextField(
                              controller: _contrasenaController,
                              label: 'Contraseña',
                              obscureText: true,
                              validator: RegisterValidators.validarContrasena,
                            ),
                            _buildTextField(
                              controller: _confirmarController,
                              label: 'Confirmar Contraseña',
                              obscureText: true,
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Confirma tu contraseña.';
                                }
                                if (v != _contrasenaController.text) {
                                  return 'Las contraseñas no coinciden.';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _aceptaTerminos,
                          onChanged: (value) =>
                              setState(() => _aceptaTerminos = value ?? false),
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Wrap(
                            children: [
                              const Text('Acepto los '),
                              GestureDetector(
                                onTap: () => context.push('/terminos'),
                                child: const Text(
                                  'Términos y Condiciones',
                                  style: TextStyle(
                                    decoration: TextDecoration.underline,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 250,
                          child: ElevatedButton.icon(
                            onPressed: authVM.isLoading ? null : _submitForm,
                            icon: authVM.isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.person_add),
                            label: Text(
                              authVM.isLoading
                                  ? 'Registrando...'
                                  : 'Regístrate',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEC7521),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('¿Ya tienes cuenta? '),
                            TextButton(
                              onPressed: () => context.go('/login'),
                              child: const Text(
                                'Ingresa aquí',
                                style: TextStyle(color: Colors.green),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            const AppFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    void Function(String)? onChanged,
  }) {
    return SizedBox(
      width: 300,
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }
}
