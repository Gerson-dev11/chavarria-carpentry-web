import 'package:final_project/data/models/productos.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/favoritos.dart';
import 'package:final_project/views/home/widgets/custom_appbar_home.dart';
import 'package:final_project/views/home/widgets/custom_footer.dart';
import 'package:final_project/views/home/widgets/custom_showdialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class Productos extends StatefulWidget {
  final String? initialQuery;
  final String? initialCategory;

  const Productos({
    super.key,
    this.initialQuery,
    this.initialCategory,
  });

  @override
  State<Productos> createState() => _ProductosState();
}

class _ProductosState extends State<Productos> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _searchKey = GlobalKey();

  String _searchQuery = '';
  String? _categoriaSeleccionada;
  String? _ordenPrecio;
  bool _soloOfertas = false;

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialQuery?.trim() ?? '';
    _searchController.text = _searchQuery;
    _categoriaSeleccionada = widget.initialCategory;
  }

  @override
  void didUpdateWidget(covariant Productos oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery ||
        widget.initialCategory != oldWidget.initialCategory) {
      setState(() {
        _searchQuery = widget.initialQuery?.trim() ?? '';
        _searchController.text = _searchQuery;
        _categoriaSeleccionada = widget.initialCategory;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    final categoriasDisponibles = <String>[
      'Todos',
      ...vm.obtenerCategorias(),
    ];

    if (_categoriaSeleccionada != null &&
        !categoriasDisponibles.contains(_categoriaSeleccionada)) {
      categoriasDisponibles.add(_categoriaSeleccionada!);
    }

    final productos = vm.filtrarEnMemoria(
      query: _searchQuery,
      categoria: _categoriaSeleccionada,
      ordenPrecio: _ordenPrecio,
      soloOfertas: _soloOfertas,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      drawer: UniversalTopBar.buildDrawer(context),
      endDrawer: UniversalTopBar.buildCartDrawer(context),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: UniversalTopBar(
          useSliver: false,
          appBarColor: const Color(0xFF333333),
          allProducts: vm.todosLosProductos,
          searchController: _searchController,
          searchResults: productos,
          searchKey: _searchKey,
          onSearchChanged: (text) => setState(() => _searchQuery = text),
          onSearchSubmitted: (text) => setState(() => _searchQuery = text),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(child: _buildFiltros(categoriasDisponibles)),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          if (vm.isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (productos.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('No hay productos disponibles.')),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      CatalogProductCard(producto: productos[index]),
                  childCount: productos.length,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 2 : 4,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: isMobile ? 0.65 : 0.78,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
          const SliverToBoxAdapter(child: AppFooter()),
        ],
      ),
    );
  }

  Widget _buildFiltros(List<String> categorias) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Colors.white,
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.home, size: 20),
            label: const Text('Volver a inicio'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.orange.shade700,
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          DropdownButton<String>(
            value: _categoriaSeleccionada ?? 'Todos',
            onChanged: (value) {
              setState(() {
                _categoriaSeleccionada =
                    (value == null || value == 'Todos') ? null : value;
              });
            },
            items: categorias
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
          ),
          DropdownButton<String>(
            hint: const Text('Ordenar por'),
            value: _ordenPrecio,
            onChanged: (value) => setState(() => _ordenPrecio = value),
            items: const [
              DropdownMenuItem(
                value: 'asc',
                child: Text('Precio: Menor a mayor'),
              ),
              DropdownMenuItem(
                value: 'desc',
                child: Text('Precio: Mayor a menor'),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Solo ofertas'),
            selected: _soloOfertas,
            selectedColor: Colors.orange.shade100,
            onSelected: (selected) => setState(() => _soloOfertas = selected),
          ),
          if (_searchQuery.isNotEmpty ||
              _categoriaSeleccionada != null ||
              _ordenPrecio != null ||
              _soloOfertas)
            TextButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _categoriaSeleccionada = null;
                  _ordenPrecio = null;
                  _soloOfertas = false;
                });
              },
              icon: const Icon(Icons.clear, size: 18),
              label: const Text('Limpiar filtros'),
            ),
        ],
      ),
    );
  }
}

