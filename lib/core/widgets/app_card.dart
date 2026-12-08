import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Tarjeta editorial reutilizable con soporte de hover, focus y tap.
class AppSurfaceCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final bool selected;

  const AppSurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.backgroundColor,
    this.selected = false,
  });

  @override
  State<AppSurfaceCard> createState() => _AppSurfaceCardState();
}

class _AppSurfaceCardState extends State<AppSurfaceCard> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null;
    final borderColor = widget.selected || _focused
        ? AppColors.primary
        : (_hovered ? AppColors.borderStrong : AppColors.border);

    final container = AnimatedContainer(
      duration: AppDurations.effective(context, AppDurations.fast),
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: borderColor,
          width: widget.selected || _focused ? 1.5 : 1,
        ),
        boxShadow: _hovered && interactive ? AppShadows.md : AppShadows.sm,
      ),
      padding: widget.padding,
      child: widget.child,
    );

    if (!interactive) return container;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Focus(
        onFocusChange: (value) => setState(() => _focused = value),
        child: GestureDetector(
          onTap: widget.onTap,
          child: container,
        ),
      ),
    );
  }
}
