import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_hover_zoom_image.dart';
import 'package:final_project/core/widgets/storefront_reveal.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _CollectionEntry {
  final String name;
  final String? networkImage;
  final String fallbackAsset;
  final int count;

  const _CollectionEntry({
    required this.name,
    required this.fallbackAsset,
    required this.count,
    this.networkImage,
  });
}

/// Sección 3: Índice editorial interactivo de colecciones con fotografía
/// protagonista de gran formato (sin bento grid ni tarjetas repetitivas).
class HomeCategoriesSection extends StatefulWidget {
  const HomeCategoriesSection({super.key});

  @override
  State<HomeCategoriesSection> createState() => _HomeCategoriesSectionState();
}

class _HomeCategoriesSectionState extends State<HomeCategoriesSection> {
  int _activeIndex = 0;

  static const List<String> _defaultOrder = [
    'Comedor',
    'Sala de estar',
    'Dormitorio',
    'Oficina',
    'Almacenamiento',
    'Exterior',
  ];

  static const List<String> _fallbackAssets = [
    'assets/images/home1.png',
    'assets/images/home2.png',
    'assets/images/home3.png',
    'assets/images/home4.png',
    'assets/images/home2.png',
    'assets/images/home3.png',
  ];

  List<_CollectionEntry> _resolveCollections(ProductViewModel vm) {
    final names = vm.obtenerCategorias();
    final ordered = names.isNotEmpty ? names : _defaultOrder;

    return List<_CollectionEntry>.generate(ordered.length, (i) {
      final name = ordered[i];
      String? img;
      int count = 0;
      for (final p in vm.todosLosProductos) {
        if ((p.nombreCategoria ?? '').toLowerCase() == name.toLowerCase()) {
          count++;
          if (img == null && p.urlImagen != null && p.urlImagen!.isNotEmpty) {
            img = p.urlImagen;
          }
        }
      }
      return _CollectionEntry(
        name: name,
        networkImage: img,
        fallbackAsset: _fallbackAssets[i % _fallbackAssets.length],
        count: count,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    final collections = _resolveCollections(vm);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

    final safeIndex = _activeIndex.clamp(0, collections.length - 1);
    final activeCollection = collections[safeIndex];

    return Container(
      width: double.infinity,
      color: AppColors.surfaceSecondary,
      child: AppMaxWidthContainer(
        padding: EdgeInsets.symmetric(
          horizontal: AppBreakpoints.horizontalPadding(width),
          vertical: isDesktop ? 96 : (isMobile ? 56 : 72),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StorefrontReveal(
              child: Text(
                'Colecciones de mobiliario',
                style: AppTypography.editorial(
                  fontSize: isDesktop ? 42 : (isMobile ? 30 : 36),
                  fontWeight: FontWeight.w400,
                  height: 1.1,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(height: isMobile ? AppSpacing.lg : AppSpacing.xxl),
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 56),
                      child: Column(
                        children: [
                          const Divider(height: 1, color: AppColors.borderStrong),
                          for (int i = 0; i < collections.length; i++) ...[
                            _CollectionIndexRow(
                              index: i,
                              entry: collections[i],
                              active: i == safeIndex,
                              onHover: () {
                                if (_activeIndex != i) {
                                  setState(() => _activeIndex = i);
                                }
                              },
                              onTap: () => context.go(
                                '/catalogo?categoria=${Uri.encodeComponent(collections[i].name)}',
                              ),
                            ),
                            const Divider(
                              height: 1,
                              color: AppColors.borderStrong,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 7,
                    child: GestureDetector(
                      onTap: () => context.go(
                        '/catalogo?categoria=${Uri.encodeComponent(activeCollection.name)}',
                      ),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 500,
                              width: double.infinity,
                              child: AnimatedSwitcher(
                                duration: StorefrontMotionTokens.effective(
                                  context,
                                  StorefrontMotionTokens.panel,
                                ),
                                switchInCurve: StorefrontMotionTokens.curveOut,
                                switchOutCurve: StorefrontMotionTokens.curveOut,
                                child: StorefrontHoverZoomImage(
                                  key: ValueKey<String>(activeCollection.name),
                                  networkUrl: activeCollection.networkImage,
                                  assetPath: activeCollection.fallbackAsset,
                                  hovered: false,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  activeCollection.name,
                                  style: AppTypography.ui(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  activeCollection.count > 0
                                      ? '${activeCollection.count} ${activeCollection.count == 1 ? 'pieza disponible' : 'piezas disponibles'}'
                                      : 'Ver colección',
                                  style: AppTypography.ui(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              // Móvil y tablet: lista editorial vertical con foto panorámica + línea divisoria
              Column(
                children: [
                  for (int i = 0; i < collections.length; i++) ...[
                    _MobileCollectionRow(
                      entry: collections[i],
                      onTap: () => context.go(
                        '/catalogo?categoria=${Uri.encodeComponent(collections[i].name)}',
                      ),
                    ),
                    if (i < collections.length - 1)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                        child: Divider(height: 1, color: AppColors.borderStrong),
                      ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _CollectionIndexRow extends StatefulWidget {
  final int index;
  final _CollectionEntry entry;
  final bool active;
  final VoidCallback onHover;
  final VoidCallback onTap;

  const _CollectionIndexRow({
    required this.index,
    required this.entry,
    required this.active,
    required this.onHover,
    required this.onTap,
  });

  @override
  State<_CollectionIndexRow> createState() => _CollectionIndexRowState();
}

class _CollectionIndexRowState extends State<_CollectionIndexRow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.active || _focused;
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.micro,
    );
    final reducedMotion = StorefrontMotionTokens.isReducedMotion(context);
    final shift = !reducedMotion && highlighted ? 8.0 : 0.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => widget.onHover(),
      child: FocusableActionDetector(
        onShowFocusHighlight: (v) {
          setState(() => _focused = v);
          if (v) widget.onHover();
        },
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
            link: true,
            label: 'Colección ${widget.entry.name}',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: Text(
                      '0${widget.index + 1}',
                      style: AppTypography.ui(
                        fontSize: 12,
                        color: highlighted
                            ? AppColors.primary
                            : AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: AnimatedContainer(
                      duration: duration,
                      curve: StorefrontMotionTokens.curveOut,
                      transform: Matrix4.translationValues(shift, 0, 0),
                      child: Text(
                        widget.entry.name,
                        style: AppTypography.editorial(
                          fontSize: 30,
                          fontWeight:
                              highlighted ? FontWeight.w500 : FontWeight.w400,
                          color: highlighted
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                  AnimatedOpacity(
                    duration: duration,
                    opacity: highlighted ? 1.0 : 0.0,
                    child: const Icon(
                      Icons.arrow_forward,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileCollectionRow extends StatelessWidget {
  final _CollectionEntry entry;
  final VoidCallback onTap;

  const _MobileCollectionRow({
    required this.entry,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(
            width: 112,
            height: 76,
            child: StorefrontHoverZoomImage(
              networkUrl: entry.networkImage,
              assetPath: entry.fallbackAsset,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: AppTypography.editorial(
                    fontSize: 24,
                    fontWeight: FontWeight.w400,
                    height: 1.1,
                  ),
                ),
                if (entry.count > 0) ...[
                  const SizedBox(height: 3),
                  Text(
                    '${entry.count} ${entry.count == 1 ? 'pieza' : 'piezas'}',
                    style: AppTypography.ui(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
