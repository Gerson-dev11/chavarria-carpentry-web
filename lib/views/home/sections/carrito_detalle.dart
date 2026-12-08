import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_action_button.dart';
import 'package:final_project/core/widgets/storefront_footer.dart';
import 'package:final_project/core/widgets/storefront_icon_button.dart';
import 'package:final_project/data/models/carrito.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Página editorial de resumen de carrito de cotización.
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cartVM = context.watch<CartViewModel>();
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

    final items = cartVM.items;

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
                  Text(
                    'Tu cotización',
                    style: AppTypography.editorial(
                      fontSize: isDesktop ? 48 : (isMobile ? 34 : 40),
                      fontWeight: FontWeight.w400,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${cartVM.cantidad} ${cartVM.cantidad == 1 ? 'pieza seleccionada' : 'piezas seleccionadas'}',
                    style: AppTypography.ui(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: AppSpacing.xl),
                  if (items.isEmpty)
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
                              'Tu lista de cotización está vacía.',
                              style: AppTypography.editorial(
                                fontSize: 30,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Explora nuestro catálogo y agrega las piezas que deseas cotizar con nuestro taller.',
                              style: AppTypography.ui(
                                fontSize: 14.5,
                                color: AppColors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            StorefrontActionButton(
                              label: 'Explorar catálogo',
                              showArrow: true,
                              onPressed: () => context.go('/catalogo'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: _CartItemsList(items: items),
                        ),
                        const SizedBox(width: 56),
                        Expanded(
                          flex: 4,
                          child: _CartSummaryBox(cartVM: cartVM),
                        ),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _CartItemsList(items: items),
                        const SizedBox(height: AppSpacing.xl),
                        _CartSummaryBox(cartVM: cartVM),
                      ],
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

class _CartItemsList extends StatelessWidget {
  final List<CartItem> items;

  const _CartItemsList({required this.items});

  @override
  Widget build(BuildContext context) {
    final cartVM = context.read<CartViewModel>();
    return Column(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          _CartItemRow(
            item: items[i],
            onIncrement: () =>
                cartVM.incrementarCantidadItem(items[i].productoId),
            onDecrement: () =>
                cartVM.decrementarCantidadItem(items[i].productoId),
            onRemove: () => cartVM.eliminarItemDeCarrito(items[i].id),
          ),
          if (i < items.length - 1)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Divider(height: 1, color: AppColors.border),
            ),
        ],
      ],
    );
  }
}

class _CartItemRow extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const _CartItemRow({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => context.go('/producto/${item.productoId}'),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Container(
              width: 104,
              height: 78,
              color: AppColors.surfaceSecondary,
              child: item.imagenUrl.isNotEmpty
                  ? Image.network(
                      item.imagenUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.chair_outlined,
                        color: AppColors.primary,
                      ),
                    )
                  : const Icon(Icons.chair_outlined, color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.go('/producto/${item.productoId}'),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Text(
                    item.nombre,
                    style: AppTypography.ui(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\$${item.precio.toStringAsFixed(2)} c/u',
                style: AppTypography.ui(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _QtyControl(
                    icon: Icons.remove,
                    enabled: item.cantidad > 1,
                    onTap: onDecrement,
                  ),
                  SizedBox(
                    width: 34,
                    child: Center(
                      child: Text(
                        '${item.cantidad}',
                        style: AppTypography.ui(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  _QtyControl(
                    icon: Icons.add,
                    enabled: item.cantidad < item.stock,
                    onTap: onIncrement,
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
              size: 19,
              color: AppColors.textMuted,
              hoverColor: AppColors.error,
              tooltip: 'Eliminar pieza',
              onPressed: onRemove,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '\$${item.total.toStringAsFixed(2)}',
              style: AppTypography.ui(
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QtyControl extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _QtyControl({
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
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Icon(
            icon,
            size: 14,
            color: enabled ? AppColors.textPrimary : AppColors.borderStrong,
          ),
        ),
      ),
    );
  }
}

class _CartSummaryBox extends StatelessWidget {
  final CartViewModel cartVM;

  const _CartSummaryBox({required this.cartVM});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Resumen de cotización',
            style: AppTypography.editorial(
              fontSize: 26,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Piezas (${cartVM.cantidad})',
                style: AppTypography.ui(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '\$${cartVM.subtotal.toStringAsFixed(2)}',
                style: AppTypography.ui(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total estimado',
                style: AppTypography.ui(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '\$${cartVM.total.toStringAsFixed(2)}',
                style: AppTypography.editorial(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          StorefrontActionButton(
            label: 'Solicitar cotización',
            showArrow: true,
            expand: true,
            onPressed: () => context.go('/cotizar'),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Sin pagos en línea. Nuestro taller confirmará disponibilidad, acabado y entrega directamente contigo.',
            style: AppTypography.ui(
              fontSize: 12.5,
              color: AppColors.textMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
