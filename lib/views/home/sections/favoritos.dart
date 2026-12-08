import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_action_button.dart';
import 'package:final_project/core/widgets/storefront_footer.dart';
import 'package:final_project/core/widgets/storefront_product_tile.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/favoritos.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Página editorial de favoritos locales, reutilizando StorefrontProductGrid.
class FavoritosPage extends StatelessWidget {
  const FavoritosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final productVM = context.watch<ProductViewModel>();
    final favVM = context.watch<FavoritosViewModel>();
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

    final favoritos = productVM.todosLosProductos
        .where((p) => favVM.isFavorite(p.idProducto))
        .toList();

    return ColoredBox(
      color: AppColors.background,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppMaxWidthContainer(
              padding: EdgeInsets.fromLTRB(
                AppBreakpoints.horizontalPadding(width),
                isMobile ? AppSpacing.lg : AppSpacing.xxl,
                AppBreakpoints.horizontalPadding(width),
                isMobile ? AppSpacing.xxl : AppSpacing.xxxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => context.go('/'),
                          child: Text(
                            'Inicio',
                            style: AppTypography.ui(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '/',
                        style: AppTypography.ui(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Text(
                        'Favoritos',
                        style: AppTypography.ui(
                          fontSize: 12.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: AppSpacing.lg,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Text(
                        'Favoritos',
                        style: AppTypography.editorial(
                          fontSize: isDesktop ? 48 : (isMobile ? 34 : 40),
                          fontWeight: FontWeight.w400,
                          height: 1.08,
                        ),
                      ),
                      Text(
                        '${favoritos.length} ${favoritos.length == 1 ? 'pieza guardada' : 'piezas guardadas'}',
                        style: AppTypography.ui(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: AppSpacing.xl),
                  if (favVM.isLoading || productVM.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  else if (favoritos.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xxxl,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Todavía no has guardado piezas.',
                              style: AppTypography.editorial(
                                fontSize: 30,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Guarda tus muebles favoritos para compararlos más adelante o agregarlos a tu cotización.',
                              style: AppTypography.ui(
                                fontSize: 14.5,
                                color: AppColors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            StorefrontActionButton(
                              label: 'Explorar catálogo',
                              variant: StorefrontButtonVariant.link,
                              showArrow: true,
                              onPressed: () => context.go('/catalogo'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    StorefrontProductGrid(
                      products: favoritos,
                      maxDesktopColumns: 4,
                    ),
                ],
              ),
            ),
            const StorefrontFooter(),
          ],
        ),
      ),
    );
  }
}
