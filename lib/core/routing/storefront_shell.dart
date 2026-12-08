import 'package:final_project/core/routing/cart_panel_controller.dart';
import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_buttons.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_action_button.dart';
import 'package:final_project/core/widgets/storefront_icon_button.dart';
import 'package:final_project/core/widgets/storefront_search.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Layout principal persistente de Carpintería Chavarría.
/// Centraliza el encabezado editorial, buscador, menú contextual de cuenta,
/// menú móvil animado y panel lateral de cotización sin componentes Material por defecto.
class StorefrontShell extends StatefulWidget {
  final Widget child;
  final String currentLocation;

  const StorefrontShell({
    super.key,
    required this.child,
    required this.currentLocation,
  });

  @override
  State<StorefrontShell> createState() => _StorefrontShellState();
}

class _StorefrontShellState extends State<StorefrontShell>
    with TickerProviderStateMixin {
  bool _searchOpen = false;
  bool _mobileMenuOpen = false;
  bool _cartPanelVisible = false;
  bool _isScrolled = false;

  late final AnimationController _cartAnimController;
  late final Animation<double> _cartScrimOpacity;
  late final Animation<Offset> _cartSlideOffset;

  late final AnimationController _mobileMenuAnimController;
  late final Animation<double> _mobileMenuScrimOpacity;
  late final Animation<Offset> _mobileMenuSlideOffset;

  CartPanelController? _cartPanelController;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);

    _cartAnimController = AnimationController(
      vsync: this,
      duration: StorefrontMotionTokens.panel,
    );
    final cartCurved = CurvedAnimation(
      parent: _cartAnimController,
      curve: StorefrontMotionTokens.curveOut,
      reverseCurve: StorefrontMotionTokens.curveInOut,
    );
    _cartScrimOpacity = cartCurved;
    _cartSlideOffset = Tween<Offset>(
      begin: const Offset(1.0, 0),
      end: Offset.zero,
    ).animate(cartCurved);

    _mobileMenuAnimController = AnimationController(
      vsync: this,
      duration: StorefrontMotionTokens.panel,
    );
    final menuCurved = CurvedAnimation(
      parent: _mobileMenuAnimController,
      curve: StorefrontMotionTokens.curveOut,
      reverseCurve: StorefrontMotionTokens.curveInOut,
    );
    _mobileMenuScrimOpacity = menuCurved;
    _mobileMenuSlideOffset = Tween<Offset>(
      begin: const Offset(-1.0, 0),
      end: Offset.zero,
    ).animate(menuCurved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = context.read<CartPanelController>();
    if (_cartPanelController != controller) {
      _cartPanelController?.removeListener(_onCartPanelChanged);
      _cartPanelController = controller;
      _cartPanelController!.addListener(_onCartPanelChanged);
      if (controller.isOpen && !_cartPanelVisible) {
        _openCartAnimated();
      }
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _cartPanelController?.removeListener(_onCartPanelChanged);
    _cartAnimController.dispose();
    _mobileMenuAnimController.dispose();
    super.dispose();
  }

  void _onCartPanelChanged() {
    final isOpen = _cartPanelController?.isOpen ?? false;
    if (isOpen) {
      _openCartAnimated();
    } else {
      _closeCartAnimated();
    }
  }

  void _openCartAnimated() {
    _cartAnimController.duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.panel,
    );
    setState(() => _cartPanelVisible = true);
    _cartAnimController.forward();
  }

  Future<void> _closeCartAnimated() async {
    if (!_cartPanelVisible) return;
    _cartAnimController.duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.component,
    );
    await _cartAnimController.reverse();
    if (mounted && !(_cartPanelController?.isOpen ?? false)) {
      setState(() => _cartPanelVisible = false);
    }
  }

  void _openMobileMenu() {
    _mobileMenuAnimController.duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.panel,
    );
    setState(() => _mobileMenuOpen = true);
    _mobileMenuAnimController.forward();
  }

  Future<void> _closeMobileMenu() async {
    if (!_mobileMenuOpen) return;
    _mobileMenuAnimController.duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.component,
    );
    await _mobileMenuAnimController.reverse();
    if (mounted) {
      setState(() => _mobileMenuOpen = false);
    }
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      if (_cartPanelController?.isOpen ?? false) {
        _cartPanelController?.close();
        return true;
      }
      if (_mobileMenuOpen) {
        _closeMobileMenu();
        return true;
      }
      if (_searchOpen) {
        setState(() => _searchOpen = false);
        return true;
      }
    }
    return false;
  }

  @override
  void didUpdateWidget(covariant StorefrontShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentLocation != oldWidget.currentLocation && _isScrolled) {
      _isScrolled = false;
    }
  }

  void _navigate(String location) {
    if (_searchOpen) {
      setState(() => _searchOpen = false);
    }
    if (widget.currentLocation == location) return;
    context.go(location);
  }

  bool _handleScroll(ScrollNotification notification) {
    if (widget.currentLocation != '/') return false;
    if (notification.depth != 0) return false;
    final scrolledNow = notification.metrics.pixels > 48;
    if (scrolledNow != _isScrolled) {
      setState(() => _isScrolled = scrolledNow);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final cartPanel = context.read<CartPanelController>();
    final allProducts = context.select<ProductViewModel, List<Producto>>(
      (vm) => vm.todosLosProductos,
    );
    final isHome = widget.currentLocation == '/';
    final transparentHeader = isHome && !_isScrolled && !_searchOpen;

    final headerWidget = _StorefrontHeader(
      currentLocation: widget.currentLocation,
      isDesktop: isDesktop,
      transparentOverHero: transparentHeader,
      searchOpen: _searchOpen,
      allProducts: allProducts,
      onOpenMobileMenu: _openMobileMenu,
      onNavigate: _navigate,
      onOpenCart: cartPanel.open,
      onOpenSearch: () => setState(() => _searchOpen = true),
      onCloseSearch: () => setState(() => _searchOpen = false),
      onSubmitSearch: (query) {
        setState(() => _searchOpen = false);
        context.go('/catalogo?q=${Uri.encodeComponent(query)}');
      },
      onSelectProduct: (producto) {
        setState(() => _searchOpen = false);
        context.go('/producto/${producto.idProducto}', extra: producto);
      },
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          if (isHome)
            Stack(
              children: [
                Positioned.fill(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _handleScroll,
                    child: widget.child,
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: headerWidget,
                ),
              ],
            )
          else
            Column(
              children: [
                headerWidget,
                Expanded(
                  child: widget.child,
                ),
              ],
            ),
          if (_mobileMenuOpen && !isDesktop) ...[
            Positioned.fill(
              child: FadeTransition(
                opacity: _mobileMenuScrimOpacity,
                child: GestureDetector(
                  onTap: _closeMobileMenu,
                  child: Semantics(
                    label: 'Cerrar menú de navegación',
                    button: true,
                    child: const ColoredBox(color: AppColors.scrim),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              bottom: 0,
              width: (width * 0.82).clamp(270.0, 340.0),
              child: SlideTransition(
                position: _mobileMenuSlideOffset,
                child: _CustomMobilePanel(
                  currentLocation: widget.currentLocation,
                  onClose: _closeMobileMenu,
                  onNavigate: (loc) async {
                    await _closeMobileMenu();
                    _navigate(loc);
                  },
                ),
              ),
            ),
          ],
          if (_cartPanelVisible) ...[
            Positioned.fill(
              child: FadeTransition(
                opacity: _cartScrimOpacity,
                child: GestureDetector(
                  onTap: cartPanel.close,
                  child: Semantics(
                    label: 'Cerrar panel de carrito',
                    button: true,
                    child: const ColoredBox(color: AppColors.scrim),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              bottom: 0,
              width: width < AppBreakpoints.tabletMin ? width : 430,
              child: SlideTransition(
                position: _cartSlideOffset,
                child: _CartSlideOverPanel(
                  onClose: cartPanel.close,
                  onNavigate: (loc) {
                    cartPanel.close();
                    _navigate(loc);
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StorefrontHeader extends StatelessWidget {
  final String currentLocation;
  final bool isDesktop;
  final bool transparentOverHero;
  final bool searchOpen;
  final List<Producto> allProducts;
  final VoidCallback onOpenMobileMenu;
  final ValueChanged<String> onNavigate;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenSearch;
  final VoidCallback onCloseSearch;
  final ValueChanged<String> onSubmitSearch;
  final ValueChanged<Producto> onSelectProduct;

  const _StorefrontHeader({
    required this.currentLocation,
    required this.isDesktop,
    required this.transparentOverHero,
    required this.searchOpen,
    required this.allProducts,
    required this.onOpenMobileMenu,
    required this.onNavigate,
    required this.onOpenCart,
    required this.onOpenSearch,
    required this.onCloseSearch,
    required this.onSubmitSearch,
    required this.onSelectProduct,
  });

  bool _isActive(String path) {
    if (path == '/') return currentLocation == '/';
    return currentLocation.startsWith(path);
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final cartCount = context.select<CartViewModel, int>((vm) => vm.cantidad);
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.component,
    );
    final onDark = transparentOverHero;
    final fg = onDark ? Colors.white : AppColors.textPrimary;
    final fgMuted = onDark
        ? Colors.white.withValues(alpha: 0.85)
        : AppColors.textSecondary;
    final hoverFg = onDark ? AppColors.accent : AppColors.accent;

    final navItems = <_NavEntry>[
      _NavEntry(
        label: 'Inicio',
        active: _isActive('/'),
        onTap: () => onNavigate('/'),
      ),
      _NavEntry(
        label: 'Catálogo',
        active: _isActive('/catalogo') || _isActive('/producto'),
        onTap: () => onNavigate('/catalogo'),
      ),
      _NavEntry(
        label: 'Contacto',
        active: _isActive('/contacto') || _isActive('/soporte'),
        onTap: () => onNavigate('/contacto'),
      ),
      if (authVM.isAdmin)
        _NavEntry(
          label: 'Admin',
          active: _isActive('/admin'),
          onTap: () => onNavigate('/admin'),
        ),
    ];

    return Material(
      color: Colors.transparent,
      elevation: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedPadding(
        duration: duration,
        curve: StorefrontMotionTokens.curveOut,
        padding: EdgeInsets.only(
          top: onDark ? (isDesktop ? 24 : 16) : 0,
          left: onDark ? (isDesktop ? 32 : 20) : 0,
          right: onDark ? (isDesktop ? 32 : 20) : 0,
        ),
        child: AnimatedContainer(
          duration: duration,
          curve: StorefrontMotionTokens.curveOut,
          height: isDesktop ? 80 : 68,
          decoration: BoxDecoration(
            color: onDark ? Colors.transparent : AppColors.surface,
            border: Border(
              bottom: BorderSide(
                color: onDark ? Colors.transparent : AppColors.border,
              ),
            ),
          ),
          child: AppMaxWidthContainer(
            padding: EdgeInsets.symmetric(
              horizontal: onDark
                  ? (isDesktop ? 40 : 12)
                  : AppBreakpoints.horizontalPadding(
                      MediaQuery.sizeOf(context).width,
                    ),
            ),
            child: Row(
              children: [
                if (!isDesktop) ...[
                  StorefrontIconButton(
                    icon: Icons.menu,
                    size: 24,
                    color: fg,
                    hoverColor: hoverFg,
                    tooltip: 'Menú',
                    onPressed: onOpenMobileMenu,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Flexible(
                  child: _BrandWordmark(
                    isDesktop: isDesktop,
                    color: fg,
                    onTap: () => onNavigate('/'),
                  ),
                ),
                if (isDesktop) ...[
                  const Spacer(),
                  _SlidingNavLinks(
                    items: navItems,
                    textColor: fgMuted,
                    activeColor: fg,
                    indicatorColor: AppColors.accent,
                  ),
                  const Spacer(),
                ] else
                  const Spacer(),
                StorefrontSearch(
                  isOpen: searchOpen,
                  isDesktop: isDesktop,
                  onDark: onDark,
                  allProducts: allProducts,
                  onOpen: onOpenSearch,
                  onClose: onCloseSearch,
                  onSubmitQuery: onSubmitSearch,
                  onSelectProduct: onSelectProduct,
                ),
                  if (isDesktop) ...[
                    const SizedBox(width: AppSpacing.xs),
                    StorefrontIconButton(
                      icon: _isActive('/favoritos')
                          ? Icons.favorite
                          : Icons.favorite_border,
                      tooltip: 'Favoritos',
                      color: _isActive('/favoritos') ? AppColors.accent : fg,
                      hoverColor: onDark ? AppColors.background : AppColors.accent,
                      hoverScale: StorefrontMotionTokens.maxHoverScale,
                      onPressed: () => onNavigate('/favoritos'),
                    ),
                  ],
                  const SizedBox(width: AppSpacing.xs),
                  StorefrontIconButton(
                    icon: Icons.shopping_bag_outlined,
                    tooltip: 'Carrito de cotización',
                    color: fg,
                    hoverColor: hoverFg,
                    hoverTranslateY: -StorefrontMotionTokens.subtleOffset,
                    badgeCount: cartCount,
                    onPressed: onOpenCart,
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
            duration: StorefrontMotionTokens.effective(
              context,
              StorefrontMotionTokens.component,
            ),
            curve: StorefrontMotionTokens.curveOut,
            child: !isDesktop && searchOpen
                ? StorefrontMobileSearchBar(
                    allProducts: allProducts,
                    onClose: onCloseSearch,
                    onSubmitQuery: onSubmitSearch,
                    onSelectProduct: onSelectProduct,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _NavEntry {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavEntry({
    required this.label,
    required this.active,
    required this.onTap,
  });
}

class _SlidingNavLinks extends StatefulWidget {
  final List<_NavEntry> items;
  final Color textColor;
  final Color activeColor;
  final Color indicatorColor;

  const _SlidingNavLinks({
    required this.items,
    required this.textColor,
    required this.activeColor,
    required this.indicatorColor,
  });

  @override
  State<_SlidingNavLinks> createState() => _SlidingNavLinksState();
}

class _SlidingNavLinksState extends State<_SlidingNavLinks> {
  final _stackKey = GlobalKey();
  late List<GlobalKey> _itemKeys;
  int? _hoveredIndex;
  double _indicatorLeft = 0;
  double _indicatorWidth = 0;
  bool _hasLayout = false;

  @override
  void initState() {
    super.initState();
    _itemKeys = List.generate(widget.items.length, (_) => GlobalKey());
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicator());
  }

  @override
  void didUpdateWidget(covariant _SlidingNavLinks oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _itemKeys = List.generate(widget.items.length, (_) => GlobalKey());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicator());
  }

  int get _targetIndex {
    if (_hoveredIndex != null && _hoveredIndex! < widget.items.length) {
      return _hoveredIndex!;
    }
    final activeIdx = widget.items.indexWhere((e) => e.active);
    return activeIdx >= 0 ? activeIdx : 0;
  }

  void _updateIndicator() {
    if (!mounted || widget.items.isEmpty) return;
    final stackBox =
        _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final targetBox =
        _itemKeys[_targetIndex].currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null ||
        targetBox == null ||
        !stackBox.attached ||
        !targetBox.attached) {
      return;
    }
    final offset =
        targetBox.localToGlobal(Offset.zero, ancestor: stackBox);
    if (_indicatorLeft != offset.dx ||
        _indicatorWidth != targetBox.size.width ||
        !_hasLayout) {
      setState(() {
        _indicatorLeft = offset.dx;
        _indicatorWidth = targetBox.size.width;
        _hasLayout = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.component,
    );

    return Stack(
      key: _stackKey,
      clipBehavior: Clip.none,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.items.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.xl),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) {
                  setState(() => _hoveredIndex = i);
                  _updateIndicator();
                },
                onExit: (_) {
                  setState(() => _hoveredIndex = null);
                  _updateIndicator();
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.items[i].onTap,
                  child: Container(
                    key: _itemKeys[i],
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: AnimatedDefaultTextStyle(
                      duration: duration,
                      curve: StorefrontMotionTokens.curveOut,
                      style: AppTypography.ui(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        height: 1.2,
                        color: (widget.items[i].active || _hoveredIndex == i)
                            ? widget.activeColor
                            : widget.textColor,
                      ),
                      child: Text(widget.items[i].label),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        if (_hasLayout)
          AnimatedPositioned(
            duration: duration,
            curve: StorefrontMotionTokens.curveOut,
            left: _indicatorLeft,
            bottom: 0,
            width: _indicatorWidth,
            height: 2.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.indicatorColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}

class _BrandWordmark extends StatefulWidget {
  final bool isDesktop;
  final Color color;
  final VoidCallback onTap;

  const _BrandWordmark({
    required this.isDesktop,
    required this.color,
    required this.onTap,
  });

  @override
  State<_BrandWordmark> createState() => _BrandWordmarkState();
}

class _BrandWordmarkState extends State<_BrandWordmark> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.micro,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: FocusableActionDetector(
        onShowFocusHighlight: (v) => setState(() => _focused = v),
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
          child: Semantics(
            header: true,
            button: true,
            label: 'Carpintería Chavarría, ir al inicio',
            child: AnimatedOpacity(
              duration: duration,
              curve: StorefrontMotionTokens.curveOut,
              opacity: _hovered ? 0.72 : 1.0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: _focused ? AppColors.primary : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    Container(
                      width: widget.isDesktop ? 30 : 24,
                      height: widget.isDesktop ? 30 : 24,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'C',
                        style: AppTypography.ui(
                          fontSize: widget.isDesktop ? 17 : 14,
                          fontWeight: FontWeight.w700,
                          height: 1,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CARPINTERÍA',
                          style: AppTypography.ui(
                            fontSize: widget.isDesktop ? 9.5 : 8.5,
                            fontWeight: FontWeight.w500,
                            height: 1,
                            letterSpacing: 1.6,
                            color: widget.color.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'CHAVARRÍA',
                          maxLines: 1,
                          style: AppTypography.ui(
                            fontSize: widget.isDesktop ? 20 : 16,
                            fontWeight: FontWeight.w600,
                            height: 1,
                            letterSpacing: -0.4,
                            color: widget.color,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomMobilePanel extends StatelessWidget {
  final String currentLocation;
  final VoidCallback onClose;
  final ValueChanged<String> onNavigate;

  const _CustomMobilePanel({
    required this.currentLocation,
    required this.onClose,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();

    return Material(
      color: AppColors.background,
      elevation: 0,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Column(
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
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CHAVARRÍA',
                            style: AppTypography.editorial(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            authVM.isAuthenticated
                                ? authVM.displayName
                                : 'Carpintería y muebles',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StorefrontIconButton(
                      icon: Icons.close,
                      tooltip: 'Cerrar menú (Esc)',
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  children: [
                    _MobilePanelLink(
                      icon: Icons.home_outlined,
                      label: 'Inicio',
                      selected: currentLocation == '/',
                      onTap: () => onNavigate('/'),
                    ),
                    _MobilePanelLink(
                      icon: Icons.grid_view_outlined,
                      label: 'Catálogo',
                      selected: currentLocation.startsWith('/catalogo'),
                      onTap: () => onNavigate('/catalogo'),
                    ),
                    _MobilePanelLink(
                      icon: Icons.favorite_border,
                      label: 'Favoritos',
                      selected: currentLocation == '/favoritos',
                      onTap: () => onNavigate('/favoritos'),
                    ),
                    _MobilePanelLink(
                      icon: Icons.mail_outline,
                      label: 'Contacto',
                      selected: currentLocation == '/contacto' ||
                          currentLocation == '/soporte',
                      onTap: () => onNavigate('/contacto'),
                    ),
                    if (authVM.isAdmin) ...[
                      const Divider(height: AppSpacing.lg),
                      _MobilePanelLink(
                        icon: Icons.admin_panel_settings_outlined,
                        label: 'Panel Admin',
                        selected: currentLocation == '/admin',
                        onTap: () => onNavigate('/admin'),
                      ),
                    ],
                  ],
                ),
              ),
              if (authVM.isAuthenticated)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: AppSecondaryButton(
                    label: 'Cerrar sesión admin',
                    icon: Icons.logout,
                    expand: true,
                    onPressed: () async {
                      onClose();
                      await context.read<AuthViewModel>().logout();
                      if (context.mounted) {
                        context.go('/');
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobilePanelLink extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MobilePanelLink({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_MobilePanelLink> createState() => _MobilePanelLinkState();
}

class _MobilePanelLinkState extends State<_MobilePanelLink> {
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
          color: widget.selected || _hovered
              ? AppColors.surfaceSecondary.withValues(alpha: 0.45)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm + 2,
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 21,
                color: widget.selected
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                widget.label,
                style: AppTypography.ui(
                  fontSize: 15,
                  fontWeight:
                      widget.selected ? FontWeight.w600 : FontWeight.w400,
                  color: widget.selected
                      ? AppColors.primary
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartSlideOverPanel extends StatelessWidget {
  final VoidCallback onClose;
  final ValueChanged<String> onNavigate;

  const _CartSlideOverPanel({
    required this.onClose,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final cartVM = context.watch<CartViewModel>();
    final items = cartVM.items.where((i) => i.stock > 0).toList();
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.surface,
      elevation: 0,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tu cotización', style: textTheme.headlineSmall),
                          Text(
                            '${cartVM.cantidad} ${cartVM.cantidad == 1 ? 'producto' : 'productos'}',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StorefrontIconButton(
                      icon: Icons.close,
                      tooltip: 'Cerrar carrito (Esc)',
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.shopping_bag_outlined,
                              size: 36,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Tu lista de cotización está vacía',
                              style: textTheme.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Explora nuestro catálogo y agrega piezas para solicitar una cotización personalizada.',
                              style: textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            StorefrontActionButton(
                              label: 'Explorar catálogo',
                              showArrow: true,
                              onPressed: () => onNavigate('/catalogo'),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: AppSpacing.lg),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 68,
                                height: 68,
                                color: AppColors.surfaceSecondary,
                                child: item.imagenUrl.isNotEmpty
                                    ? Image.network(
                                        item.imagenUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                          Icons.chair_outlined,
                                          color: AppColors.primary,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.chair_outlined,
                                        color: AppColors.primary,
                                      ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.nombre,
                                      style: textTheme.titleSmall,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: AppSpacing.xxs),
                                    Text(
                                      '\$${item.precio.toStringAsFixed(2)} c/u',
                                      style: textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _MiniQtyButton(
                                          icon: Icons.remove,
                                          enabled: item.cantidad > 1,
                                          onTap: () => cartVM
                                              .decrementarCantidadItem(
                                            item.productoId,
                                          ),
                                        ),
                                        SizedBox(
                                          width: 28,
                                          child: Center(
                                            child: Text(
                                              '${item.cantidad}',
                                              style: AppTypography.ui(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                        _MiniQtyButton(
                                          icon: Icons.add,
                                          enabled: item.cantidad < item.stock,
                                          onTap: () => cartVM
                                              .incrementarCantidadItem(
                                            item.productoId,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  StorefrontIconButton(
                                    icon: Icons.delete_outline,
                                    size: 20,
                                    color: AppColors.textMuted,
                                    hoverColor: AppColors.error,
                                    tooltip: 'Eliminar',
                                    onPressed: () =>
                                        cartVM.eliminarItemDeCarrito(item.id),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '\$${item.total.toStringAsFixed(2)}',
                                    style: textTheme.titleSmall?.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
              ),
              if (items.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Subtotal estimado', style: textTheme.titleSmall),
                          Text(
                            '\$${cartVM.total.toStringAsFixed(2)}',
                            style: textTheme.headlineSmall?.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      StorefrontActionButton(
                        label: 'Solicitar cotización',
                        showArrow: true,
                        expand: true,
                        onPressed: () => onNavigate('/cotizar'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Center(
                        child: StorefrontActionButton(
                          label: 'Ver resumen completo',
                          variant: StorefrontButtonVariant.link,
                          onPressed: () => onNavigate('/carrito'),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}


class _MiniQtyButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _MiniQtyButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Icon(
            icon,
            size: 13,
            color: enabled ? AppColors.textPrimary : AppColors.borderStrong,
          ),
        ),
      ),
    );
  }
}
