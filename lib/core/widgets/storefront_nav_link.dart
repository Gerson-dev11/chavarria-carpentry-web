import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Enlace de navegación horizontal con subrayado animado de izquierda a derecha.
class StorefrontNavLink extends StatefulWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  final Color? textColor;
  final Color? activeColor;
  final Color? lineColor;

  const StorefrontNavLink({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.textColor,
    this.activeColor,
    this.lineColor,
  });

  @override
  State<StorefrontNavLink> createState() => _StorefrontNavLinkState();
}

class _StorefrontNavLinkState extends State<StorefrontNavLink> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.micro,
    );
    final showLine = widget.active || _hovered || _focused;
    final baseText = widget.textColor ?? AppColors.textSecondary;
    final activeText = widget.activeColor ?? AppColors.textPrimary;
    final textColor = widget.active || _hovered || _focused ? activeText : baseText;
    final lineColor = widget.active
        ? (widget.lineColor ?? AppColors.primary)
        : (widget.lineColor?.withValues(alpha: 0.6) ?? AppColors.borderStrong);

    return MouseRegion(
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
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: Semantics(
            link: true,
            selected: widget.active,
            label: widget.label,
            child: AnimatedOpacity(
              duration: duration,
              opacity: _pressed ? 0.7 : 1.0,
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.xs,
                      bottom: AppSpacing.xs + 2,
                      left: 2,
                      right: 2,
                    ),
                    child: AnimatedDefaultTextStyle(
                      duration: duration,
                      curve: StorefrontMotionTokens.curveOut,
                      style: AppTypography.ui(
                        fontSize: 15,
                        fontWeight:
                            widget.active ? FontWeight.w600 : FontWeight.w400,
                        color: textColor,
                        letterSpacing: 0.15,
                      ),
                      child: Text(widget.label),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 1.5,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AnimatedFractionallySizedBox(
                        duration: duration,
                        curve: StorefrontMotionTokens.curveOut,
                        widthFactor: showLine ? 1.0 : 0.0,
                        heightFactor: 1.0,
                        child: ColoredBox(color: lineColor),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
