import 'package:final_project/data/models/carrito.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/views/home/widgets/custom_appbar_universal.dart';
import 'package:final_project/views/home/widgets/custom_footer.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final productos = context.watch<ProductViewModel>().todosLosProductos;

    return UniversalTopBarWrapper(
      allProducts: productos,
      expandedHeight: 20,
      appBarColor: const Color(0xFF333333),
      flexibleSpace: const SizedBox.shrink(),
      child: Consumer<CartViewModel>(
        builder: (context, cartViewModel, _) {
          final cartItems = cartViewModel.items;
          final isWide = MediaQuery.of(context).size.width > 700;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TextButton.icon(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.arrow_back, color: Colors.orange),
                  label: const Text(
                    'Regresar',
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (cartViewModel.isLoading)
                const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (isWide)
                _buildWideLayout(context, cartItems, cartViewModel)
              else
                _buildMobileLayout(context, cartItems, cartViewModel),
              const SizedBox(height: 24),
              const AppFooter(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWideLayout(
    BuildContext context,
    List<CartItem> cartItems,
    CartViewModel cartViewModel,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: cartItems.isEmpty
                ? _emptyCartMessage(context)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: cartItems
                        .map((item) =>
                            _buildCartItem(context, item, cartViewModel))
                        .toList(),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 1,
            child: _buildResumen(context, cartViewModel),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    List<CartItem> cartItems,
    CartViewModel cartViewModel,
  ) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          if (cartItems.isEmpty)
            _emptyCartMessage(context)
          else
            ...cartItems
                .map((item) => _buildCartItem(context, item, cartViewModel)),
          const SizedBox(height: 24),
          _buildResumen(context, cartViewModel),
        ],
      ),
    );
  }

  Widget _emptyCartMessage(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.shopping_cart_outlined,
              size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('Tu carrito está vacío.'),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => context.go('/catalogo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Explorar catálogo'),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(
    BuildContext context,
    CartItem item,
    CartViewModel cartViewModel,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              item.imagenUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported, size: 40),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nombre,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Precio: \$${item.precio.toStringAsFixed(2)}'),
                Text('Subtotal: \$${item.total.toStringAsFixed(2)}'),
                if (item.stock < 5)
                  Text(
                    '¡Solo ${item.stock} disponibles!',
                    style:
                        const TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildCantidadButton(
                      icon: Icons.remove,
                      onPressed: () async {
                        if (item.cantidad <= 1) {
                          final confirmar = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('¿Eliminar producto?'),
                              content: const Text(
                                '¿Deseas eliminar este producto del carrito?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(false),
                                  child: const Text('Cancelar'),
                                ),
                                ElevatedButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(true),
                                  child: const Text('Eliminar'),
                                ),
                              ],
                            ),
                          );
                          if (confirmar == true) {
                            await cartViewModel.eliminarItemDeCarrito(item.id);
                          }
                        } else {
                          await cartViewModel
                              .decrementarCantidadItem(item.productoId);
                        }
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${item.cantidad}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    _buildCantidadButton(
                      icon: Icons.add,
                      onPressed: item.cantidad < item.stock
                          ? () => cartViewModel
                              .incrementarCantidadItem(item.productoId)
                          : null,
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () =>
                          cartViewModel.eliminarItemDeCarrito(item.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCantidadButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color:
            onPressed != null ? Colors.orange.shade100 : Colors.grey.shade300,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.orange[800]),
        onPressed: onPressed,
        splashRadius: 20,
      ),
    );
  }

  Widget _buildResumen(BuildContext context, CartViewModel cartViewModel) {
    final total = cartViewModel.total;
    final cantidad = cartViewModel.cantidad;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long_rounded, color: Colors.orange),
              SizedBox(width: 8),
              Text(
                'Resumen de cotización',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Cantidad total:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '$cantidad',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total estimado:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const Text(
            'El envío y armado se coordinan al confirmar tu solicitud de pedido.',
            style: TextStyle(fontSize: 13),
          ),
          const Divider(),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: cartViewModel.items.isEmpty
                  ? null
                  : () => context.go('/cotizar'),
              icon: const Icon(Icons.assignment_turned_in, color: Colors.white),
              label: const Text(
                'Solicitar pedido / cotización',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange[700],
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
