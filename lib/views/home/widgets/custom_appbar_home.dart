import 'package:final_project/data/models/productos.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

const Color naranja = Color(0xFFF57C00);
const Color marronOscuro = Color(0xFF6D4C41);

class UniversalTopBar extends StatefulWidget {
  final bool useSliver;
  final Color appBarColor;
  final double expandedHeight;
  final Widget? flexibleSpace;
  final List<Producto> allProducts;
  final TextEditingController? searchController;
  final void Function(String)? onSearchChanged;
  final void Function(String)? onSearchSubmitted;
  final List<Producto>? searchResults;
  final GlobalKey? searchKey;

  const UniversalTopBar({
    super.key,
    this.useSliver = false,
    this.appBarColor = const Color(0xFF333333),
    this.expandedHeight = 0,
    this.flexibleSpace,
    required this.allProducts,
    this.searchController,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.searchResults,
    this.searchKey,
  });

  static Widget buildDrawer(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final isAutenticado = authVM.isAuthenticated;

    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(isAutenticado ? authVM.displayName : 'Invitado'),
              accountEmail: Text(authVM.email),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: marronOscuro,
                child: Icon(Icons.business, color: Colors.white, size: 42),
              ),
              decoration: const BoxDecoration(color: marronOscuro),
            ),
            ListTile(
              title: const Text('Inicio'),
              leading: const Icon(Icons.home, color: marronOscuro),
              onTap: () {
                Navigator.pop(context);
                context.go('/');
              },
            ),
            ListTile(
              title: const Text('Catálogo'),
              leading: const Icon(Icons.view_list, color: marronOscuro),
              onTap: () {
                Navigator.pop(context);
                context.go('/catalogo');
              },
            ),
            if (isAutenticado) ...[
              ListTile(
                title: const Text('Mi Perfil'),
                leading: const Icon(Icons.person, color: marronOscuro),
                onTap: () {
                  Navigator.pop(context);
                  context.go('/perfil');
                },
              ),
              ListTile(
                title: const Text('Mis Pedidos'),
                leading: const Icon(Icons.receipt_long, color: marronOscuro),
                onTap: () {
                  Navigator.pop(context);
                  context.go('/pedidos');
                },
              ),
              ListTile(
                title: const Text('Favoritos'),
                leading: const Icon(Icons.favorite, color: Colors.redAccent),
                onTap: () {
                  Navigator.pop(context);
                  context.go('/favoritos');
                },
              ),
              if (authVM.isAdmin)
                ListTile(
                  title: const Text('Panel Admin'),
                  leading: const Icon(
                    Icons.admin_panel_settings,
                    color: Colors.deepOrange,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/admin');
                  },
                ),
            ],
            ListTile(
              title: const Text('Soporte'),
              leading: const Icon(Icons.support_agent, color: marronOscuro),
              onTap: () {
                Navigator.pop(context);
                context.go('/soporte');
              },
            ),
            const Divider(),
            ListTile(
              title: Text(isAutenticado ? 'Cerrar sesión' : 'Iniciar sesión'),
              leading: Icon(
                isAutenticado ? Icons.exit_to_app : Icons.login,
                color: isAutenticado ? Colors.redAccent : Colors.green,
              ),
              onTap: () {
                Navigator.pop(context);
                if (!isAutenticado) {
                  context.go('/login');
                  return;
                }
                showDialog(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('¿Cerrar sesión?'),
                    content:
                        const Text('¿Estás seguro que deseas cerrar sesión?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Cancelar'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          Navigator.pop(dialogContext);
                          await context.read<AuthViewModel>().logout();
                          if (context.mounted) {
                            context.go('/login');
                          }
                        },
                        child: const Text('Cerrar sesión'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildCartDrawer(BuildContext context) {
    return Drawer(
      child: Consumer<CartViewModel>(
        builder: (context, cartViewModel, _) {
          final cartItems =
              cartViewModel.items.where((item) => item.stock > 0).toList();

          return Column(
            children: [
              const UserAccountsDrawerHeader(
                accountName: Text('Tu Carrito'),
                accountEmail: Text('Resumen de cotización'),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.shopping_cart,
                    color: Colors.orange,
                    size: 42,
                  ),
                ),
                decoration: BoxDecoration(color: Colors.orange),
              ),
              Expanded(
                child: cartViewModel.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : cartItems.isEmpty
                        ? const Center(
                            child: Text('No tienes productos agregados aún.'),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: cartItems.length,
                            itemBuilder: (context, index) {
                              final item = cartItems[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 3,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: item.imagenUrl.isNotEmpty
                                            ? Image.network(
                                                item.imagenUrl,
                                                width: 60,
                                                height: 60,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    const Icon(Icons
                                                        .image_not_supported),
                                              )
                                            : const Icon(Icons.image, size: 60),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.nombre,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Cantidad: ${item.cantidad}',
                                              style:
                                                  const TextStyle(fontSize: 13),
                                            ),
                                            Text(
                                              'Subtotal: \$${item.total.toStringAsFixed(2)}',
                                              style:
                                                  const TextStyle(fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        onPressed: () => cartViewModel
                                            .eliminarItemDeCarrito(item.id),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.attach_money, color: Colors.green),
                        const SizedBox(width: 8),
                        Text(
                          'Total: \$${cartViewModel.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (cartItems.isNotEmpty)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.shopping_bag_outlined),
                        label: const Text('Ir al carrito'),
                        onPressed: () {
                          Navigator.pop(context);
                          context.go('/carrito');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      )
                    else
                      OutlinedButton.icon(
                        icon: const Icon(Icons.store),
                        label: const Text('Explorar catálogo'),
                        onPressed: () {
                          Navigator.pop(context);
                          context.go('/catalogo');
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          side: const BorderSide(color: Colors.orange),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  State<UniversalTopBar> createState() => _UniversalTopBarState();
}

class _UniversalTopBarState extends State<UniversalTopBar> {
  bool showSearchField = false;

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = MediaQuery.of(context).size.width < 600;
    final authVM = context.watch<AuthViewModel>();

    final titleRow = isSmallScreen
        ? (showSearchField
            ? _buildMobileSearch()
            : InkWell(
                onTap: () => context.go('/'),
                child: const Text(
                  'Chavarría',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ))
        : _buildDesktopSearch();

    final actions = isSmallScreen
        ? [
            IconButton(
              icon: Icon(
                showSearchField ? Icons.close : Icons.search,
                color: Colors.white,
              ),
              onPressed: () =>
                  setState(() => showSearchField = !showSearchField),
            ),
            Builder(
              builder: (scaffoldContext) => PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (value) {
                  if (value == 'carrito') {
                    Scaffold.of(scaffoldContext).openEndDrawer();
                  } else {
                    context.go(value);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'carrito', child: Text('Carrito')),
                  const PopupMenuItem(
                      value: '/favoritos', child: Text('Favoritos')),
                  const PopupMenuItem(value: '/perfil', child: Text('Perfil')),
                  if (authVM.isAdmin)
                    const PopupMenuItem(
                        value: '/admin', child: Text('Panel Admin')),
                ],
              ),
            ),
          ]
        : [
            if (authVM.isAdmin)
              TextButton.icon(
                onPressed: () => context.go('/admin'),
                icon: const Icon(Icons.admin_panel_settings,
                    color: Colors.orangeAccent, size: 20),
                label: const Text(
                  'Admin',
                  style: TextStyle(
                      color: Colors.orangeAccent, fontWeight: FontWeight.bold),
                ),
              ),
            IconButton(
              icon: const Icon(Icons.favorite_border, color: Colors.white),
              tooltip: 'Ver favoritos',
              onPressed: () => context.go('/favoritos'),
            ),
            Consumer<CartViewModel>(
              builder: (context, cartVM, _) {
                final count = cartVM.cantidad;
                final showBadge = count > 0;

                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Builder(
                      builder: (scaffoldContext) => IconButton(
                        icon: const Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.white,
                        ),
                        tooltip: 'Carrito',
                        onPressed: () =>
                            Scaffold.of(scaffoldContext).openEndDrawer(),
                      ),
                    ),
                    if (showBadge)
                      Positioned(
                        top: 6,
                        right: 4,
                        child: IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Text(
                              count > 99 ? '99+' : '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.person_outline, color: Colors.white),
              tooltip: 'Mi perfil',
              onPressed: () => context.go('/perfil'),
            ),
          ];

    return widget.useSliver
        ? SliverAppBar(
            pinned: true,
            expandedHeight: widget.expandedHeight,
            backgroundColor: widget.appBarColor,
            flexibleSpace: widget.flexibleSpace,
            toolbarHeight: isSmallScreen ? 56 : 72,
            leading: Builder(
              builder: (scaffoldContext) => IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
              ),
            ),
            title: titleRow,
            actions: actions,
          )
        : AppBar(
            backgroundColor: widget.appBarColor,
            elevation: 2,
            toolbarHeight: isSmallScreen ? 56 : 72,
            title: titleRow,
            leading: Builder(
              builder: (scaffoldContext) => IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
              ),
            ),
            actions: actions,
          );
  }

  Widget _buildMobileSearch() {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        key: widget.searchKey,
        controller: widget.searchController,
        onChanged: widget.onSearchChanged,
        onSubmitted: widget.onSearchSubmitted,
        decoration: InputDecoration(
          hintText: 'Buscar muebles...',
          border: InputBorder.none,
          suffixIcon: (widget.searchController?.text.isNotEmpty ?? false)
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    widget.searchController?.clear();
                    widget.onSearchChanged?.call('');
                    FocusScope.of(context).unfocus();
                  },
                )
              : null,
        ),
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _buildDesktopSearch() {
    return Row(
      children: [
        InkWell(
          onTap: () => context.go('/'),
          child: const Text(
            'Carpintería Chavarría',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const Spacer(),
        Container(
          width: MediaQuery.of(context).size.width * 0.36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: widget.searchKey,
                  controller: widget.searchController,
                  onChanged: widget.onSearchChanged,
                  onSubmitted: widget.onSearchSubmitted,
                  decoration: const InputDecoration(
                    hintText: 'Busca aquí...',
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.search, size: 20, color: Colors.black54),
                onPressed: () {
                  final text = widget.searchController?.text.trim() ?? '';
                  if (text.isNotEmpty) {
                    widget.onSearchSubmitted?.call(text);
                  } else {
                    context.go('/catalogo');
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
