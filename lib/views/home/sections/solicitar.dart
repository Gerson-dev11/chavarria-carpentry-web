import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_footer.dart';
import 'package:final_project/core/widgets/storefront_reveal.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Página editorial de Contacto sin ListTiles ni iconos multicolores.
class SoporteClientePage extends StatelessWidget {
  const SoporteClientePage({super.key});

  Future<void> _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'carpinteriachavarria@gmail.com',
      query:
          'subject=Consulta%20Carpinter%C3%ADa%20Chavarr%C3%ADa&body=Hola,%20me%20gustar%C3%ADa%20consultar%20sobre...',
    );
    await launchUrl(emailUri);
  }

  Future<void> _launchWhatsApp() async {
    const phoneNumber = '50322304976';
    final Uri whatsappUri = Uri.parse('https://wa.me/$phoneNumber');
    await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
  }

  Future<void> _launchPhone() async {
    await launchUrl(Uri.parse('tel:+50322304976'));
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

    final infoColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contacto',
          style: AppTypography.editorial(
            fontSize: isDesktop ? 52 : (isMobile ? 36 : 44),
            fontWeight: FontWeight.w400,
            height: 1.06,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            'Atendemos consultas sobre piezas del catálogo, maderas disponibles, entregas y proyectos en carpintería directamente desde nuestro taller.',
            style: AppTypography.ui(
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.65,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const Divider(height: 1, color: AppColors.border),
        _ContactRow(
          label: 'Correo electrónico',
          value: 'carpinteriachavarria@gmail.com',
          actionLabel: 'Escribir correo',
          onTap: _launchEmail,
        ),
        const Divider(height: 1, color: AppColors.border),
        _ContactRow(
          label: 'WhatsApp',
          value: '+503 2230-4976',
          actionLabel: 'Abrir conversación',
          onTap: _launchWhatsApp,
        ),
        const Divider(height: 1, color: AppColors.border),
        _ContactRow(
          label: 'Teléfono',
          value: '+503 2230-4976',
          actionLabel: 'Llamar al taller',
          onTap: _launchPhone,
        ),
        const Divider(height: 1, color: AppColors.border),
        const _ContactRow(
          label: 'Dirección del taller',
          value: 'Ruta Militar, Colonia San Francisco, San Miguel.',
        ),
        const Divider(height: 1, color: AppColors.border),
      ],
    );

    final photoColumn = StorefrontImageReveal(
      child: AspectRatio(
        aspectRatio: isDesktop ? 4 / 5 : 16 / 10,
        child: Container(
          color: AppColors.surfaceSecondary,
          child: Image.asset(
            'assets/images/home3.png',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );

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
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: infoColumn),
                        const SizedBox(width: 72),
                        Expanded(
                          flex: 5,
                          child: Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.md),
                            child: photoColumn,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        infoColumn,
                        const SizedBox(height: AppSpacing.xl),
                        photoColumn,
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

class _ContactRow extends StatefulWidget {
  final String label;
  final String value;
  final String? actionLabel;
  final VoidCallback? onTap;

  const _ContactRow({
    required this.label,
    required this.value,
    this.actionLabel,
    this.onTap,
  });

  @override
  State<_ContactRow> createState() => _ContactRowState();
}

class _ContactRowState extends State<_ContactRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null;
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label.toUpperCase(),
                  style: AppTypography.ui(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.4,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.value,
                  style: AppTypography.ui(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                    color: _hovered && interactive
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (interactive && widget.actionLabel != null) ...[
            const SizedBox(width: AppSpacing.md),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.actionLabel!,
                  style: AppTypography.ui(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _hovered ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward,
                  size: 15,
                  color: _hovered ? AppColors.primary : AppColors.textSecondary,
                ),
              ],
            ),
          ],
        ],
      ),
    );

    if (!interactive) return content;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: content,
      ),
    );
  }
}
