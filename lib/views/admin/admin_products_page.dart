import 'dart:typed_data';
import 'package:final_project/data/models/categoria.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/views/home/widgets/custom_appbar_home.dart';
import 'package:final_project/views/home/widgets/custom_showdialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openProductForm({Producto? existing}) async {
    final productVM = context.read<ProductViewModel>();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AdminProductFormDialog(
        existing: existing,
        categorias: productVM.categorias,
        onSave: (producto, imageBytes, fileName) async {
          String? imageUrl = producto.urlImagen;
          if (imageBytes != null && fileName != null) {
            imageUrl = await productVM.uploadProductImage(
              bytes: imageBytes,
              fileName: fileName,
            );
          }

          final finalProducto = Producto(
            idProducto: producto.idProducto,
            nombre: producto.nombre,
            descripcion: producto.descripcion,
            idCategoria: producto.idCategoria,
            nombreCategoria: producto.nombreCategoria,
            precio: producto.precio,
            dimensiones: producto.dimensiones,
            material: producto.material,
            peso: producto.peso,
            porcentajeDescuento: producto.porcentajeDescuento,
            stock: producto.stock,
            disponible: producto.disponible,
            tieneEnvio: producto.tieneEnvio,
            urlImagen: imageUrl,
            codigoBarras: producto.codigoBarras,
          );

          if (existing == null) {
            await productVM.createProduct(finalProducto);
          } else {
            await productVM.updateProduct(finalProducto);
          }
        },
      ),
    );
  }

  Future<void> _confirmDelete(Producto producto) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Seguro que deseas eliminar "${producto.nombre}"? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await context.read<ProductViewModel>().deleteProduct(producto.idProducto);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto eliminado correctamente.')),
      );
    } catch (e) {
      if (!mounted) return;
      showFeedbackDialog(
        context: context,
        title: 'Error al eliminar',
        message: '$e',
        isSuccess: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final productVM = context.watch<ProductViewModel>();

    if (!authVM.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!authVM.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Acceso denegado')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 64, color: Colors.red),
              const SizedBox(height: 12),
              const Text(
                'Solo los administradores pueden acceder a este módulo.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Volver al inicio'),
              ),
            ],
          ),
        ),
      );
    }

    final productosFiltrados = productVM.filtrarEnMemoria(query: _searchQuery);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      drawer: UniversalTopBar.buildDrawer(context),
      endDrawer: UniversalTopBar.buildCartDrawer(context),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: UniversalTopBar(
          useSliver: false,
          appBarColor: const Color(0xFF333333),
          allProducts: productVM.todosLosProductos,
          searchController: _searchController,
          onSearchChanged: (value) => setState(() => _searchQuery = value),
          onSearchSubmitted: (value) => setState(() => _searchQuery = value),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openProductForm(),
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () => context.go('/'),
                      icon: const Icon(Icons.home, color: Colors.orange),
                      label: const Text('Inicio'),
                    ),
                    const Text(
                      'Administración de Productos',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      tooltip: 'Recargar catálogo',
                      icon: const Icon(Icons.refresh),
                      onPressed: () => productVM.loadProducts(force: true),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: productVM.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : productosFiltrados.isEmpty
                          ? const Center(
                              child: Text('No hay productos registrados.'),
                            )
                          : ListView.separated(
                              itemCount: productosFiltrados.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final p = productosFiltrados[index];
                                return Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(12),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: (p.urlImagen ?? '').isNotEmpty
                                          ? Image.network(
                                              p.urlImagen!,
                                              width: 64,
                                              height: 64,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  const Icon(
                                                Icons.image_not_supported,
                                                size: 40,
                                              ),
                                            )
                                          : const Icon(Icons.chair_alt,
                                              size: 44),
                                    ),
                                    title: Text(
                                      p.nombre,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Wrap(
                                      spacing: 10,
                                      runSpacing: 4,
                                      children: [
                                        Text(
                                          'Categoría: ${p.nombreCategoria ?? 'Sin categoría'}',
                                        ),
                                        Text(
                                          'Precio: \$${(p.precio ?? 0).toStringAsFixed(2)}',
                                        ),
                                        Text('Stock: ${p.stock}'),
                                        Text(
                                          p.disponible
                                              ? 'Disponible'
                                              : 'No disponible',
                                          style: TextStyle(
                                            color: p.disponible
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Editar',
                                          icon: const Icon(Icons.edit,
                                              color: Colors.blue),
                                          onPressed: () =>
                                              _openProductForm(existing: p),
                                        ),
                                        IconButton(
                                          tooltip: 'Eliminar',
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red),
                                          onPressed: () => _confirmDelete(p),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminProductFormDialog extends StatefulWidget {
  final Producto? existing;
  final List<Categoria> categorias;
  final Future<void> Function(
    Producto producto,
    Uint8List? imageBytes,
    String? fileName,
  ) onSave;

  const _AdminProductFormDialog({
    required this.existing,
    required this.categorias,
    required this.onSave,
  });

  @override
  State<_AdminProductFormDialog> createState() =>
      _AdminProductFormDialogState();
}

class _AdminProductFormDialogState extends State<_AdminProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreController;
  late final TextEditingController _descripcionController;
  late final TextEditingController _precioController;
  late final TextEditingController _dimensionesController;
  late final TextEditingController _materialController;
  late final TextEditingController _pesoController;
  late final TextEditingController _descuentoController;
  late final TextEditingController _stockController;
  late final TextEditingController _imagenUrlController;
  late final TextEditingController _codigoBarrasController;

  int? _selectedCategoriaId;
  bool _disponible = true;
  bool _tieneEnvio = true;
  bool _saving = false;
  Uint8List? _pickedBytes;
  String? _pickedFileName;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _nombreController = TextEditingController(text: p?.nombre ?? '');
    _descripcionController = TextEditingController(text: p?.descripcion ?? '');
    _precioController = TextEditingController(
      text: p?.precio != null ? p!.precio!.toStringAsFixed(2) : '',
    );
    _dimensionesController = TextEditingController(text: p?.dimensiones ?? '');
    _materialController = TextEditingController(text: p?.material ?? '');
    _pesoController = TextEditingController(
      text: p?.peso != null ? p!.peso.toString() : '',
    );
    _descuentoController = TextEditingController(
      text: (p?.porcentajeDescuento ?? 0).toString(),
    );
    _stockController = TextEditingController(text: (p?.stock ?? 1).toString());
    _imagenUrlController = TextEditingController(text: p?.urlImagen ?? '');
    _codigoBarrasController =
        TextEditingController(text: p?.codigoBarras ?? '');
    _selectedCategoriaId = p?.idCategoria ??
        (widget.categorias.isNotEmpty
            ? widget.categorias.first.idCategoria
            : null);
    _disponible = p?.disponible ?? true;
    _tieneEnvio = p?.tieneEnvio ?? true;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _dimensionesController.dispose();
    _materialController.dispose();
    _pesoController.dispose();
    _descuentoController.dispose();
    _stockController.dispose();
    _imagenUrlController.dispose();
    _codigoBarrasController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1400,
      imageQuality: 85,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pickedBytes = bytes;
      _pickedFileName = picked.name;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final categoriaMatch = widget.categorias
          .where((c) => c.idCategoria == _selectedCategoriaId)
          .firstOrNull;

      final producto = Producto(
        idProducto: widget.existing?.idProducto ?? 0,
        nombre: _nombreController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        idCategoria: _selectedCategoriaId,
        nombreCategoria: categoriaMatch?.nombre,
        precio: double.parse(_precioController.text.trim()),
        dimensiones: _dimensionesController.text.trim(),
        material: _materialController.text.trim(),
        peso: double.tryParse(_pesoController.text.trim()),
        porcentajeDescuento:
            int.tryParse(_descuentoController.text.trim()) ?? 0,
        stock: int.parse(_stockController.text.trim()),
        disponible: _disponible,
        tieneEnvio: _tieneEnvio,
        urlImagen: _imagenUrlController.text.trim().isEmpty
            ? null
            : _imagenUrlController.text.trim(),
        codigoBarras: _codigoBarrasController.text.trim().isEmpty
            ? null
            : _codigoBarrasController.text.trim(),
      );

      await widget.onSave(producto, _pickedBytes, _pickedFileName);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existing == null
                ? 'Producto creado correctamente.'
                : 'Producto actualizado correctamente.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showFeedbackDialog(
        context: context,
        title: 'Error al guardar',
        message: '$e',
        isSuccess: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Nuevo Producto' : 'Editar Producto',
      ),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del mueble',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nombre obligatorio'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descripcionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _selectedCategoriaId,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.categorias
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.idCategoria,
                          child: Text(c.nombre),
                        ),
                      )
                      .toList(),
                  onChanged: (val) =>
                      setState(() => _selectedCategoriaId = val),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _precioController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Precio (\$)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final parsed = double.tryParse(v?.trim() ?? '');
                          if (parsed == null || parsed < 0) {
                            return 'Precio inválido';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stock',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final parsed = int.tryParse(v?.trim() ?? '');
                          if (parsed == null || parsed < 0) {
                            return 'Stock inválido';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dimensionesController,
                        decoration: const InputDecoration(
                          labelText: 'Dimensiones (ej. 180x80x75 cm)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _materialController,
                        decoration: const InputDecoration(
                          labelText: 'Material (ej. Cedro, Pino)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _descuentoController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Descuento (%)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _pesoController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Peso (kg)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _codigoBarrasController,
                  decoration: const InputDecoration(
                    labelText: 'Código / SKU (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _imagenUrlController,
                  decoration: const InputDecoration(
                    labelText: 'URL de imagen (o sube una abajo)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _saving ? null : _pickImage,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Subir imagen a Supabase Storage'),
                    ),
                    const SizedBox(width: 12),
                    if (_pickedFileName != null)
                      Expanded(
                        child: Text(
                          _pickedFileName!,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
                if (_pickedBytes != null) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      _pickedBytes!,
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                SwitchListTile(
                  value: _disponible,
                  onChanged: (v) => setState(() => _disponible = v),
                  title: const Text('Disponible en catálogo'),
                  contentPadding: EdgeInsets.zero,
                ),
                SwitchListTile(
                  value: _tieneEnvio,
                  onChanged: (v) => setState(() => _tieneEnvio = v),
                  title: const Text('Envío disponible'),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange[700],
            foregroundColor: Colors.white,
          ),
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Guardar'),
        ),
      ],
    );
  }
}