class CatalogProductCard extends StatefulWidget {
  final Producto producto;

  const CatalogProductCard({super.key, required this.producto});

  @override
  State<CatalogProductCard> createState() => _CatalogProductCardState();
}

class _CatalogProductCardState extends State<CatalogProductCard> {
  bool _isAdding = false;

  Future<void> _onToggleFavorite() async {
    final authVM = context.read<AuthViewModel>();
    if (!authVM.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes iniciar sesión para gestionar favoritos.'),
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
        const SnackBar(content: Text('Error al actualizar favoritos.')),
      );
    }
  }

  Future<void> _onAddToCart() async {
    final authVM = context.read<AuthViewModel>();
    if (!authVM.isAuthenticated) {
      showFeedbackDialog(
        context: context,
        title: 'Sesión requerida',
        message: 'Por favor, inicia sesión para agregar productos al carrito.',
        isSuccess: false,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/login');
            },
            child: const Text('Iniciar sesión'),
          ),
        ],
      );
      return;
    }

    setState(() => _isAdding = true);
    final resultado = await context
        .read<CartViewModel>()
        .agregarProductoDirectoOptimizado(producto: widget.producto);
    if (!mounted) return;
    setState(() => _isAdding = false);

    String mensaje;
    bool isSuccess = false;

    switch (resultado) {
      case AgregadoResultado.agregadoNuevo:
        mensaje = 'Producto agregado correctamente al carrito.';
        isSuccess = true;
        break;
      case AgregadoResultado.yaExiste:
        mensaje = 'Este producto ya está en el carrito.';
        break;
      case AgregadoResultado.sinStock:
        mensaje = 'No hay suficiente stock disponible.';
        break;
      default:
        mensaje = 'Ocurrió un error inesperado.';
    }

    showFeedbackDialog(
      context: context,
      title: isSuccess ? 'Agregado' : 'Aviso',
      message: mensaje,
      isSuccess: isSuccess,
    );
  }

  @override
  Widget build(BuildContext context) {
    final producto = widget.producto;
    final tieneDescuento = producto.porcentajeDescuento > 0;
    final precioOriginal = producto.precio ?? 0.0;
    final precioConDescuento = producto.precioFinal;
    final isAgotado = !producto.estaDisponible;
    final isFavorite = context.select<FavoritosViewModel, bool>(
      (vm) => vm.isFavorite(producto.idProducto),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 8, top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (tieneDescuento)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '-${producto.porcentajeDescuento}% OFF',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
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
                  onPressed: _onToggleFavorite,
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: GestureDetector(
              onTap: () => context.push(
                '/producto/${producto.idProducto}',
                extra: producto,
              ),
              child: Hero(
                tag: 'producto_${producto.idProducto}',
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.network(
                    producto.urlImagen ?? '',
                    fit: BoxFit.contain,
                    width: double.infinity,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.broken_image, size: 60),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (producto.nombreCategoria != null)
                    Text(
                      producto.nombreCategoria!,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    producto.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isAgotado ? Colors.grey : Colors.black,
                      decoration: isAgotado
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            '\$${precioConDescuento.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color:
                                  isAgotado ? Colors.grey : Colors.green[700],
                            ),
                          ),
                          if (tieneDescuento)
                            Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: Text(
                                '\$${precioOriginal.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (producto.tieneEnvio)
                        const Icon(
                          Icons.local_shipping,
                          size: 18,
                          color: Colors.green,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (isAgotado || _isAdding) ? null : _onAddToCart,
                icon: _isAdding
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.add_shopping_cart),
                label: Text(
                  isAgotado
                      ? 'Agotado'
                      : _isAdding
                          ? 'Procesando...'
                          : 'Agregar',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isAgotado || _isAdding ? Colors.grey : Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
