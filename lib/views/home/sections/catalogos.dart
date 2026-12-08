import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/app_skeleton.dart';
import 'package:final_project/core/widgets/storefront_action_button.dart';
import 'package:final_project/core/widgets/storefront_dropdown.dart';
import 'package:final_project/core/widgets/storefront_footer.dart';
import 'package:final_project/core/widgets/storefront_icon_button.dart';
import 'package:final_project/core/widgets/storefront_nav_link.dart';
import 'package:final_project/core/widgets/storefront_product_tile.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Catálogo editorial con filtros web personalizados, sincronización de URL
/// y cuadrícula fluida sin contenedores ni sombras innecesarias.
class Productos extends StatefulWidget {
  final String? initialQuery;
  final String? initialCategory;
  final String? initialSort;
  final bool initialOnlyOffers;

  const Productos({
    super.key,
    this.initialQuery,
    this.initialCategory,
    this.initialSort,
    this.initialOnlyOffers = false,
  });

  @override
  State<Productos> createState() => _ProductosState();
}

class _ProductosState extends State<Productos> {
  String _searchQuery = '';
  String? _categoriaSeleccionada;
  String? _ordenPrecio;
  bool _soloOfertas = false;
  bool _mobileFiltersOpen = false;

  @override
  void initState() {
    super.initState();
    _syncFromWidget();
  }

