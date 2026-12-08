import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_footer.dart';
import 'package:flutter/material.dart';

/// Página editorial de Términos y Condiciones con ancho de lectura controlado
/// y contenido legal íntegro.
class TermsAndConditionsPage extends StatelessWidget {
  const TermsAndConditionsPage({super.key});

  static const _sections = [
    (
      '1. Introducción',
      'Bienvenido/a a Carpintería Chavarría. Estos Términos y Condiciones regulan el acceso y uso de nuestros servicios, productos y plataforma. Al realizar una solicitud de pedido o cotización, aceptas estos términos.',
    ),
    (
      '2. Sobre nosotros',
      'Carpintería Chavarría fabrica muebles personalizados, realiza restauración de madera y ofrece servicios de carpintería con más de 15 años de experiencia.',
    ),
    (
      '3. Servicios ofrecidos',
      '• Muebles personalizados\n• Restauración\n• Venta de productos terminados\n• Instalación y entregas',
    ),
    (
      '4. Pedidos y cotizaciones',
      'Las solicitudes registradas desde el catálogo web generan una cotización inicial en estado "Pendiente de confirmación", la cual se coordina directamente con el cliente antes de iniciar producción o entrega.',
    ),
    (
      '5. Plazos de entrega',
      'Los plazos se informan al confirmar el pedido. Puede haber demoras externas por materiales o clima.',
    ),
    (
      '6. Garantía',
      '6 meses por defectos de fabricación; no incluye mal uso o daños por clima.',
    ),
    (
      '7. Protección de datos',
      'Tus datos se usan solo para gestionar solicitudes y pedidos, cumpliendo las políticas de seguridad vigentes.',
    ),
    (
      'Contacto',
      'Email: carpinteriachavarria@gmail.com\nWhatsApp: +503 2230-4976\nDirección: Ruta Militar, Colonia San Francisco, San Miguel.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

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
                isDesktop ? 96 : AppSpacing.xxl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 740),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Términos y condiciones',
                      style: AppTypography.editorial(
                        fontSize: isDesktop ? 48 : (isMobile ? 34 : 40),
                        fontWeight: FontWeight.w400,
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Carpintería Chavarría · Última actualización: 2026',
                      style: AppTypography.ui(
                        fontSize: 13.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: AppSpacing.xl),
                    for (int i = 0; i < _sections.length; i++) ...[
                      Text(
                        _sections[i].$1,
                        style: AppTypography.editorial(
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs + 2),
                      Text(
                        _sections[i].$2,
                        style: AppTypography.ui(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                          height: 1.7,
                        ),
                      ),
                      if (i < _sections.length - 1)
                        const SizedBox(height: AppSpacing.xl),
                    ],
                  ],
                ),
              ),
            ),
            const StorefrontFooter(),
          ],
        ),
      ),
    );
  }
}
