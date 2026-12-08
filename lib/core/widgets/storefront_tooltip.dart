import 'dart:async';
import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Tooltip editorial personalizado sin apariencia nativa de Material.
class StorefrontTooltip extends StatefulWidget {
  final String message;
  final Widget child;
  final double verticalOffset;

  const StorefrontTooltip({
    super.key,
    required this.message,
    required this.child,
    this.verticalOffset = 8,
  });

  @override
  State<StorefrontTooltip> createState() => _StorefrontTooltipState();
}

class _StorefrontTooltipState extends State<StorefrontTooltip>
    with SingleTickerProviderStateMixin {
  final OverlayPortalController _overlayController = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  Timer? _showTimer;
  late final AnimationController _animController;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: StorefrontMotionTokens.micro,
    );
    _opacity = CurvedAnimation(
      parent: _animController,
      curve: StorefrontMotionTokens.curveOut,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.15),
      end: Offset.zero,
    ).animate(_opacity);
  }

  @override
  void dispose() {
    _showTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _scheduleShow() {
    if (widget.message.isEmpty) return;
    _showTimer?.cancel();
    _showTimer = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      _animController.duration =
          StorefrontMotionTokens.effective(context, StorefrontMotionTokens.micro);
      if (!_overlayController.isShowing) {
        _overlayController.show();
      }
      _animController.forward(from: 0);
    });
  }

  void _hide() {
    _showTimer?.cancel();
    if (_overlayController.isShowing) {
      _animController.stop();
      _overlayController.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: OverlayPortal(
        controller: _overlayController,
        overlayChildBuilder: (context) {
          return Positioned(
            width: 220,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomCenter,
              followerAnchor: Alignment.topCenter,
              offset: Offset(0, widget.verticalOffset),
              child: IgnorePointer(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: FadeTransition(
                    opacity: _opacity,
                    child: SlideTransition(
                      position: _slide,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs + 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          widget.message,
                          textAlign: TextAlign.center,
                          style: AppTypography.ui(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.background,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        child: MouseRegion(
          onEnter: (_) => _scheduleShow(),
          onExit: (_) => _hide(),
          child: Listener(
            onPointerDown: (_) => _hide(),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
