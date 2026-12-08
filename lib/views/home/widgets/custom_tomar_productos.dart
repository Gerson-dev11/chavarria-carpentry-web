import 'package:final_project/data/models/productos.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/favoritos.dart';
import 'package:final_project/views/home/widgets/custom_showdialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ProductCard extends StatefulWidget {
  final Producto producto;

  const ProductCard({super.key, required this.producto});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isAdding = false;

  Future<void> _toggleFavorite() async {
    final authVM = context.read<AuthViewModel>();
    if (!authVM.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes iniciar sesión para agregar a favoritos.'),
        ),
      );
      return;
    }

    try {
      await context
          .read<FavoritosViewModel>()
          .toggleFavorite(widget.producto.idProducto);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar favoritos.')),
      );
    }
  }

  Future<void> _addToCart() async {
    final authVM = context.read<AuthViewModel>();
    if (!authVM.isAuthenticated) {
      showFeedbackDialog(
        context: context,
        title: 'Acceso requerido',
        message: 'Por favor inicia sesión para continuar.',
        isSuccess: false,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.go('/login');
            },
            child: const Text('Iniciar sesión'),
          ),
        ],
      );
      return;
    }

    setState(() => _isAdding = true);
    final result = await context
        .read<CartViewModel>()
        .agregarProductoDirectoOptimizado(producto: widget.producto);
    if (!mounted) return;
    setState(() => _isAdding = false);

    String title;
    String message;
    bool isSuccess;

    switch (result) {
      case AgregadoResultado.yaExiste:
        title = 'Ya agregado';
        message = 'Este producto ya se encuentra en tu carrito.';
        isSuccess = false;
        break;
      case AgregadoResultado.sinStock:
        title = 'Sin stock';
        message = 'Este producto está agotado actualmente.';
        isSuccess = false;
        break;
      case AgregadoResultado.agregadoNuevo:
        title = 'Producto agregado';
        message = 'El producto se ha añadido a tu carrito correctamente.';
        isSuccess = true;
        break;
      default:
        title = 'Error';
        message = 'No se pudo agregar el producto. Intenta de nuevo.';
        isSuccess = false;
    }

    showFeedbackDialog(
      context: context,
      title: title,
      message: message,
      isSuccess: isSuccess,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;
    final isFavorite = context.select<FavoritosViewModel, bool>(
      (vm) => vm.isFavorite(p.idProducto),
    );
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isAgotado = !p.estaDisponible;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (p.porcentajeDescuento > 0 && p.stock > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.deepOrange,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '-${p.porcentajeDescuento}% OFF',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey,
                  ),
                  onPressed: _toggleFavorite,
                ),
              ],
            ),
          ),
          Flexible(
            child: InkWell(
              onTap: () =>
                  context.push('/producto/${p.idProducto}', extra: p),
              child: Center(
                child: Container(
                  width: isMobile ? double.infinity : 160,
                  height: isMobile ? 200 : 160,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.amberAccent,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Image.network(
                      p.urlImagen ?? '',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image_not_supported, size: 60),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.nombreCategoria ?? 'Sin categoría',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  p.nombre,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '\$${p.precioFinal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (p.porcentajeDescuento > 0 && p.precio != null)
                          Text(
                            '\$${p.precio!.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                    if (p.tieneEnvio)
                      const Icon(
                        Icons.local_shipping,
                        size: 20,
                        color: Colors.green,
                      ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isAgotado || _isAdding
                    ? Colors.grey
                    : const Color.fromARGB(255, 255, 152, 34),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
              ),
              onPressed: (isAgotado || _isAdding) ? null : _addToCart,
              child: Text(
                isAgotado
                    ? 'Agotado'
                    : _isAdding
                        ? 'Agregando...'
                        : 'Agregar al carrito',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
