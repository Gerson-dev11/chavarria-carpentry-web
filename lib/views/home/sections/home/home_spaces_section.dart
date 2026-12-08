import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_reveal.dart';
import 'package:flutter/material.dart';

/// Sección 6: Galería editorial asimétrica de ambientes y piezas en madera.
class HomeSpacesSection extends StatelessWidget {
  const HomeSpacesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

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
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Text(
                  'Espacios construidos alrededor de la madera natural.',
                  style: AppTypography.editorial(
                    fontSize: isDesktop ? 40 : (isMobile ? 28 : 34),
                    fontWeight: FontWeight.w400,
                    height: 1.15,
                  ),
                ),
              ),
            ),
            SizedBox(height: isMobile ? AppSpacing.lg : AppSpacing.xxl),
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: StorefrontImageReveal(
                      child: AspectRatio(
                        aspectRatio: 16 / 10,
                        child: Image.asset(
                          'assets/images/home3.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 56),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StorefrontImageReveal(
                            delay: const Duration(milliseconds: 80),
                            child: AspectRatio(
                              aspectRatio: 4 / 3,
                              child: Image.asset(
                                'assets/images/home1.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Proporciones limpias para comedores, dormitorios y oficinas con luz natural.',
                            style: AppTypography.ui(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StorefrontImageReveal(
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: Image.asset(
                        'assets/images/home3.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Proporciones limpias para comedores, dormitorios y oficinas con luz natural.',
                    style: AppTypography.ui(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
