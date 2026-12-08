import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_reveal.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeStatementSection extends StatelessWidget {
  const HomeStatementSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= AppBreakpoints.desktopMin;
    final isTablet = width >= AppBreakpoints.tabletMin && !isDesktop;

    return ColoredBox(
      color: AppColors.background,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: isDesktop ? 84 : 56,
        ),
        child: AppMaxWidthContainer(
          child: isDesktop
              ? const Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _StatementText(isDesktop: true, isTablet: false),
                    ),
                    SizedBox(width: 56),
                    Expanded(
                      flex: 7,
                      child: _StatementPhoto(height: 440),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StatementText(isDesktop: false, isTablet: isTablet),
                    const SizedBox(height: 32),
                    _StatementPhoto(height: isTablet ? 360 : 280),
                  ],
                ),
        ),
      ),
    );
  }
}

class _StatementText extends StatelessWidget {
  final bool isDesktop;
  final bool isTablet;

  const _StatementText({
    required this.isDesktop,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final titleSize = isDesktop ? 46.0 : (isTablet ? 38.0 : 32.0);

    return StorefrontReveal(
      offsetY: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: AppTypography.display(
                fontSize: titleSize,
                fontWeight: FontWeight.w600,
                height: 1.08,
                letterSpacing: -1.2,
                color: AppColors.textPrimary,
              ),
              children: const [
                TextSpan(text: 'Diseño que se adapta a '),
                TextSpan(
                  text: 'tu espacio.',
                  style: TextStyle(color: AppColors.accent),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(
              'Muebles funcionales, sólidos y duraderos, fabricados en San Miguel con maderas seleccionadas y acabados de carpintería contemporánea.',
              style: AppTypography.ui(
                fontSize: isDesktop ? 16 : 15,
                fontWeight: FontWeight.w400,
                height: 1.6,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _TextArrowLink(
            label: 'Ver colección completa',
            onTap: () => context.go('/catalogo'),
          ),
        ],
      ),
    );
  }
}

class _StatementPhoto extends StatelessWidget {
  final double height;

  const _StatementPhoto({required this.height});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: StorefrontImageReveal(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Image.asset(
            'assets/images/home2.png',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class _TextArrowLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _TextArrowLink({
    required this.label,
    required this.onTap,
  });

  @override
  State<_TextArrowLink> createState() => _TextArrowLinkState();
}

class _TextArrowLinkState extends State<_TextArrowLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.component,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedDefaultTextStyle(
              duration: duration,
              style: AppTypography.ui(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: _hovered ? AppColors.accentHover : AppColors.textPrimary,
              ),
              child: Text(widget.label),
            ),
            const SizedBox(width: 8),
            AnimatedSlide(
              duration: duration,
              curve: StorefrontMotionTokens.curveOut,
              offset: _hovered ? const Offset(0.2, 0) : Offset.zero,
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: _hovered ? AppColors.accentHover : AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
