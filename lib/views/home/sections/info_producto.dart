import 'package:final_project/core/routing/cart_panel_controller.dart';
import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/app_skeleton.dart';
import 'package:final_project/core/widgets/storefront_action_button.dart';
import 'package:final_project/core/widgets/storefront_footer.dart';
import 'package:final_project/core/widgets/storefront_icon_button.dart';
import 'package:final_project/core/widgets/storefront_product_tile.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/favoritos.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Página editorial de detalle de producto con galería ampliable,
/// selector de cantidad personalizado, favoritos y piezas relacionadas.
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
  int _cantidad = 1;
  bool _isAdding = false;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    _producto = widget.initialProducto;
    if (_producto == null) {
      _loadProduct();
    }
  }

  @override
  void didUpdateWidget(covariant ProductDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.productId != oldWidget.productId) {
      _cantidad = 1;
      _feedback = null;
      _producto = widget.initialProducto;
      if (_producto == null) {
        _loadProduct();
      }
    }
  }

  Future<void> _loadProduct() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final found =
          await context.read<ProductViewModel>().getProductById(widget.productId);
      if (!mounted) return;
      setState(() {
        _producto = found;
        _loading = false;
        if (found == null) _error = 'No encontramos la pieza solicitada.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo cargar la pieza: $e';
        _loading = false;
      });
    }
  }

  Future<void> _addToCart(Producto producto) async {
    if (_isAdding) return;
    setState(() => _isAdding = true);

    final result = await context
        .read<CartViewModel>()
        .agregarProductoDirectoOptimizado(
          producto: producto,
          cantidad: _cantidad,
        );

    if (!mounted) return;
    setState(() {
      _isAdding = false;
      _feedback = switch (result) {
        AgregadoResultado.agregadoNuevo => 'Agregado a tu cotización',
        AgregadoResultado.yaExiste => 'Esta pieza ya está en tu cotización',
        AgregadoResultado.sinStock => 'Sin unidades disponibles',
        _ => 'No se pudo agregar en este momento',
      };
    });

    if (result == AgregadoResultado.agregadoNuevo) {
      context.read<CartPanelController>().open();
    }
  }

  void _openLightbox(BuildContext context, String imageUrl, String title) {
    showDialog<void>(
      context: context,
      barrierColor: const Color.fromRGBO(24, 21, 18, 0.88),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 3.0,
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.chair_outlined,
                  size: 64,
                  color: AppColors.background,
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                color: AppColors.textPrimary.withValues(alpha: 0.7),
                child: StorefrontIconButton(
                  icon: Icons.close,
                  color: AppColors.background,
                  hoverColor: AppColors.surfaceSecondary,
                  tooltip: 'Cerrar vista ampliada',
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                color: AppColors.textPrimary.withValues(alpha: 0.72),
                child: Text(
                  title,
                  style: AppTypography.ui(
                    fontSize: 13,
                    color: AppColors.background,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);
    final productVM = context.watch<ProductViewModel>();

    final producto = _producto;
    final related = producto == null
        ? const <Producto>[]
        : _resolveRelated(productVM.todosLosProductos, producto);

    return ColoredBox(
      color: AppColors.background,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppMaxWidthContainer(
              padding: EdgeInsets.fromLTRB(
                AppBreakpoints.horizontalPadding(width),
                isMobile ? AppSpacing.lg : AppSpacing.xl,
                AppBreakpoints.horizontalPadding(width),
                isMobile ? AppSpacing.xxl : AppSpacing.xxxl,
              ),
              child: _loading
                  ? _buildSkeleton(isDesktop)
                  : producto == null
                      ? _buildNotFound()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ProductBreadcrumb(
                              category: producto.nombreCategoria,
                              productName: producto.nombre,
                            ),
                            SizedBox(
                              height: isMobile ? AppSpacing.lg : AppSpacing.xl,
                            ),
                            if (isDesktop)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 7,
                                    child: _buildGallery(context, producto),
                                  ),
                                  const SizedBox(width: 56),
                                  Expanded(
                                    flex: 5,
                                    child: _buildInfoPanel(context, producto),
                                  ),
                                ],
                              )
                            else
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildGallery(context, producto),
                                  const SizedBox(height: AppSpacing.xl),
                                  _buildInfoPanel(context, producto),
                                ],
                              ),
                            if (related.isNotEmpty) ...[
                              SizedBox(
                                height: isDesktop ? 88 : AppSpacing.xxl,
                              ),
                              const Divider(height: 1, color: AppColors.border),
                              SizedBox(
                                height: isDesktop ? AppSpacing.xxl : AppSpacing.xl,
                              ),
                              Text(
                                'Piezas relacionadas',
                                style: AppTypography.editorial(
                                  fontSize: isMobile ? 28 : 34,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              StorefrontProductGrid(
                                products: related,
                                maxDesktopColumns: 4,
                              ),
                            ],
                          ],
                        ),
            ),
            const StorefrontFooter(),
          ],
        ),
      ),
    );
  }

  List<Producto> _resolveRelated(List<Producto> all, Producto current) {
    final sameCategory = all
        .where((p) =>
            p.idProducto != current.idProducto &&
            p.estaDisponible &&
            (p.nombreCategoria ?? '').toLowerCase() ==
                (current.nombreCategoria ?? '').toLowerCase())
        .toList();
    if (sameCategory.length >= 4) return sameCategory.take(4).toList();

    final others = all
        .where((p) =>
            p.idProducto != current.idProducto &&
            p.estaDisponible &&
            !sameCategory.any((s) => s.idProducto == p.idProducto))
        .toList();
    return [...sameCategory, ...others].take(4).toList();
  }

  Widget _buildGallery(BuildContext context, Producto producto) {
    final hasImage =
        producto.urlImagen != null && producto.urlImagen!.isNotEmpty;

    return MouseRegion(
      cursor: hasImage ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: hasImage
            ? () => _openLightbox(context, producto.urlImagen!, producto.nombre)
            : null,
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                color: AppColors.surfaceSecondary,
                child: hasImage
                    ? Image.network(
                        producto.urlImagen!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.asset(
                          'assets/images/home1.png',
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        'assets/images/home1.png',
                        fit: BoxFit.cover,
                      ),
              ),
              if (hasImage)
                Positioned(
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    color: AppColors.surface.withValues(alpha: 0.9),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.zoom_in,
                          size: 15,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Ampliar',
                          style: AppTypography.ui(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoPanel(BuildContext context, Producto producto) {
    final isFavorite = context.select<FavoritosViewModel, bool>(
      (vm) => vm.isFavorite(producto.idProducto),
    );
    final hasSpecs = (producto.material != null &&
            producto.material!.isNotEmpty) ||
        (producto.dimensiones != null && producto.dimensiones!.isNotEmpty) ||
        producto.peso != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (producto.nombreCategoria != null &&
            producto.nombreCategoria!.isNotEmpty)
          Text(
            producto.nombreCategoria!.toUpperCase(),
            style: AppTypography.ui(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.8,
              color: AppColors.textMuted,
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                producto.nombre,
                style: AppTypography.editorial(
                  fontSize: 38,
                  fontWeight: FontWeight.w400,
                  height: 1.08,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StorefrontIconButton(
              icon: isFavorite ? Icons.favorite : Icons.favorite_border,
              size: 22,
              color: isFavorite ? AppColors.accent : AppColors.textPrimary,
              hoverColor: AppColors.accent,
              hoverScale: StorefrontMotionTokens.maxHoverScale,
              tooltip:
                  isFavorite ? 'Quitar de favoritos' : 'Guardar en favoritos',
              onPressed: () => context
                  .read<FavoritosViewModel>()
                  .toggleFavorite(producto.idProducto),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '\$${producto.precioFinal.toStringAsFixed(2)}',
              style: AppTypography.ui(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (producto.porcentajeDescuento > 0 && producto.precio != null) ...[
              Text(
                '\$${producto.precio!.toStringAsFixed(2)}',
                style: AppTypography.ui(
                  fontSize: 16,
                  color: AppColors.textMuted,
                ).copyWith(
                  decoration: TextDecoration.lineThrough,
                  decorationColor: AppColors.textMuted,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                color: AppColors.textPrimary,
                child: Text(
                  '-${producto.porcentajeDescuento.round()}%',
                  style: AppTypography.ui(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.background,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          producto.estaDisponible
              ? 'Disponible · ${producto.stock} ${producto.stock == 1 ? 'unidad' : 'unidades'}'
              : 'No disponible actualmente',
          style: AppTypography.ui(
            fontSize: 13,
            color: producto.estaDisponible
                ? AppColors.success
                : AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (producto.descripcion != null &&
            producto.descripcion!.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            producto.descripcion!,
            style: AppTypography.ui(
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.65,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        if (producto.estaDisponible) ...[
          Row(
            children: [
              _QuantityStepper(
                value: _cantidad,
                max: producto.stock,
                onChanged: (next) => setState(() => _cantidad = next),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: StorefrontActionButton(
                  label: 'Agregar a cotización',
                  isLoading: _isAdding,
                  expand: true,
                  onPressed: () => _addToCart(producto),
                ),
              ),
            ],
          ),
          if (_feedback != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(Icons.check, size: 15, color: AppColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _feedback!,
                    style: AppTypography.ui(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
        if (hasSpecs) ...[
          const SizedBox(height: AppSpacing.xl),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'ESPECIFICACIONES',
            style: AppTypography.ui(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.6,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (producto.material != null && producto.material!.isNotEmpty)
            _SpecRow(label: 'Material', value: producto.material!),
          if (producto.dimensiones != null && producto.dimensiones!.isNotEmpty)
            _SpecRow(label: 'Dimensiones', value: producto.dimensiones!),
          if (producto.peso != null)
            _SpecRow(
              label: 'Peso aproximado',
              value: '${producto.peso!.toStringAsFixed(1)} kg',
            ),
        ],
      ],
    );
  }

  Widget _buildSkeleton(bool isDesktop) {
    return isDesktop
        ? const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: AppSkeletonBox(height: double.infinity, borderRadius: 0),
                ),
              ),
              SizedBox(width: 56),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeletonBox(width: 100, height: 14, borderRadius: 2),
                    SizedBox(height: 12),
                    AppSkeletonBox(width: 280, height: 36, borderRadius: 2),
                    SizedBox(height: 16),
                    AppSkeletonBox(width: 120, height: 24, borderRadius: 2),
                    SizedBox(height: 24),
                    AppSkeletonBox(width: double.infinity, height: 48, borderRadius: 2),
                  ],
                ),
              ),
            ],
          )
        : const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: AppSkeletonBox(height: double.infinity, borderRadius: 0),
              ),
              SizedBox(height: 24),
              AppSkeletonBox(width: 240, height: 32, borderRadius: 2),
              SizedBox(height: 12),
              AppSkeletonBox(width: 110, height: 22, borderRadius: 2),
            ],
          );
  }

  Widget _buildNotFound() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _error ?? 'Pieza no encontrada.',
            style: AppTypography.editorial(fontSize: 32),
          ),
          const SizedBox(height: AppSpacing.lg),
          StorefrontActionButton(
            label: 'Volver al catálogo',
            variant: StorefrontButtonVariant.outline,
            showArrow: true,
            onPressed: () => context.go('/catalogo'),
          ),
        ],
      ),
    );
  }
}

class _ProductBreadcrumb extends StatelessWidget {
  final String? category;
  final String productName;

  const _ProductBreadcrumb({
    required this.category,
    required this.productName,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        _CrumbLink(label: 'Inicio', onTap: () => context.go('/')),
        Text('/', style: AppTypography.ui(fontSize: 12, color: AppColors.textMuted)),
        _CrumbLink(label: 'Catálogo', onTap: () => context.go('/catalogo')),
        if (category != null && category!.isNotEmpty) ...[
          Text('/', style: AppTypography.ui(fontSize: 12, color: AppColors.textMuted)),
          _CrumbLink(
            label: category!,
            onTap: () => context.go(
              '/catalogo?categoria=${Uri.encodeComponent(category!)}',
            ),
          ),
        ],
        Text('/', style: AppTypography.ui(fontSize: 12, color: AppColors.textMuted)),
        Text(
          productName,
          style: AppTypography.ui(fontSize: 12.5, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _CrumbLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _CrumbLink({required this.label, required this.onTap});

  @override
  State<_CrumbLink> createState() => _CrumbLinkState();
}

class _CrumbLinkState extends State<_CrumbLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Text(
          widget.label,
          style: AppTypography.ui(
            fontSize: 12.5,
            color: _hovered ? AppColors.primary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  const _QuantityStepper({
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: Icons.remove,
            enabled: value > 1,
            onTap: () => onChanged(value - 1),
          ),
          SizedBox(
            width: 38,
            child: Center(
              child: Text(
                '$value',
                style: AppTypography.ui(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            enabled: value < max,
            onTap: () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatefulWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  State<_StepperButton> createState() => _StepperButtonState();
}

class _StepperButtonState extends State<_StepperButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor:
          widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onTap : null,
        child: Container(
          width: 36,
          height: 44,
          color: _hovered && widget.enabled
              ? AppColors.surfaceMuted
              : Colors.transparent,
          child: Icon(
            widget.icon,
            size: 16,
            color: widget.enabled ? AppColors.textPrimary : AppColors.borderStrong,
          ),
        ),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _SpecRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: AppTypography.ui(
                fontSize: 13.5,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.ui(
                fontSize: 13.5,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
