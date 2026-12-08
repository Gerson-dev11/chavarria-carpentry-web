import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/storefront_hover_zoom_image.dart';
import 'package:final_project/core/widgets/storefront_icon_button.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/favoritos.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Cuadrícula editorial fluida basada en LayoutBuilder + Wrap.
/// Evita alturas fijas excesivas o espacios vacíos forzados por GridView.
class StorefrontProductGrid extends StatelessWidget {
  final List<Producto> products;
  final int maxDesktopColumns;

  const StorefrontProductGrid({
    super.key,
    required this.products,
    this.maxDesktopColumns = 4,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final int cols;
        final double gap;
        if (maxW >= 1120) {
          cols = maxDesktopColumns;
          gap = AppSpacing.lg;
        } else if (maxW >= 800) {
          cols = maxDesktopColumns >= 3 ? 3 : maxDesktopColumns;
          gap = AppSpacing.lg;
        } else if (maxW >= 460) {
          cols = 2;
          gap = AppSpacing.md;
        } else {
          cols = 2;
          gap = AppSpacing.sm;
        }

        final itemWidth = (maxW - gap * (cols - 1)) / cols;

        return Wrap(
          spacing: gap,
          runSpacing: AppSpacing.xl,
          children: [
            for (final producto in products)
              SizedBox(
                width: itemWidth,
                child: StorefrontProductTile(producto: producto),
              ),
          ],
        );
      },
    );
  }
}

/// Tarjeta editorial reutilizable de producto para Inicio y Catálogo.
/// Sin sombras pronunciadas, bordes pesados ni botones Material por defecto.
class StorefrontProductTile extends StatefulWidget {
  final Producto producto;
  final double aspectRatio;

  const StorefrontProductTile({
    super.key,
    required this.producto,
    this.aspectRatio = 4 / 3,
  });

  @override
  State<StorefrontProductTile> createState() => _StorefrontProductTileState();
}

class _StorefrontProductTileState extends State<StorefrontProductTile> {
  bool _hovered = false;
  bool _focused = false;
  bool _adding = false;
  String? _feedbackLabel;

