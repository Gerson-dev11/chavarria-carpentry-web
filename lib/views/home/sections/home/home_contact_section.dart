import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_action_button.dart';
import 'package:final_project/core/widgets/storefront_reveal.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Sección 8: Invitación sobria a contacto y cotización directa antes del Footer.
class HomeContactSection extends StatelessWidget {
  const HomeContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

    return Container(
      color: AppColors.background,
      child: StorefrontReveal(
        child: AppMaxWidthContainer(
          padding: EdgeInsets.symmetric(
            horizontal: AppBreakpoints.horizontalPadding(width),
            vertical: isDesktop ? 96 : (isMobile ? 56 : 72),
          ),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 7,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¿Tienes un proyecto o medida especial?',
                            style: AppTypography.editorial(
                              fontSize: 44,
                              fontWeight: FontWeight.w400,
                              height: 1.08,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: Text(
                              'Cotiza directamente con nuestro taller en San Miguel o escríbenos por WhatsApp para asesorarte en maderas y dimensiones.',
                              style: AppTypography.ui(
                                fontSize: 15,
                                color: AppColors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxl),
                    Expanded(
                      flex: 5,
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Wrap(
                          spacing: AppSpacing.xl,
                          runSpacing: AppSpacing.md,
                          children: [
                            StorefrontActionButton(
                              label: 'Solicitar cotización',
                              variant: StorefrontButtonVariant.link,
                              showArrow: true,
                              onPressed: () => context.go('/soporte'),
                            ),
                            StorefrontActionButton(
                              label: 'Explorar catálogo',
                              variant: StorefrontButtonVariant.link,
                              showArrow: true,
                              onPressed: () => context.go('/catalogo'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¿Tienes un proyecto o medida especial?',
                      style: AppTypography.editorial(
                        fontSize: isMobile ? 30 : 36,
                        fontWeight: FontWeight.w400,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Cotiza directamente con nuestro taller en San Miguel o escríbenos por WhatsApp para asesorarte en maderas y dimensiones.',
                      style: AppTypography.ui(
                        fontSize: 14.5,
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.xl,
                      runSpacing: AppSpacing.md,
                      children: [
                        StorefrontActionButton(
                          label: 'Solicitar cotización',
                          variant: StorefrontButtonVariant.link,
                          showArrow: true,
                          onPressed: () => context.go('/soporte'),
                        ),
                        StorefrontActionButton(
                          label: 'Explorar catálogo',
                          variant: StorefrontButtonVariant.link,
                          showArrow: true,
                          onPressed: () => context.go('/catalogo'),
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
