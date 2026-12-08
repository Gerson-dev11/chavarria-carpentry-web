import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/storefront_reveal.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeHeroSection extends StatefulWidget {
  const HomeHeroSection({super.key});

  @override
  State<HomeHeroSection> createState() => _HomeHeroSectionState();
}

class _HomeHeroSectionState extends State<HomeHeroSection> {
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _entered = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isDesktop = size.width >= AppBreakpoints.desktopMin;
    final isTablet = size.width >= AppBreakpoints.tabletMin && !isDesktop;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final outerHorizontal = isDesktop ? 32.0 : 20.0;
    final outerTop = isDesktop ? 24.0 : 16.0;
    final radius = isDesktop ? 28.0 : 24.0;
    final heroHeight = isDesktop
        ? (size.height * 0.76).clamp(560.0, 760.0)
        : (isTablet ? 560.0 : 540.0);

    final visible = reduceMotion || _entered;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        outerHorizontal,
        outerTop,
        outerHorizontal,
        0,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          height: heroHeight,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Revelado progresivo de la fotografía protagonista
              AnimatedOpacity(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                opacity: visible ? 1 : 0.75,
                child: AnimatedScale(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  scale: visible ? 1.0 : 1.04,
                  child: Image.asset(
                    'assets/images/home1.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                  ),
                ),
              ),
              // Oscurecimiento localizado para legibilidad del texto y Navbar
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: [0.0, 0.45, 0.78, 1.0],
                    colors: [
                      Color.fromRGBO(21, 21, 21, 0.78),
                      Color.fromRGBO(21, 21, 21, 0.48),
                      Color.fromRGBO(21, 21, 21, 0.14),
                      Color.fromRGBO(21, 21, 21, 0.04),
                    ],
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.28, 1.0],
                    colors: [
                      Color.fromRGBO(21, 21, 21, 0.45),
                      Color.fromRGBO(21, 21, 21, 0.08),
                      Color.fromRGBO(21, 21, 21, 0.0),
                    ],
                  ),
                ),
              ),
              // Contenido editorial del Hero con aparición escalonada
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 56 : (isTablet ? 36 : 24),
                  isDesktop ? 120 : 96,
                  isDesktop ? 56 : (isTablet ? 36 : 24),
                  isDesktop ? 56 : 36,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 560 : 460,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StorefrontReveal(
                          delay: const Duration(milliseconds: 60),
                          offsetY: 16,
                          child: Text(
                            'Muebles para vivir mejor.',
                            style: AppTypography.display(
                              fontSize: isDesktop ? 68 : (isTablet ? 52 : 34),
                              fontWeight: FontWeight.w600,
                              height: 1.03,
                              letterSpacing: isDesktop ? -2.0 : -1.2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        StorefrontReveal(
                          delay: const Duration(milliseconds: 140),
                          offsetY: 14,
                          child: Text(
                            'Diseño, calidad y mobiliario para cada rincón de tu hogar.',
                            style: AppTypography.ui(
                              fontSize: isDesktop ? 17 : 15,
                              fontWeight: FontWeight.w400,
                              height: 1.5,
                              color: Colors.white.withValues(alpha: 0.90),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        StorefrontReveal(
                          delay: const Duration(milliseconds: 220),
                          offsetY: 12,
                          child: _HeroPrimaryButton(
                            label: 'Explorar catálogo',
                            onTap: () => context.go('/catalogo'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _HeroPrimaryButton({
    required this.label,
    required this.onTap,
  });

  @override
  State<_HeroPrimaryButton> createState() => _HeroPrimaryButtonState();
}

class _HeroPrimaryButtonState extends State<_HeroPrimaryButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.component,
    );

    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: StorefrontMotionTokens.curveOut,
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: _hovered ? AppColors.accentHover : AppColors.accent,
              borderRadius: BorderRadius.circular(999),
              border: _focused
                  ? Border.all(color: Colors.white, width: 2)
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.ui(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedSlide(
                  duration: duration,
                  curve: StorefrontMotionTokens.curveOut,
                  offset: _hovered ? const Offset(0.22, 0) : Offset.zero,
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
