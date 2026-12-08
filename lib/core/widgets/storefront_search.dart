import 'dart:async';
import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/storefront_icon_button.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Buscador web editorial con animación de expansión, debounce y navegación por teclado.
class StorefrontSearch extends StatefulWidget {
  final bool isOpen;
  final bool isDesktop;
  final bool onDark;
  final List<Producto> allProducts;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  final ValueChanged<String> onSubmitQuery;
  final ValueChanged<Producto> onSelectProduct;

  const StorefrontSearch({
    super.key,
    required this.isOpen,
    required this.isDesktop,
    this.onDark = false,
    required this.allProducts,
    required this.onOpen,
    required this.onClose,
    required this.onSubmitQuery,
    required this.onSelectProduct,
  });

  @override
  State<StorefrontSearch> createState() => _StorefrontSearchState();
}

class _StorefrontSearchState extends State<StorefrontSearch> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _dropdownController = OverlayPortalController();

  Timer? _debounce;
  String _debouncedQuery = '';
  List<Producto> _results = const [];
  int _highlightedIndex = -1;

  @override
  void didUpdateWidget(covariant StorefrontSearch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen && !oldWidget.isOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _inputFocusNode.requestFocus();
          _dropdownController.show();
        }
      });
    } else if (!widget.isOpen && oldWidget.isOpen) {
      _debounce?.cancel();
      _inputFocusNode.unfocus();
      _controller.clear();
      _debouncedQuery = '';
      _results = const [];
      _highlightedIndex = -1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.isOpen && _dropdownController.isShowing) {
          _dropdownController.hide();
        }
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      final q = value.trim();
      setState(() {
        _debouncedQuery = q;
        _highlightedIndex = -1;
        if (q.isEmpty) {
          _results = const [];
        } else {
          final lower = q.toLowerCase();
          _results = widget.allProducts
              .where((p) =>
                  p.nombre.toLowerCase().contains(lower) ||
                  (p.nombreCategoria?.toLowerCase() ?? '').contains(lower))
              .take(6)
              .toList();
        }
      });
    });
  }

  void _submitCurrent() {
    if (_highlightedIndex >= 0 && _highlightedIndex < _results.length) {
      widget.onSelectProduct(_results[_highlightedIndex]);
      return;
    }
    final q = _controller.text.trim();
    if (q.isNotEmpty) {
      widget.onSubmitQuery(q);
    }
  }

  KeyEventResult _handleInputKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onClose();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown &&
        _results.isNotEmpty) {
      setState(() {
        _highlightedIndex = (_highlightedIndex + 1) % _results.length;
      });
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp &&
        _results.isNotEmpty) {
      setState(() {
        _highlightedIndex = _highlightedIndex <= 0
            ? _results.length - 1
            : _highlightedIndex - 1;
      });
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter) {
      _submitCurrent();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.component,
    );

    final iconFg = widget.onDark ? AppColors.background : AppColors.textPrimary;
    final iconHover = widget.onDark ? AppColors.surfaceSecondary : AppColors.primary;

    if (!widget.isDesktop) {
      return StorefrontIconButton(
        icon: widget.isOpen ? Icons.close : Icons.search,
        tooltip: widget.isOpen ? 'Cerrar búsqueda' : 'Buscar',
        color: iconFg,
        hoverColor: iconHover,
        onPressed: widget.isOpen ? widget.onClose : widget.onOpen,
      );
    }

    return CompositedTransformTarget(
      link: _layerLink,
      child: OverlayPortal(
        controller: _dropdownController,
        overlayChildBuilder: (context) {
          if (!widget.isOpen) return const SizedBox.shrink();
          return Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: widget.onClose,
                ),
              ),
              Positioned(
                width: 340,
                child: CompositedTransformFollower(
                  link: _layerLink,
                  showWhenUnlinked: false,
                  targetAnchor: Alignment.bottomRight,
                  followerAnchor: Alignment.topRight,
                  offset: const Offset(0, 10),
                  child: _SearchDropdownSurface(
                    query: _debouncedQuery,
                    results: _results,
                    highlightedIndex: _highlightedIndex,
                    onSelectProduct: widget.onSelectProduct,
                    onViewAll: _submitCurrent,
                  ),
                ),
              ),
            ],
          );
        },
        child: AnimatedSize(
          duration: duration,
          curve: StorefrontMotionTokens.curveOut,
          alignment: Alignment.centerRight,
          child: widget.isOpen
              ? Container(
                  width: 280,
                  height: 38,
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search,
                        size: 19,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Focus(
                          onKeyEvent: _handleInputKey,
                          child: TextField(
                            controller: _controller,
                            focusNode: _inputFocusNode,
                            onChanged: _onChanged,
                            onSubmitted: (_) => _submitCurrent(),
                            cursorColor: AppColors.primary,
                            style: AppTypography.ui(fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Buscar muebles...',
                              hintStyle: AppTypography.ui(
                                fontSize: 14,
                                color: AppColors.textMuted,
                              ),
                              isDense: true,
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.xs,
                              ),
                            ),
                          ),
                        ),
                      ),
                      StorefrontIconButton(
                        icon: Icons.close,
                        size: 18,
                        tooltip: 'Cerrar búsqueda (Esc)',
                        onPressed: widget.onClose,
                      ),
                    ],
                  ),
                )
              : StorefrontIconButton(
                  icon: Icons.search,
                  tooltip: 'Buscar',
                  color: iconFg,
                  hoverColor: iconHover,
                  onPressed: widget.onOpen,
                ),
        ),
      ),
    );
  }
}