  @override
  void didUpdateWidget(covariant Productos oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery ||
        widget.initialCategory != oldWidget.initialCategory ||
        widget.initialSort != oldWidget.initialSort ||
        widget.initialOnlyOffers != oldWidget.initialOnlyOffers) {
      setState(_syncFromWidget);
    }
  }

  void _syncFromWidget() {
    _searchQuery = widget.initialQuery?.trim() ?? '';
    _categoriaSeleccionada =
        (widget.initialCategory == null || widget.initialCategory!.isEmpty)
            ? null
            : widget.initialCategory;
    _ordenPrecio = (widget.initialSort == 'asc' || widget.initialSort == 'desc')
        ? widget.initialSort
        : null;
    _soloOfertas = widget.initialOnlyOffers;
  }

  void _updateUrl({
    String? query,
    String? categoria,
    bool clearCategory = false,
    String? orden,
    bool clearSort = false,
    bool? soloOfertas,
  }) {
    final nextQuery = query ?? _searchQuery;
    final nextCat = clearCategory ? null : (categoria ?? _categoriaSeleccionada);
    final nextSort = clearSort ? null : (orden ?? _ordenPrecio);
    final nextOffers = soloOfertas ?? _soloOfertas;

    setState(() {
      _searchQuery = nextQuery;
      _categoriaSeleccionada = nextCat;
      _ordenPrecio = nextSort;
      _soloOfertas = nextOffers;
    });

    final params = <String, String>{};
    if (nextQuery.trim().isNotEmpty) params['q'] = nextQuery.trim();
    if (nextCat != null && nextCat.isNotEmpty) params['categoria'] = nextCat;
    if (nextSort != null && nextSort.isNotEmpty) params['orden'] = nextSort;
    if (nextOffers) params['ofertas'] = 'true';

    final uri = Uri(
      path: '/catalogo',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  void _clearAllFilters() {
    _updateUrl(
      query: '',
      clearCategory: true,
      clearSort: true,
      soloOfertas: false,
    );
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _categoriaSeleccionada != null ||
      _ordenPrecio != null ||
      _soloOfertas;

  String get _sortLabel => switch (_ordenPrecio) {
        'asc' => 'Precio: menor a mayor',
        'desc' => 'Precio: mayor a menor',
        _ => 'Ordenar: destacados',
      };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

    final categorias = vm.obtenerCategorias();
    final productos = vm.filtrarEnMemoria(
      query: _searchQuery,
      categoria: _categoriaSeleccionada,
      ordenPrecio: _ordenPrecio,
      soloOfertas: _soloOfertas,
    );

    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppMaxWidthContainer(
                  padding: EdgeInsets.fromLTRB(
                    AppBreakpoints.horizontalPadding(width),
                    isMobile ? AppSpacing.lg : AppSpacing.xxl,
                    AppBreakpoints.horizontalPadding(width),
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BreadcrumbBar(
                        category: _categoriaSeleccionada,
                        onHome: () => context.go('/'),
                        onCatalog: () => _updateUrl(clearCategory: true),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        spacing: AppSpacing.lg,
                        runSpacing: AppSpacing.xs,
                        children: [
                          Text(
                            _categoriaSeleccionada ?? 'Catálogo',
                            style: AppTypography.editorial(
                              fontSize: isDesktop ? 48 : (isMobile ? 34 : 40),
                              fontWeight: FontWeight.w400,
                              height: 1.08,
                            ),
                          ),
                          Text(
                            vm.isLoading
                                ? 'Cargando piezas...'
                                : '${productos.length} ${productos.length == 1 ? 'pieza encontrada' : 'piezas encontradas'}',
                            style: AppTypography.ui(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Barra de filtros
                Container(
                  decoration: const BoxDecoration(
                    border: Border.symmetric(
                      horizontal: BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: AppMaxWidthContainer(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppBreakpoints.horizontalPadding(width),
                      vertical: AppSpacing.sm + 2,
                    ),
                    child: isDesktop
                        ? _buildDesktopFilterBar(categorias)
                        : _buildCompactFilterBar(),
                  ),
                ),
                if (_hasActiveFilters)
                  AppMaxWidthContainer(
                    padding: EdgeInsets.fromLTRB(
                      AppBreakpoints.horizontalPadding(width),
                      AppSpacing.md,
                      AppBreakpoints.horizontalPadding(width),
                      0,
                    ),
                    child: _ActiveFiltersStrip(
                      query: _searchQuery,
                      categoria: _categoriaSeleccionada,
                      ordenLabel: _ordenPrecio != null ? _sortLabel : null,
                      soloOfertas: _soloOfertas,
                      onRemoveQuery: () => _updateUrl(query: ''),
                      onRemoveCategory: () => _updateUrl(clearCategory: true),
                      onRemoveSort: () => _updateUrl(clearSort: true),
                      onRemoveOffers: () => _updateUrl(soloOfertas: false),
                      onClearAll: _clearAllFilters,
                    ),
                  ),
                // Contenido principal
                AppMaxWidthContainer(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppBreakpoints.horizontalPadding(width),
                    vertical: isMobile ? AppSpacing.lg : AppSpacing.xl,
                  ),
                  child: _buildBody(vm, productos),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const StorefrontFooter(),
              ],
            ),
          ),
          if (_mobileFiltersOpen && !isDesktop) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _mobileFiltersOpen = false),
                child: const ColoredBox(color: AppColors.scrim),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              bottom: 0,
              width: (width * 0.85).clamp(280.0, 360.0),
              child: _MobileFilterPanel(
                categorias: categorias,
                selectedCategory: _categoriaSeleccionada,
                selectedSort: _ordenPrecio,
                onlyOffers: _soloOfertas,
                onClose: () => setState(() => _mobileFiltersOpen = false),
                onSelectCategory: (c) => _updateUrl(
                  categoria: c,
                  clearCategory: c == null,
                ),
                onSelectSort: (s) => _updateUrl(
                  orden: s,
                  clearSort: s == null,
                ),
                onToggleOffers: (v) => _updateUrl(soloOfertas: v),
                onClearAll: () {
                  _clearAllFilters();
                  setState(() => _mobileFiltersOpen = false);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDesktopFilterBar(List<String> categorias) {
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                StorefrontNavLink(
                  label: 'Todas',
                  active: _categoriaSeleccionada == null,
                  onTap: () => _updateUrl(clearCategory: true),
                ),
                for (final cat in categorias) ...[
                  const SizedBox(width: AppSpacing.lg),
                  StorefrontNavLink(
                    label: cat,
                    active: _categoriaSeleccionada?.toLowerCase() ==
                        cat.toLowerCase(),
                    onTap: () => _updateUrl(categoria: cat),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        _EditorialFilterToggle(
          label: 'Con descuento',
          active: _soloOfertas,
          onTap: () => _updateUrl(soloOfertas: !_soloOfertas),
        ),
        const SizedBox(width: AppSpacing.lg),
        StorefrontDropdown(
          width: 220,
          items: [
            StorefrontDropdownItem(
              label: 'Destacados',
              icon: Icons.auto_awesome_outlined,
              onSelected: () => _updateUrl(clearSort: true),
            ),
            StorefrontDropdownItem(
              label: 'Precio: menor a mayor',
              icon: Icons.arrow_upward,
              onSelected: () => _updateUrl(orden: 'asc'),
            ),
            StorefrontDropdownItem(
              label: 'Precio: mayor a menor',
              icon: Icons.arrow_downward,
              onSelected: () => _updateUrl(orden: 'desc'),
            ),
          ],
          anchorBuilder: (context, isOpen, toggle) => _SortTrigger(
            label: _sortLabel,
            isOpen: isOpen,
            onTap: toggle,
          ),
        ),
      ],
    );
  }

  Widget _buildCompactFilterBar() {
    return Row(
      children: [
        _EditorialFilterToggle(
          label: 'Filtros',
          icon: Icons.tune,
          active: _hasActiveFilters,
          onTap: () => setState(() => _mobileFiltersOpen = true),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: StorefrontDropdown(
              width: 210,
              items: [
                StorefrontDropdownItem(
                  label: 'Destacados',
                  icon: Icons.auto_awesome_outlined,
                  onSelected: () => _updateUrl(clearSort: true),
                ),
                StorefrontDropdownItem(
                  label: 'Precio: menor a mayor',
                  icon: Icons.arrow_upward,
                  onSelected: () => _updateUrl(orden: 'asc'),
                ),
                StorefrontDropdownItem(
                  label: 'Precio: mayor a menor',
                  icon: Icons.arrow_downward,
                  onSelected: () => _updateUrl(orden: 'desc'),
                ),
              ],
              anchorBuilder: (context, isOpen, toggle) => _SortTrigger(
                label: _sortLabel,
                isOpen: isOpen,
                onTap: toggle,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(ProductViewModel vm, List productos) {
    if (vm.isLoading) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final cols = constraints.maxWidth >= 1000 ? 4 : 2;
          const gap = AppSpacing.lg;
          final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: AppSpacing.xl,
            children: List.generate(
              cols * 2,
              (_) => SizedBox(
                width: w,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AspectRatio(
                      aspectRatio: 4 / 3,
                      child: AppSkeletonBox(
                        height: double.infinity,
                        borderRadius: 0,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    AppSkeletonBox(width: 80, height: 11, borderRadius: 2),
                    SizedBox(height: 6),
                    AppSkeletonBox(width: 150, height: 15, borderRadius: 2),
                    SizedBox(height: 6),
                    AppSkeletonBox(width: 70, height: 14, borderRadius: 2),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    if (vm.errorMessage != null && vm.todosLosProductos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'No pudimos cargar el catálogo.',
              style: AppTypography.editorial(fontSize: 28),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              vm.errorMessage!,
              style: AppTypography.ui(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StorefrontActionButton(
              label: 'Reintentar',
              onPressed: () => vm.loadProducts(force: true),
            ),
          ],
        ),
      );
    }

    if (productos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'No encontramos piezas con estos filtros.',
              style: AppTypography.editorial(fontSize: 30, fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Prueba ajustando la categoría o limpiando la búsqueda para explorar todo el catálogo.',
              style: AppTypography.ui(
                fontSize: 14.5,
                color: AppColors.textSecondary,
              ),
            ),
            if (_hasActiveFilters) ...[
              const SizedBox(height: AppSpacing.lg),
              StorefrontActionButton(
                label: 'Limpiar filtros',
                variant: StorefrontButtonVariant.outline,
                onPressed: _clearAllFilters,
              ),
            ],
          ],
        ),
      );
    }

    return StorefrontProductGrid(
      products: List.from(productos),
      maxDesktopColumns: 4,
    );
  }
}

class _BreadcrumbBar extends StatelessWidget {
  final String? category;
  final VoidCallback onHome;
  final VoidCallback onCatalog;

  const _BreadcrumbBar({
    required this.category,
    required this.onHome,
    required this.onCatalog,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        _InlineBreadcrumbLink(label: 'Inicio', onTap: onHome),
        Text('/', style: AppTypography.ui(fontSize: 12, color: AppColors.textMuted)),
        if (category == null)
          Text(
            'Catálogo',
            style: AppTypography.ui(fontSize: 12.5, color: AppColors.textPrimary),
          )
        else ...[
          _InlineBreadcrumbLink(label: 'Catálogo', onTap: onCatalog),
          Text('/', style: AppTypography.ui(fontSize: 12, color: AppColors.textMuted)),
          Text(
            category!,
            style: AppTypography.ui(fontSize: 12.5, color: AppColors.textPrimary),
          ),
        ],
      ],
    );
  }
}

class _InlineBreadcrumbLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _InlineBreadcrumbLink({required this.label, required this.onTap});

  @override
  State<_InlineBreadcrumbLink> createState() => _InlineBreadcrumbLinkState();
}

class _InlineBreadcrumbLinkState extends State<_InlineBreadcrumbLink> {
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

class _EditorialFilterToggle extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool active;
  final VoidCallback onTap;

  const _EditorialFilterToggle({
    required this.label,
    this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  State<_EditorialFilterToggle> createState() => _EditorialFilterToggleState();
}

class _EditorialFilterToggleState extends State<_EditorialFilterToggle> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.active || _hovered
        ? AppColors.primary
        : AppColors.textSecondary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: FocusableActionDetector(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 17, color: color),
                const SizedBox(width: 6),
              ] else ...[
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: widget.active ? AppColors.primary : Colors.transparent,
                    border: Border.all(
                      color: widget.active
                          ? AppColors.primary
                          : AppColors.borderStrong,
                    ),
                  ),
                  child: widget.active
                      ? const Icon(
                          Icons.check,
                          size: 11,
                          color: AppColors.onPrimary,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: AppTypography.ui(
                  fontSize: 13.5,
                  fontWeight: widget.active ? FontWeight.w600 : FontWeight.w400,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortTrigger extends StatefulWidget {
  final String label;
  final bool isOpen;
  final VoidCallback onTap;

  const _SortTrigger({
    required this.label,
    required this.isOpen,
    required this.onTap,
  });

  @override
  State<_SortTrigger> createState() => _SortTriggerState();
}

class _SortTriggerState extends State<_SortTrigger> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fg = widget.isOpen || _hovered
        ? AppColors.primary
        : AppColors.textPrimary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.ui(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: fg,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              widget.isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 18,
              color: fg,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveFiltersStrip extends StatelessWidget {
  final String query;
  final String? categoria;
  final String? ordenLabel;
  final bool soloOfertas;
  final VoidCallback onRemoveQuery;
  final VoidCallback onRemoveCategory;
  final VoidCallback onRemoveSort;
  final VoidCallback onRemoveOffers;
  final VoidCallback onClearAll;

  const _ActiveFiltersStrip({
    required this.query,
    required this.categoria,
    required this.ordenLabel,
    required this.soloOfertas,
    required this.onRemoveQuery,
    required this.onRemoveCategory,
    required this.onRemoveSort,
    required this.onRemoveOffers,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (query.isNotEmpty)
          _FilterTag(label: 'Búsqueda: "$query"', onRemove: onRemoveQuery),
        if (categoria != null)
          _FilterTag(label: categoria!, onRemove: onRemoveCategory),
        if (soloOfertas)
          _FilterTag(label: 'Con descuento', onRemove: onRemoveOffers),
        if (ordenLabel != null)
          _FilterTag(label: ordenLabel!, onRemove: onRemoveSort),
        const SizedBox(width: AppSpacing.xs),
        StorefrontActionButton(
          label: 'Limpiar todo',
          variant: StorefrontButtonVariant.link,
          onPressed: onClearAll,
        ),
      ],
    );
  }
}

class _FilterTag extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _FilterTag({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      color: AppColors.surfaceSecondary,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.ui(fontSize: 12.5, color: AppColors.textPrimary),
          ),
          const SizedBox(width: 6),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onRemove,
              child: const Icon(
                Icons.close,
                size: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileFilterPanel extends StatelessWidget {
  final List<String> categorias;
  final String? selectedCategory;
  final String? selectedSort;
  final bool onlyOffers;
  final VoidCallback onClose;
  final ValueChanged<String?> onSelectCategory;
  final ValueChanged<String?> onSelectSort;
  final ValueChanged<bool> onToggleOffers;
  final VoidCallback onClearAll;

  const _MobileFilterPanel({
    required this.categorias,
    required this.selectedCategory,
    required this.selectedSort,
    required this.onlyOffers,
    required this.onClose,
    required this.onSelectCategory,
    required this.onSelectSort,
    required this.onToggleOffers,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      elevation: 0,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filtros', style: AppTypography.editorial(fontSize: 24)),
                  StorefrontIconButton(
                    icon: Icons.close,
                    tooltip: 'Cerrar filtros',
                    onPressed: onClose,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Text(
                    'CATEGORÍA',
                    style: AppTypography.ui(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _MobileFilterOption(
                    label: 'Todas las categorías',
                    selected: selectedCategory == null,
                    onTap: () {
                      onSelectCategory(null);
                      onClose();
                    },
                  ),
                  for (final cat in categorias)
                    _MobileFilterOption(
                      label: cat,
                      selected: selectedCategory?.toLowerCase() ==
                          cat.toLowerCase(),
                      onTap: () {
                        onSelectCategory(cat);
                        onClose();
                      },
                    ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Divider(height: 1, color: AppColors.border),
                  ),
                  _EditorialFilterToggle(
                    label: 'Solo piezas con descuento',
                    active: onlyOffers,
                    onTap: () => onToggleOffers(!onlyOffers),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Divider(height: 1, color: AppColors.border),
                  ),
                  Text(
                    'ORDENAR POR',
                    style: AppTypography.ui(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _MobileFilterOption(
                    label: 'Destacados',
                    selected: selectedSort == null,
                    onTap: () {
                      onSelectSort(null);
                      onClose();
                    },
                  ),
                  _MobileFilterOption(
                    label: 'Precio: menor a mayor',
                    selected: selectedSort == 'asc',
                    onTap: () {
                      onSelectSort('asc');
                      onClose();
                    },
                  ),
                  _MobileFilterOption(
                    label: 'Precio: mayor a menor',
                    selected: selectedSort == 'desc',
                    onTap: () {
                      onSelectSort('desc');
                      onClose();
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: StorefrontActionButton(
                label: 'Limpiar filtros',
                variant: StorefrontButtonVariant.outline,
                expand: true,
                onPressed: onClearAll,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileFilterOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MobileFilterOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTypography.ui(
                fontSize: 14.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
            if (selected)
              const Icon(Icons.check, size: 16, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
