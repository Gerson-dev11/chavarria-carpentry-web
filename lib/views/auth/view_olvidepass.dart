import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/auth/viewmodel_login.dart';
import 'package:final_project/viewmodels/auth/viewmodel_password.dart';
import 'package:final_project/views/home/widgets/custom_appbar_home.dart';
import 'package:final_project/views/home/widgets/custom_footer.dart';
import 'package:final_project/views/home/widgets/custom_showdialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class VistaOlvidePassword extends StatefulWidget {
  const VistaOlvidePassword({super.key});

  @override
  State<VistaOlvidePassword> createState() => _VistaOlvidePasswordState();
}

class _VistaOlvidePasswordState extends State<VistaOlvidePassword> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  bool _correoEnviado = false;

  @override
  void dispose() {
    _correoController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _enviarEnlace() async {
    if (!_formKey.currentState!.validate()) return;

    final authVM = context.read<AuthViewModel>();
    final resetVM = PasswordResetViewModel(authVM);

    try {
      await resetVM.enviarEnlaceRecuperacion(_correoController.text.trim());
      if (!mounted) return;
      setState(() => _correoEnviado = true);
      showFeedbackDialog(
        context: context,
        title: 'Correo enviado',
        message:
            'Si el correo está registrado, recibirás un enlace oficial de Supabase para restablecer tu contraseña.',
        isSuccess: true,
      );
    } catch (e) {
      if (!mounted) return;
      showFeedbackDialog(
        context: context,
        title: 'Error',
        message: e.toString().replaceFirst('Exception: ', ''),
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
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 40,
                      ),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 520),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back),
                                onPressed: () => context.go('/login'),
                              ),
                              const SizedBox(height: 10),
                              const Center(
                                child: Text(
                                  'Recuperar contraseña',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Ingresa tu correo electrónico y Supabase te enviará un enlace seguro para restablecer tu contraseña.',
                                style: TextStyle(color: Colors.black54),
                              ),
                              const SizedBox(height: 24),
                              TextFormField(
                                controller: _correoController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  labelText: 'Correo electrónico',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                validator: LoginValidators.validateEmail,
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed:
                                      authVM.isLoading ? null : _enviarEnlace,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFEC7521),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  child: Text(
                                    authVM.isLoading
                                        ? 'Enviando...'
                                        : _correoEnviado
                                            ? 'Reenviar enlace'
                                            : 'Enviar enlace de recuperación',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const AppFooter(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
