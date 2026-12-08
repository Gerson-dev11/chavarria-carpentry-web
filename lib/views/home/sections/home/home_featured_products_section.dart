import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/app_skeleton.dart';
import 'package:final_project/core/widgets/storefront_action_button.dart';
import 'package:final_project/core/widgets/storefront_nav_link.dart';
import 'package:final_project/core/widgets/storefront_product_tile.dart';
import 'package:final_project/core/widgets/storefront_reveal.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Sección 4: Productos destacados con ritmo editorial variado
/// (dos piezas protagonistas de gran formato + fila secundaria equilibrada).
class HomeFeaturedProductsSection extends StatefulWidget {
  const HomeFeaturedProductsSection({super.key});

  @override
  State<HomeFeaturedProductsSection> createState() =>
      _HomeFeaturedProductsSectionState();
}

class _HomeFeaturedProductsSectionState
    extends State<HomeFeaturedProductsSection> {
  bool _onlyDiscounts = false;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

    final allAvailable =
        vm.todosLosProductos.where((p) => p.estaDisponible).toList();
    final filtered = _onlyDiscounts
        ? allAvailable.where((p) => p.porcentajeDescuento > 0).toList()
        : allAvailable;
    final displayed = filtered.take(6).toList();

    return Container(
      color: AppColors.background,
      child: AppMaxWidthContainer(
        padding: EdgeInsets.symmetric(
          horizontal: AppBreakpoints.horizontalPadding(width),
          vertical: isDesktop ? 104 : (isMobile ? 56 : 76),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StorefrontReveal(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                runSpacing: AppSpacing.md,
                spacing: AppSpacing.xl,
                children: [
                  Text(
                    'Piezas destacadas',
                    style: AppTypography.editorial(
                      fontSize: isDesktop ? 42 : (isMobile ? 30 : 36),
                      fontWeight: FontWeight.w400,
                      height: 1.1,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StorefrontNavLink(
                        label: 'Todas',
                        active: !_onlyDiscounts,
                        onTap: () => setState(() => _onlyDiscounts = false),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      StorefrontNavLink(
                        label: 'Con descuento',
                        active: _onlyDiscounts,
                        onTap: () => setState(() => _onlyDiscounts = true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: isMobile ? AppSpacing.lg : AppSpacing.xxl),
            if (vm.isLoading)
              const Row(
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: AppSkeletonBox(
                        height: double.infinity,
                        borderRadius: 0,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.xl),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: AppSkeletonBox(
                        height: double.infinity,
                        borderRadius: 0,
                      ),
                    ),
                  ),
                ],
              )
            else if (displayed.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _onlyDiscounts
                          ? 'Por ahora no hay piezas con descuento disponibles.'
                          : 'No hay piezas disponibles en este momento.',
                      style: AppTypography.ui(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (_onlyDiscounts) ...[
                      const SizedBox(height: AppSpacing.md),
                      StorefrontActionButton(
                        label: 'Ver todas las piezas',
                        variant: StorefrontButtonVariant.link,
                        showArrow: true,
                        onPressed: () => setState(() => _onlyDiscounts = false),
                      ),
                    ],
                  ],
                ),
              )
            else if (isDesktop)
              Column(
                children: [
                  // Fila superior: 2 piezas protagonistas de gran formato (16:10)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StorefrontReveal(
                          child: StorefrontProductTile(
                            producto: displayed[0],
                            aspectRatio: 16 / 10,
                          ),
                        ),
                      ),
                      if (displayed.length > 1) ...[
                        const SizedBox(width: AppSpacing.xl),
                        Expanded(
                          child: StorefrontReveal(
                            delay: const Duration(milliseconds: 60),
                            child: StorefrontProductTile(
                              producto: displayed[1],
                              aspectRatio: 16 / 10,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (displayed.length > 2) ...[
                    const SizedBox(height: AppSpacing.xxl),
                    // Fila secundaria: hasta 4 piezas equilibradas (4:3)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 2; i < displayed.length; i++) ...[
                          Expanded(
                            child: StorefrontReveal(
                              delay: Duration(milliseconds: (i - 2) * 50),
                              child: StorefrontProductTile(
                                producto: displayed[i],
                                aspectRatio: 4 / 3,
                              ),
                            ),
                          ),
                          if (i < displayed.length - 1)
                            const SizedBox(width: AppSpacing.lg),
                        ],
                      ],
                    ),
                  ],
                ],
              )
            else if (isMobile)
              // Móvil: columna única fotográfica generosa (sin miniaturas apretadas)
              Column(
                children: [
                  for (int i = 0; i < displayed.length; i++) ...[
                    StorefrontReveal(
                      offsetY: 10,
                      child: StorefrontProductTile(
                        producto: displayed[i],
                        aspectRatio: 16 / 10,
                      ),
                    ),
                    if (i < displayed.length - 1)
                      const SizedBox(height: AppSpacing.xl),
                  ],
                ],
              )
            else
              // Tablet: 2 columnas limpias
              Column(
                children: [
                  for (int row = 0; row < displayed.length; row += 2) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: StorefrontProductTile(
                            producto: displayed[row],
                            aspectRatio: 4 / 3,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: row + 1 < displayed.length
                              ? StorefrontProductTile(
                                  producto: displayed[row + 1],
                                  aspectRatio: 4 / 3,
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                    if (row + 2 < displayed.length)
                      const SizedBox(height: AppSpacing.xl),
                  ],
                ],
              ),
            SizedBox(height: isMobile ? AppSpacing.xl : AppSpacing.xxl),
            StorefrontActionButton(
              label: 'Ver catálogo completo',
              variant: StorefrontButtonVariant.link,
              showArrow: true,
              onPressed: () => context.go('/catalogo'),
            ),
          ],
        ),
      ),
    );
  }
}