/// Barra de búsqueda móvil desplegable integrada debajo del encabezado.
class StorefrontMobileSearchBar extends StatefulWidget {
  final List<Producto> allProducts;
  final VoidCallback onClose;
  final ValueChanged<String> onSubmitQuery;
  final ValueChanged<Producto> onSelectProduct;

  const StorefrontMobileSearchBar({
    super.key,
    required this.allProducts,
    required this.onClose,
    required this.onSubmitQuery,
    required this.onSelectProduct,
  });

  @override
  State<StorefrontMobileSearchBar> createState() =>
      _StorefrontMobileSearchBarState();
}

class _StorefrontMobileSearchBarState extends State<StorefrontMobileSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  String _debouncedQuery = '';
  List<Producto> _results = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      final q = value.trim();
      setState(() {
        _debouncedQuery = q;
        if (q.isEmpty) {
          _results = const [];
        } else {
          final lower = q.toLowerCase();
          _results = widget.allProducts
              .where((p) =>
                  p.nombre.toLowerCase().contains(lower) ||
                  (p.nombreCategoria?.toLowerCase() ?? '').contains(lower))
              .take(5)
              .toList();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  size: 19,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onChanged: _onChanged,
                    onSubmitted: (v) {
                      final q = v.trim();
                      if (q.isNotEmpty) widget.onSubmitQuery(q);
                    },
                    style: AppTypography.ui(fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'Buscar muebles o categorías...',
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                StorefrontIconButton(
                  icon: Icons.close,
                  size: 18,
                  tooltip: 'Cerrar búsqueda',
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ),
          if (_debouncedQuery.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            _SearchDropdownSurface(
              query: _debouncedQuery,
              results: _results,
              highlightedIndex: -1,
              onSelectProduct: widget.onSelectProduct,
              onViewAll: () => widget.onSubmitQuery(_debouncedQuery),
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchDropdownSurface extends StatelessWidget {
  final String query;
  final List<Producto> results;
  final int highlightedIndex;
  final ValueChanged<Producto> onSelectProduct;
  final VoidCallback onViewAll;

  const _SearchDropdownSurface({
    required this.query,
    required this.results,
    required this.highlightedIndex,
    required this.onSelectProduct,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 340),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.md,
        ),
        child: query.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  'Escribe el nombre de un mueble o categoría para buscar.',
                  style: AppTypography.ui(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              )
            : results.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      'Sin resultados para «$query».',
                      style: AppTypography.ui(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xxs,
                          ),
                          itemCount: results.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = results[index];
                            return _SearchResultTile(
                              producto: item,
                              highlighted: index == highlightedIndex,
                              onTap: () => onSelectProduct(item),
                            );
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      _ViewAllRow(onTap: onViewAll),
                    ],
                  ),
      ),
    );
  }
}

class _SearchResultTile extends StatefulWidget {
  final Producto producto;
  final bool highlighted;
  final VoidCallback onTap;

  const _SearchResultTile({
    required this.producto,
    required this.highlighted,
    required this.onTap,
  });

  @override
  State<_SearchResultTile> createState() => _SearchResultTileState();
}

class _SearchResultTileState extends State<_SearchResultTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = _hovered || widget.highlighted;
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
          color: active
              ? AppColors.surfaceMuted.withValues(alpha: 0.75)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs + 2,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                color: AppColors.surfaceSecondary,
                child: widget.producto.urlImagen != null &&
                        widget.producto.urlImagen!.isNotEmpty
                    ? Image.network(
                        widget.producto.urlImagen!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.chair_outlined,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                      )
                    : const Icon(
                        Icons.chair_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.producto.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.ui(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (widget.producto.nombreCategoria != null)
                      Text(
                        widget.producto.nombreCategoria!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.ui(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '\$${widget.producto.precioFinal.toStringAsFixed(2)}',
                style: AppTypography.ui(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewAllRow extends StatefulWidget {
  final VoidCallback onTap;

  const _ViewAllRow({required this.onTap});

  @override
  State<_ViewAllRow> createState() => _ViewAllRowState();
}

class _ViewAllRowState extends State<_ViewAllRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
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
          color: _hovered ? AppColors.surfaceMuted : Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Ver todos los resultados',
                style: AppTypography.ui(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              const Icon(
                Icons.arrow_forward,
                size: 15,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
