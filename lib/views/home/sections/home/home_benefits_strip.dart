import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_reveal.dart';
import 'package:flutter/material.dart';

/// Sección 7: Beneficios comerciales en banda tipográfica arquitectónica,
/// sin círculos, cuadrados decorativos ni tarjetas.
class HomeBenefitsStrip extends StatelessWidget {
  const HomeBenefitsStrip({super.key});

  static const _items = [
    ('01', 'Hecho a mano', 'Fabricación directa en nuestro taller de San Miguel'),
    ('02', 'Envío coordinado', 'Entrega cuidadosa a tu hogar u oficina'),
    ('03', 'Diseños propios', 'Proporciones sobrias pensadas para durar'),
    ('04', 'Garantía de 1 año', 'Respaldo directo de Carpintería Chavarría'),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.border),
        ),
      ),
      child: StorefrontReveal(
        offsetY: 8,
        child: AppMaxWidthContainer(
          padding: EdgeInsets.symmetric(
            horizontal: AppBreakpoints.horizontalPadding(width),
            vertical: isDesktop ? AppSpacing.xxl : AppSpacing.xl,
          ),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < _items.length; i++) ...[
                      Expanded(
                        child: _BenefitColumn(
                          number: _items[i].$1,
                          title: _items[i].$2,
                          subtitle: _items[i].$3,
                        ),
                      ),
                      if (i < _items.length - 1)
                        const SizedBox(width: AppSpacing.xl),
                    ],
                  ],
                )
              : isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < _items.length; i++) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            child: _BenefitColumn(
                              number: _items[i].$1,
                              title: _items[i].$2,
                              subtitle: _items[i].$3,
                            ),
                          ),
                          if (i < _items.length - 1)
                            const Divider(height: 1, color: AppColors.border),
                        ],
                      ],
                    )
                  : Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _BenefitColumn(
                                number: _items[0].$1,
                                title: _items[0].$2,
                                subtitle: _items[0].$3,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xl),
                            Expanded(
                              child: _BenefitColumn(
                                number: _items[1].$1,
                                title: _items[1].$2,
                                subtitle: _items[1].$3,
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: AppSpacing.lg),
                          child: Divider(height: 1, color: AppColors.border),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _BenefitColumn(
                                number: _items[2].$1,
                                title: _items[2].$2,
                                subtitle: _items[2].$3,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xl),
                            Expanded(
                              child: _BenefitColumn(
                                number: _items[3].$1,
                                title: _items[3].$2,
                                subtitle: _items[3].$3,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}

class _BenefitColumn extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;

  const _BenefitColumn({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: AppTypography.ui(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          title,
          style: AppTypography.editorial(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            height: 1.15,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: AppTypography.ui(
            fontSize: 13.5,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
