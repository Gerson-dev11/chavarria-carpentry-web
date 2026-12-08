import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/storefront_tooltip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Botón de icono editorial sin ripple, splash ni overlay circular de Material.
class StorefrontIconButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color color;
  final Color hoverColor;
  final double size;
  final double hoverScale;
  final double hoverTranslateY;
  final int? badgeCount;
  final String? semanticsLabel;

  const StorefrontIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color = AppColors.textPrimary,
    this.hoverColor = AppColors.primary,
    this.size = 22,
    this.hoverScale = 1.0,
    this.hoverTranslateY = 0.0,
    this.badgeCount,
    this.semanticsLabel,
  });

  @override
  State<StorefrontIconButton> createState() => _StorefrontIconButtonState();
}

class _StorefrontIconButtonState extends State<StorefrontIconButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  void _trigger() => widget.onPressed();

  @override
  Widget build(BuildContext context) {
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.micro,
    );
    final reducedMotion = StorefrontMotionTokens.isReducedMotion(context);

    final activeColor = _hovered || _focused ? widget.hoverColor : widget.color;
    final clampedScale = widget.hoverScale.clamp(
      1.0,
      StorefrontMotionTokens.maxHoverScale,
    );
    final scale = reducedMotion
        ? 1.0
        : (_pressed ? 0.94 : (_hovered ? clampedScale : 1.0));
    final translateY = reducedMotion
        ? 0.0
        : (_hovered && !_pressed ? widget.hoverTranslateY : 0.0);

    final count = widget.badgeCount ?? 0;

    final content = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: FocusableActionDetector(
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _trigger();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: _trigger,
          child: Semantics(
            button: true,
            label: widget.semanticsLabel ?? widget.tooltip,
            child: AnimatedContainer(
              duration: duration,
              curve: StorefrontMotionTokens.curveOut,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: _focused ? AppColors.primary : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: AnimatedContainer(
                duration: duration,
                curve: StorefrontMotionTokens.curveOut,
                transform: Matrix4.translationValues(0, translateY, 0),
                child: AnimatedScale(
                  scale: scale,
                  duration: duration,
                  curve: StorefrontMotionTokens.curveOut,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, size: widget.size, color: activeColor),
                      if (widget.badgeCount != null && count > 0) ...[
                        const SizedBox(width: 4),
                        AnimatedSwitcher(
                          duration: duration,
                          switchInCurve: StorefrontMotionTokens.curveOut,
                          switchOutCurve: StorefrontMotionTokens.curveOut,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.25),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: Text(
                            '$count',
                            key: ValueKey<int>(count),
                            style: AppTypography.ui(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return StorefrontTooltip(
      message: widget.tooltip,
      child: content,
    );
  }
}
