import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// Footer editorial compartido del StorefrontShell.
class StorefrontFooter extends StatelessWidget {
  const StorefrontFooter({super.key});

  static Future<void> _launchExternal(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = AppBreakpoints.isMobile(width);
    final isTablet = AppBreakpoints.isTablet(width);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surfaceSecondary,
        border: Border(top: BorderSide(color: AppColors.borderStrong)),
      ),
      child: AppMaxWidthContainer(
        padding: EdgeInsets.symmetric(
          horizontal: AppBreakpoints.horizontalPadding(width),
          vertical: isMobile ? AppSpacing.xl : AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isMobile)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _IdentityColumn(onLaunch: _launchExternal),
                  const SizedBox(height: AppSpacing.xl),
                  _NavColumn(
                    title: 'Tienda',
                    links: [
                      _FooterLinkData('Inicio', () => context.go('/')),
                      _FooterLinkData(
                          'Catálogo', () => context.go('/catalogo')),
                      _FooterLinkData(
                          'Favoritos', () => context.go('/favoritos')),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _NavColumn(
                    title: 'Atención al cliente',
                    links: [
                      _FooterLinkData('Contacto', () => context.go('/contacto')),
                      _FooterLinkData('Términos y condiciones',
                          () => context.go('/terminos')),
                      _FooterLinkData(
                        'carpinteriachavarria@gmail.com',
                        () => _launchExternal(
                            'mailto:carpinteriachavarria@gmail.com'),
                      ),
                      _FooterLinkData(
                        '+503 2230-4976',
                        () => _launchExternal('tel:+50322304976'),
                      ),
                    ],
                  ),
                ],
              )
            else if (isTablet)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        flex: 5,
                        child: _IdentityColumn(onLaunch: _launchExternal),
                      ),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(
                        flex: 3,
                        child: _NavColumn(
                          title: 'Tienda',
                          links: [
                            _FooterLinkData('Inicio', () => context.go('/')),
                            _FooterLinkData(
                                'Catálogo', () => context.go('/catalogo')),
                            _FooterLinkData(
                                'Favoritos', () => context.go('/favoritos')),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        flex: 3,
                        child: _NavColumn(
                          title: 'Atención al cliente',
                          links: [
                            _FooterLinkData(
                                'Contacto', () => context.go('/contacto')),
                            _FooterLinkData('Términos y condiciones',
                                () => context.go('/terminos')),
                            _FooterLinkData(
                              'carpinteriachavarria@gmail.com',
                              () => _launchExternal(
                                  'mailto:carpinteriachavarria@gmail.com'),
                            ),
                            _FooterLinkData(
                              '+503 2230-4976',
                              () => _launchExternal('tel:+50322304976'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    flex: 4,
                    child: _IdentityColumn(onLaunch: _launchExternal),
                  ),
                  const SizedBox(width: AppSpacing.xxl),
                  Expanded(
                    flex: 2,
                    child: _NavColumn(
                      title: 'Tienda',
                      links: [
                        _FooterLinkData('Inicio', () => context.go('/')),
                        _FooterLinkData(
                            'Catálogo', () => context.go('/catalogo')),
                        _FooterLinkData(
                            'Favoritos', () => context.go('/favoritos')),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(
                    flex: 3,
                    child: _NavColumn(
                      title: 'Atención al cliente',
                      links: [
                        _FooterLinkData(
                            'Contacto', () => context.go('/contacto')),
                        _FooterLinkData('Términos y condiciones',
                            () => context.go('/terminos')),
                        _FooterLinkData(
                          'carpinteriachavarria@gmail.com',
                          () => _launchExternal(
                              'mailto:carpinteriachavarria@gmail.com'),
                        ),
                        _FooterLinkData(
                          '+503 2230-4976',
                          () => _launchExternal('tel:+50322304976'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.xl),
            const Divider(color: AppColors.borderStrong, height: 1),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  '2008 – 2026 © Carpintería Chavarría S.A. de C.V. Todos los derechos reservados.',
                  style: AppTypography.ui(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  'Ruta Militar, Colonia San Francisco, San Miguel.',
                  style: AppTypography.ui(
                    fontSize: 12,
                    color: AppColors.textSecondary,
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

class _IdentityColumn extends StatelessWidget {
  final Future<void> Function(String) onLaunch;

  const _IdentityColumn({required this.onLaunch});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CHAVARRÍA',
          style: AppTypography.editorial(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.8,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Carpintería Chavarría S.A. de C.V.\nFabricación de muebles en madera para hogar y oficina en San Miguel.',
          style: AppTypography.ui(
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.55,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            StorefrontIconButton(
              icon: FontAwesomeIcons.facebookF,
              size: 16,
              tooltip: 'Facebook',
              color: AppColors.textPrimary,
              hoverColor: AppColors.primary,
              onPressed: () => onLaunch('https://facebook.com'),
            ),
            const SizedBox(width: AppSpacing.xs),
            StorefrontIconButton(
              icon: FontAwesomeIcons.instagram,
              size: 17,
              tooltip: 'Instagram',
              color: AppColors.textPrimary,
              hoverColor: AppColors.primary,
              onPressed: () => onLaunch('https://instagram.com'),
            ),
            const SizedBox(width: AppSpacing.xs),
            StorefrontIconButton(
              icon: FontAwesomeIcons.whatsapp,
              size: 17,
              tooltip: 'WhatsApp',
              color: AppColors.textPrimary,
              hoverColor: AppColors.primary,
              onPressed: () => onLaunch('https://wa.me/50322304976'),
            ),
          ],
        ),
      ],
    );
  }
}

class _FooterLinkData {
  final String label;
  final VoidCallback onTap;
  const _FooterLinkData(this.label, this.onTap);
}

class _NavColumn extends StatelessWidget {
  final String title;
  final List<_FooterLinkData> links;

  const _NavColumn({
    required this.title,
    required this.links,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTypography.ui(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        for (final link in links) ...[
          _FooterLinkItem(label: link.label, onTap: link.onTap),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}

class _FooterLinkItem extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLinkItem({
    required this.label,
    required this.onTap,
  });

  @override
  State<_FooterLinkItem> createState() => _FooterLinkItemState();
}

class _FooterLinkItemState extends State<_FooterLinkItem> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final active = _hovered || _focused;
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.micro,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: FocusableActionDetector(
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Semantics(
            link: true,
            label: widget.label,
            child: AnimatedDefaultTextStyle(
              duration: duration,
              curve: StorefrontMotionTokens.curveOut,
              style: AppTypography.ui(
                fontSize: 13.5,
                color: active ? AppColors.primary : AppColors.textSecondary,
                height: 1.45,
              ).copyWith(
                decoration:
                    active ? TextDecoration.underline : TextDecoration.none,
                decorationColor: AppColors.primary,
              ),
              child: Text(widget.label),
            ),
          ),
        ),
      ),
    );
  }
}
