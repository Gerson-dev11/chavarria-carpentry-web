import 'package:final_project/data/models/productos.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/favoritos.dart';
import 'package:final_project/views/home/widgets/custom_appbar_universal.dart';
import 'package:final_project/views/home/widgets/custom_footer.dart';
import 'package:final_project/views/home/widgets/custom_showdialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ProductDetailPage extends StatefulWidget {
  final int productId;
  final Producto? initialProducto;

  const ProductDetailPage({
    super.key,
    required this.productId,
    this.initialProducto,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  Producto? _producto;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _producto = widget.initialProducto;
    if (_producto == null) {
      _loadProduct();
    }
  }

  Future<void> _loadProduct() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final fetched = await context
          .read<ProductViewModel>()
          .getProductById(widget.productId);
      if (!mounted) return;
      setState(() {
        _producto = fetched;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo cargar el producto: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final productos = context.watch<ProductViewModel>().todosLosProductos;
    final isWide = MediaQuery.of(context).size.width > 700;

    return UniversalTopBarWrapper(
      allProducts: productos,
      expandedHeight: 0,
      appBarColor: const Color.fromARGB(255, 51, 51, 51),
      flexibleSpace: const SizedBox.shrink(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/catalogo');
                }
              },
              icon: const Icon(Icons.arrow_back, color: Colors.deepOrange),
              label: const Text(
                'Regresar',
                style: TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null || _producto == null)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.inventory_2_outlined,
                          size: 64, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(_error ?? 'Producto no encontrado.'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context.go('/catalogo'),
                        child: const Text('Volver al catálogo'),
                      ),
                    ],
                  ),
                ),
              )
            else if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        _producto!.urlImagen ?? '',
                        height: 400,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.image_not_supported, size: 120),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(child: ProductDetailsCard(producto: _producto!)),
                ],
              )
            else
              Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _producto!.urlImagen ?? '',
                      height: 250,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image_not_supported, size: 96),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ProductDetailsCard(producto: _producto!),
                ],
              ),
            const SizedBox(height: 24),
            const AppFooter(),
          ],
        ),
      ),
    );
  }
}

class ProductDetailsCard extends StatefulWidget {
  final Producto producto;

  const ProductDetailsCard({super.key, required this.producto});

  @override
  State<ProductDetailsCard> createState() => _ProductDetailsCardState();
}

class _ProductDetailsCardState extends State<ProductDetailsCard> {
  int _cantidadSeleccionada = 1;
  bool _isProcessing = false;

  Future<void> _handleAddToCart(Producto producto) async {
    final authVM = context.read<AuthViewModel>();
    if (!authVM.isAuthenticated) {
      showFeedbackDialog(
        context: context,
        title: 'Iniciar sesión',
        message: 'Debes iniciar sesión para agregar productos al carrito.',
        isSuccess: false,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              context.go('/login');
            },
            icon: const Icon(Icons.login),
            label: const Text('Iniciar sesión'),
          ),
        ],
      );
      return;
    }

    setState(() => _isProcessing = true);
    final resultado =
        await context.read<CartViewModel>().agregarProductoDirectoOptimizado(
              producto: producto,
              cantidad: _cantidadSeleccionada,
            );
    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (resultado == AgregadoResultado.agregadoNuevo ||
        resultado == AgregadoResultado.yaExiste) {
      showFeedbackDialog(
        context: context,
        title: resultado == AgregadoResultado.agregadoNuevo
            ? 'Producto agregado'
            : 'Ya está en tu carrito',
        message: resultado == AgregadoResultado.agregadoNuevo
            ? 'Producto agregado correctamente al carrito.'
            : 'Este producto ya está en tu carrito.',
        isSuccess: resultado == AgregadoResultado.agregadoNuevo,
      );
    } else {
      showFeedbackDialog(
        context: context,
        title: 'Error',
        message: resultado == AgregadoResultado.sinStock
            ? 'No hay suficiente stock disponible.'
            : 'Ocurrió un error al intentar agregar el producto.',
        isSuccess: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final producto = widget.producto;
    final isFavorite = context.select<FavoritosViewModel, bool>(
      (vm) => vm.isFavorite(producto.idProducto),
    );
    final disponible = producto.estaDisponible;

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    producto.nombre,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey,
                    size: 28,
                  ),
                  onPressed: () async {
                    if (!context.read<AuthViewModel>().isAuthenticated) {
                      context.go('/login');
                      return;
                    }
                    await context
                        .read<FavoritosViewModel>()
                        .toggleFavorite(producto.idProducto);
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  '\$${producto.precioFinal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                if (producto.porcentajeDescuento > 0 && producto.precio != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      '\$${producto.precio!.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ),
              ],
            ),
            if (producto.porcentajeDescuento > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Chip(
                  label: Text(
                    'Descuento ${producto.porcentajeDescuento}%',
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.redAccent,
                ),
              ),
            const Divider(height: 30, thickness: 1),
            const Text(
              'Especificaciones',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildSpecItem('Stock', producto.stock.toString()),
            _buildSpecItem(
              'Disponibilidad',
              disponible ? 'Disponible' : 'Agotado',
            ),
            _buildSpecItem('Categoría', producto.nombreCategoria),
            _buildSpecItem('Material', producto.material),
            _buildSpecItem('Dimensiones', producto.dimensiones),
            if (producto.peso != null)
              _buildSpecItem('Peso', '${producto.peso} kg'),
            _buildSpecItem('Código de barras', producto.codigoBarras),
            _buildSpecItem(
              'Envío disponible',
              producto.tieneEnvio ? 'Sí' : 'No',
            ),
            const Divider(height: 30, thickness: 1),
            if (disponible) ...[
              Row(
                children: [
                  const Text(
                    'Cantidad:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: _cantidadSeleccionada > 1
                        ? () => setState(() => _cantidadSeleccionada--)
                        : null,
                  ),
                  Text(
                    '$_cantidadSeleccionada',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: _cantidadSeleccionada < producto.stock
                        ? () => setState(() => _cantidadSeleccionada++)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (!disponible || _isProcessing)
                    ? null
                    : () => _handleAddToCart(producto),
                icon: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.add_shopping_cart_rounded),
                label: Text(
                  _isProcessing
                      ? 'Procesando...'
                      : (!disponible
                          ? 'Producto agotado'
                          : 'Agregar $_cantidadSeleccionada al carrito'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: (!disponible || _isProcessing)
                      ? Colors.grey
                      : const Color(0xFFFF9800),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Descripción',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              producto.descripcion ?? 'Sin descripción disponible.',
              style: const TextStyle(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecItem(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
