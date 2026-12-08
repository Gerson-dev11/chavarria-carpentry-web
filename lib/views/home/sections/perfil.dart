import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/views/home/widgets/custom_appbar_universal.dart';
import 'package:final_project/views/home/widgets/custom_footer.dart';
import 'package:final_project/views/home/widgets/historialpedidos.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class PerfilUsuarioPage extends StatefulWidget {
  final String initialTab;

  const PerfilUsuarioPage({super.key, this.initialTab = 'perfil'});

  @override
  State<PerfilUsuarioPage> createState() => _PerfilUsuarioPageState();
}

class _PerfilUsuarioPageState extends State<PerfilUsuarioPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final productos = context.watch<ProductViewModel>().todosLosProductos;

    if (!authVM.isAuthenticated) {
      return UniversalTopBarWrapper(
        allProducts: productos,
        expandedHeight: 0,
        appBarColor: const Color(0xFF323232),
        flexibleSpace: const SizedBox.shrink(),
        searchController: _searchController,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber_rounded,
                    size: 60, color: Colors.orange),
                const SizedBox(height: 16),
                const Text(
                  'No has iniciado sesión',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Debes iniciar sesión o registrarte para ver tu perfil y pedidos.',
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.login),
                  label: const Text('Ir a Iniciar Sesión'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => context.go('/login'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final profile = authVM.profile;

    return UniversalTopBarWrapper(
      allProducts: productos,
      expandedHeight: 0,
      appBarColor: const Color(0xFF323232),
      flexibleSpace: const SizedBox.shrink(),
      searchController: _searchController,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWideScreen = constraints.maxWidth >= 850;

                final perfilCard = Container(
                  width: isWideScreen
                      ? constraints.maxWidth * 0.32
                      : double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextButton.icon(
                        onPressed: () => context.go('/'),
                        icon: const Icon(Icons.home, color: Colors.orange),
                        label: const Text(
                          'Volver al inicio',
                          style: TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Perfil del Cliente',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildInfoRow(
                        Icons.person,
                        'Nombre',
                        profile?.nombre ?? authVM.displayName,
                      ),
                      _buildInfoRow(
                        Icons.email,
                        'Correo',
                        profile?.correo ?? authVM.email,
                      ),
                      _buildInfoRow(
                        Icons.badge_outlined,
                        'Rol',
                        profile?.isAdmin == true ? 'Administrador' : 'Cliente',
                      ),
                      _buildInfoRow(
                        Icons.credit_card,
                        'DUI',
                        _ocultarDui(profile?.dui ?? ''),
                      ),
                      _buildInfoRow(
                        Icons.location_on,
                        'Dirección',
                        profile?.direccion ?? 'No registrada',
                      ),
                      _buildInfoRow(
                        Icons.phone,
                        'Teléfono',
                        profile?.telefono ?? 'No disponible',
                      ),
                      _buildInfoRow(
                        Icons.calendar_month,
                        'Fecha de Registro',
                        _formatearFecha(profile?.createdAt),
                      ),
                      if (authVM.isAdmin) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => context.go('/admin'),
                            icon: const Icon(Icons.admin_panel_settings),
                            label: const Text('Abrir Panel Admin'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrange,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );

                final pedidosCard = Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Historial de Solicitudes y Pedidos',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      SizedBox(height: 20),
                      HistorialPedidos(),
                    ],
                  ),
                );

                if (isWideScreen) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      perfilCard,
                      const SizedBox(width: 16),
                      Expanded(child: pedidosCard),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.initialTab == 'pedidos') ...[
                      pedidosCard,
                      const SizedBox(height: 16),
                      perfilCard,
                    ] else ...[
                      perfilCard,
                      const SizedBox(height: 16),
                      pedidosCard,
                    ],
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          const AppFooter(),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.orange, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF666666),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF222222),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _ocultarDui(String dui) {
    if (dui.isEmpty) return 'No registrado';
    return dui.length >= 6 ? '*****${dui.substring(dui.length - 4)}' : dui;
  }

  String _formatearFecha(DateTime? fecha) {
    if (fecha == null) return 'No disponible';
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }
}
