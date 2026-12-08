import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

enum AppBadgeTone { neutral, accent, success, warning, error }

/// Etiqueta compacta para categorías, descuentos y disponibilidad.
class AppBadge extends StatelessWidget {
  final String label;
  final AppBadgeTone tone;

  const AppBadge({
    super.key,
    required this.label,
    this.tone = AppBadgeTone.neutral,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (tone) {
      AppBadgeTone.neutral => (
          AppColors.surfaceSecondary,
          AppColors.textPrimary,
          AppColors.border,
        ),
      AppBadgeTone.accent => (
          AppColors.accentSoft,
          AppColors.accentHover,
          AppColors.accent.withValues(alpha: 0.35),
        ),
      AppBadgeTone.success => (
          AppColors.successSoft,
          AppColors.success,
          AppColors.success.withValues(alpha: 0.3),
        ),
      AppBadgeTone.warning => (
          AppColors.warningSoft,
          AppColors.warning,
          AppColors.warning.withValues(alpha: 0.3),
        ),
      AppBadgeTone.error => (
          AppColors.errorSoft,
          AppColors.error,
          AppColors.error.withValues(alpha: 0.3),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs + 2,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
