import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/widgets/app_buttons.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Página 404 integrada en el sistema de diseño y layout persistente.
class NotFoundPage extends StatelessWidget {
  final String? attemptedLocation;

  const NotFoundPage({
    super.key,
    this.attemptedLocation,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: AppMaxWidthContainer(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xxxl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: const Icon(
                    Icons.explore_off_outlined,
                    size: 36,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  '404',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.accent,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Página no encontrada',
                  style: textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  attemptedLocation != null && attemptedLocation!.isNotEmpty
                      ? 'No encontramos la ruta "$attemptedLocation". Es posible que el enlace haya cambiado o no exista.'
                      : 'La página que buscas no existe o fue movida.',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    AppPrimaryButton(
                      label: 'Volver al inicio',
                      icon: Icons.home_outlined,
                      onPressed: () => context.go('/'),
                    ),
                    AppSecondaryButton(
                      label: 'Explorar catálogo',
                      icon: Icons.grid_view_outlined,
                      onPressed: () => context.go('/catalogo'),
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
