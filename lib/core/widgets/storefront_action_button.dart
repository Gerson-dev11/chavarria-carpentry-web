import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum StorefrontButtonVariant { primary, outline, link }

/// Botón/enlace editorial sin splash ni overlays predeterminados de Material.
class StorefrontActionButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final StorefrontButtonVariant variant;
  final bool showArrow;
  final bool expand;
  final bool isLoading;

  const StorefrontActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = StorefrontButtonVariant.primary,
    this.showArrow = false,
    this.expand = false,
    this.isLoading = false,
  });

  @override
  State<StorefrontActionButton> createState() => _StorefrontActionButtonState();
}

class _StorefrontActionButtonState extends State<StorefrontActionButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.micro,
    );
    final reducedMotion = StorefrontMotionTokens.isReducedMotion(context);
    final arrowShift =
        !reducedMotion && _hovered && enabled ? StorefrontMotionTokens.subtleOffset : 0.0;

    final Widget inner;

    if (widget.variant == StorefrontButtonVariant.link) {
      final color = !enabled
          ? AppColors.textMuted
          : (_hovered || _focused ? AppColors.primary : AppColors.textPrimary);
      inner = Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.label,
                  style: AppTypography.ui(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                    letterSpacing: 0.2,
                  ),
                ),
                if (widget.showArrow) ...[
                  const SizedBox(width: 6),
                  AnimatedContainer(
                    duration: duration,
                    curve: StorefrontMotionTokens.curveOut,
                    transform: Matrix4.translationValues(arrowShift, 0, 0),
                    child: Icon(Icons.arrow_forward, size: 16, color: color),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 1.2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: duration,
                curve: StorefrontMotionTokens.curveOut,
                widthFactor: _hovered || _focused ? 1.0 : 0.35,
                heightFactor: 1.0,
                child: ColoredBox(
                  color: _hovered || _focused
                      ? AppColors.primary
                      : AppColors.borderStrong,
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      final isPrimary = widget.variant == StorefrontButtonVariant.primary;
      final bgColor = !enabled
          ? AppColors.border
          : isPrimary
              ? (_pressed
                  ? AppColors.primaryPressed
                  : (_hovered ? AppColors.primaryHover : AppColors.primary))
              : (_hovered
                  ? AppColors.surfaceSecondary.withValues(alpha: 0.65)
                  : Colors.transparent);
      final fgColor = !enabled
          ? AppColors.textMuted
          : (isPrimary ? AppColors.onPrimary : AppColors.textPrimary);
      final borderColor = _focused
          ? AppColors.textPrimary
          : (isPrimary ? Colors.transparent : AppColors.textPrimary);

      inner = AnimatedContainer(
        duration: duration,
        curve: StorefrontMotionTokens.curveOut,
        width: widget.expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm + 2,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: borderColor,
            width: _focused ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.isLoading) ...[
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  color: fgColor,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.ui(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: fgColor,
                  letterSpacing: 0.35,
                ),
              ),
            ),
            if (widget.showArrow && !widget.isLoading) ...[
              const SizedBox(width: AppSpacing.xs),
              AnimatedContainer(
                duration: duration,
                curve: StorefrontMotionTokens.curveOut,
                transform: Matrix4.translationValues(arrowShift, 0, 0),
                child: Icon(Icons.arrow_forward, size: 16, color: fgColor),
              ),
            ],
          ],
        ),
      );
    }

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: FocusableActionDetector(
        enabled: enabled,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTap: enabled ? widget.onPressed : null,
          child: Semantics(
            button: true,
            enabled: enabled,
            label: widget.label,
            child: inner,
          ),
        ),
      ),
    );
  }
}
