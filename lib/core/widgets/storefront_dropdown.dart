import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class StorefrontDropdownItem {
  final String label;
  final IconData icon;
  final VoidCallback onSelected;
  final bool destructive;
  final bool dividerBefore;

  const StorefrontDropdownItem({
    required this.label,
    required this.icon,
    required this.onSelected,
    this.destructive = false,
    this.dividerBefore = false,
  });
}

/// Menú contextual editorial con aparición progresiva (opacidad + desplazamiento).
class StorefrontDropdown extends StatefulWidget {
  final Widget Function(
    BuildContext context,
    bool isOpen,
    VoidCallback toggle,
  ) anchorBuilder;
  final String? headerTitle;
  final String? headerSubtitle;
  final List<StorefrontDropdownItem> items;
  final double width;

  const StorefrontDropdown({
    super.key,
    required this.anchorBuilder,
    required this.items,
    this.headerTitle,
    this.headerSubtitle,
    this.width = 236,
  });

  @override
  State<StorefrontDropdown> createState() => _StorefrontDropdownState();
}

class _StorefrontDropdownState extends State<StorefrontDropdown>
    with SingleTickerProviderStateMixin {
  final OverlayPortalController _controller = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  late final AnimationController _animController;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  bool get _isOpen => _controller.isShowing;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    _animController = AnimationController(
      vsync: this,
      duration: StorefrontMotionTokens.component,
    );
    _opacity = CurvedAnimation(
      parent: _animController,
      curve: StorefrontMotionTokens.curveOut,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.04),
      end: Offset.zero,
    ).animate(_opacity);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _animController.dispose();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (_isOpen &&
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _close();
      return true;
    }
    return false;
  }

  void _open() {
    _animController.duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.component,
    );
    _controller.show();
    _animController.forward(from: 0);
    setState(() {});
  }

  Future<void> _close() async {
    if (!_isOpen) return;
    _animController.duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.micro,
    );
    await _animController.reverse();
    if (mounted && _controller.isShowing) {
      _controller.hide();
      setState(() {});
    }
  }

  void _toggle() => _isOpen ? _close() : _open();

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: OverlayPortal(
        controller: _controller,
        overlayChildBuilder: (context) {
          return CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): _close,
            },
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _close,
                  ),
                ),
                Positioned(
                  width: widget.width,
                  child: CompositedTransformFollower(
                    link: _layerLink,
                    showWhenUnlinked: false,
                    targetAnchor: Alignment.bottomRight,
                    followerAnchor: Alignment.topRight,
                    offset: const Offset(0, 10),
                    child: FadeTransition(
                      opacity: _opacity,
                      child: SlideTransition(
                        position: _slide,
                        child: Material(
                          color: AppColors.surface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              boxShadow: AppShadows.md,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (widget.headerTitle != null) ...[
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      AppSpacing.md,
                                      AppSpacing.sm + 2,
                                      AppSpacing.md,
                                      AppSpacing.sm + 2,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.headerTitle!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.ui(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (widget.headerSubtitle != null) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            widget.headerSubtitle!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.ui(
                                              fontSize: 12,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const Divider(height: 1),
                                ],
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.xxs,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (final item in widget.items) ...[
                                        if (item.dividerBefore)
                                          const Divider(height: AppSpacing.xs),
                                        _DropdownRow(
                                          item: item,
                                          onTap: () async {
                                            await _close();
                                            item.onSelected();
                                          },
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        child: widget.anchorBuilder(context, _isOpen, _toggle),
      ),
    );
  }
}

class _DropdownRow extends StatefulWidget {
  final StorefrontDropdownItem item;
  final VoidCallback onTap;

  const _DropdownRow({
    required this.item,
    required this.onTap,
  });

  @override
  State<_DropdownRow> createState() => _DropdownRowState();
}

class _DropdownRowState extends State<_DropdownRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final active = _hovered || _focused;
    final fg = widget.item.destructive
        ? AppColors.error
        : (active ? AppColors.primary : AppColors.textPrimary);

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
          child: AnimatedContainer(
            duration: StorefrontMotionTokens.effective(
              context,
              StorefrontMotionTokens.micro,
            ),
            color: active
                ? AppColors.surfaceMuted.withValues(alpha: 0.7)
                : Colors.transparent,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs + 2,
            ),
            child: Row(
              children: [
                Icon(widget.item.icon, size: 18, color: fg),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    widget.item.label,
                    style: AppTypography.ui(
                      fontSize: 14,
                      fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                      color: fg,
                    ),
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