  Future<void> _handleAddToCart() async {
    if (_adding) return;

    setState(() => _adding = true);
    final result = await context
        .read<CartViewModel>()
        .agregarProductoDirectoOptimizado(producto: widget.producto);

    if (!mounted) return;
    setState(() {
      _adding = false;
      _feedbackLabel = switch (result) {
        AgregadoResultado.agregadoNuevo => 'Agregado a cotización',
        AgregadoResultado.yaExiste => 'Ya en tu cotización',
        AgregadoResultado.sinStock => 'Sin disponibilidad',
        _ => null,
      };
    });

    if (_feedbackLabel != null) {
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (mounted) setState(() => _feedbackLabel = null);
      });
    }
  }

  Future<void> _handleToggleFavorite() async {
    await context
        .read<FavoritosViewModel>()
        .toggleFavorite(widget.producto.idProducto);
  }

  void _openDetail() {
    context.go('/producto/${widget.producto.idProducto}', extra: widget.producto);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;
    final isFavorite = context.select<FavoritosViewModel, bool>(
      (vm) => vm.isFavorite(p.idProducto),
    );
    final isMobile = AppBreakpoints.isMobile(MediaQuery.sizeOf(context).width);
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.component,
    );

    final metaParts = <String>[
      if (p.nombreCategoria != null && p.nombreCategoria!.isNotEmpty)
        p.nombreCategoria!,
      if (p.material != null && p.material!.isNotEmpty) p.material!,
    ];

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: FocusableActionDetector(
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _openDetail();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _openDetail,
          child: Semantics(
            label: '${p.nombre}, \$${p.precioFinal.toStringAsFixed(2)}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: widget.aspectRatio,
                  child: Container(
                    decoration: BoxDecoration(
                      border: _focused
                          ? Border.all(color: AppColors.primary, width: 1.5)
                          : null,
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        StorefrontHoverZoomImage(
                          networkUrl: p.urlImagen,
                          assetPath: 'assets/images/home1.png',
                          hovered: _hovered,
                        ),
                        if (p.porcentajeDescuento > 0)
                          Positioned(
                            top: AppSpacing.sm,
                            left: AppSpacing.sm,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 3,
                              ),
                              color: AppColors.textPrimary,
                              child: Text(
                                '-${p.porcentajeDescuento.round()}%',
                                style: AppTypography.ui(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.background,
                                  letterSpacing: 0.4,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          top: AppSpacing.xs,
                          right: AppSpacing.xs,
                          child: Container(
                            color: AppColors.surface.withValues(alpha: 0.88),
                            child: StorefrontIconButton(
                              icon: isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 18,
                              tooltip: isFavorite
                                  ? 'Quitar de favoritos'
                                  : 'Guardar en favoritos',
                              color: isFavorite
                                  ? AppColors.accent
                                  : AppColors.textPrimary,
                              hoverColor: AppColors.accent,
                              hoverScale: StorefrontMotionTokens.maxHoverScale,
                              onPressed: _handleToggleFavorite,
                            ),
                          ),
                        ),
                        if (p.estaDisponible)
                          Positioned(
                            left: AppSpacing.sm,
                            right: AppSpacing.sm,
                            bottom: AppSpacing.sm,
                            child: IgnorePointer(
                              ignoring: !isMobile && !_hovered && _feedbackLabel == null && !_adding,
                              child: AnimatedOpacity(
                                duration: duration,
                                curve: StorefrontMotionTokens.curveOut,
                                opacity: isMobile ||
                                        _hovered ||
                                        _feedbackLabel != null ||
                                        _adding
                                    ? 1.0
                                    : 0.0,
                                child: _QuickQuoteBar(
                                  isAdding: _adding,
                                  feedbackLabel: _feedbackLabel,
                                  onTap: _handleAddToCart,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (metaParts.isNotEmpty) ...[
                  Text(
                    metaParts.join(' · ').toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.ui(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.1,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  p.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.ui(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: _hovered ? AppColors.primary : AppColors.textPrimary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '\$${p.precioFinal.toStringAsFixed(2)}',
                      style: AppTypography.ui(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (p.porcentajeDescuento > 0 && p.precio != null)
                      Text(
                        '\$${p.precio!.toStringAsFixed(2)}',
                        style: AppTypography.ui(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ).copyWith(
                          decoration: TextDecoration.lineThrough,
                          decorationColor: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickQuoteBar extends StatefulWidget {
  final bool isAdding;
  final String? feedbackLabel;
  final VoidCallback onTap;

  const _QuickQuoteBar({
    required this.isAdding,
    required this.feedbackLabel,
    required this.onTap,
  });

  @override
  State<_QuickQuoteBar> createState() => _QuickQuoteBarState();
}

class _QuickQuoteBarState extends State<_QuickQuoteBar> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hasFeedback = widget.feedbackLabel != null;
    final bg = hasFeedback
        ? AppColors.primary
        : (_hovered
            ? AppColors.textPrimary
            : AppColors.surface.withValues(alpha: 0.94));
    final fg = hasFeedback || _hovered
        ? AppColors.background
        : AppColors.textPrimary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: StorefrontMotionTokens.effective(
            context,
            StorefrontMotionTokens.micro,
          ),
          curve: StorefrontMotionTokens.curveOut,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs + 2,
          ),
          color: bg,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isAdding)
                SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.6,
                    color: fg,
                  ),
                )
              else
                Icon(
                  hasFeedback ? Icons.check : Icons.add,
                  size: 15,
                  color: fg,
                ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  widget.feedbackLabel ?? 'Cotizar pieza',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.ui(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: fg,
                    letterSpacing: 0.25,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
