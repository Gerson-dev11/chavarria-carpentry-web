import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/storefront_reveal.dart';
import 'package:flutter/material.dart';

/// Sección 5: Materiales y proceso artesanal en bloque oscuro de ancho completo
/// con contraste arquitectónico y fotografía edge-to-edge.
class HomeWorkshopSection extends StatelessWidget {
  const HomeWorkshopSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

    final copyBlock = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : AppBreakpoints.horizontalPadding(width),
        vertical: isDesktop ? 72 : AppSpacing.xxl,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StorefrontReveal(
              child: Text(
                'Roble, cedro, pino y teca.',
                style: AppTypography.editorial(
                  fontSize: isDesktop ? 44 : (isMobile ? 32 : 38),
                  fontWeight: FontWeight.w400,
                  height: 1.08,
                  color: AppColors.background,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StorefrontReveal(
              delay: const Duration(milliseconds: 60),
              child: Text(
                'Cada madera responde de forma distinta a la humedad, el peso y el paso del tiempo. Elegimos cada tabla según el destino de la pieza y aplicamos selladores mates que protegen sin ocultar la textura original.',
                style: AppTypography.ui(
                  fontSize: 15,
                  color: AppColors.background.withValues(alpha: 0.78),
                  height: 1.7,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Divider(color: Color(0xFF433F39), height: 1),
            const SizedBox(height: AppSpacing.lg),
            const _ProcessSteps(),
          ],
        ),
      ),
    );

    final photoBlock = StorefrontImageReveal(
      child: Image.asset(
        'assets/images/home2.png',
        fit: BoxFit.cover,
      ),
    );

    return Container(
      width: double.infinity,
      color: AppColors.textPrimary,
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 6,
                  child: SizedBox(height: 580, child: photoBlock),
                ),
                Expanded(
                  flex: 6,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: copyBlock,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: photoBlock,
                ),
                copyBlock,
              ],
            ),
    );
  }
}

class _ProcessSteps extends StatelessWidget {
  const _ProcessSteps();

  static const _steps = [
    ('01', 'Selección de madera', 'Tablas secadas y revisadas en taller'),
    ('02', 'Ensamblaje firme', 'Uniones tradicionales de alta estabilidad'),
    ('03', 'Acabado a mano', 'Lijado fino y sellado protector mate'),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xl,
      runSpacing: AppSpacing.md,
      children: [
        for (final (num, title, desc) in _steps)
          SizedBox(
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  num,
                  style: AppTypography.ui(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: AppTypography.ui(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.background,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: AppTypography.ui(
                    fontSize: 12,
                    color: AppColors.background.withValues(alpha: 0.65),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
