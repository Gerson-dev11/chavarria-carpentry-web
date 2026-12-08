import 'package:final_project/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Revelado fotográfico con máscara sutil y escala controlada (`1.04 -> 1.0`).
class StorefrontImageReveal extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const StorefrontImageReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  @override
  State<StorefrontImageReveal> createState() => _StorefrontImageRevealState();
}

class _StorefrontImageRevealState extends State<StorefrontImageReveal> {
  bool _visible = false;
  final List<ScrollPosition> _positions = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_visible) return;
    if (StorefrontMotionTokens.isReducedMotion(context)) {
      _visible = true;
      return;
    }

    _detach();
    context.visitAncestorElements((element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        final pos = (element.state as ScrollableState).position;
        if (!_positions.contains(pos)) {
          _positions.add(pos);
          pos.addListener(_check);
        }
      }
      return true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _check();
    });
  }

  void _detach() {
    for (final p in _positions) {
      p.removeListener(_check);
    }
    _positions.clear();
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  void _check() {
    if (_visible || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final vh = MediaQuery.sizeOf(context).height;
    if (box.localToGlobal(Offset.zero).dy <= vh * 1.06) {
      _detach();
      if (widget.delay == Duration.zero) {
        setState(() => _visible = true);
      } else {
        Future.delayed(widget.delay, () {
          if (mounted) setState(() => _visible = true);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (StorefrontMotionTokens.isReducedMotion(context)) return widget.child;

    final duration = StorefrontMotionTokens.effective(
      context,
      const Duration(milliseconds: 520),
    );

    return ClipRect(
      child: AnimatedOpacity(
        opacity: _visible ? 1.0 : 0.0,
        duration: duration,
        curve: StorefrontMotionTokens.curveOut,
        child: AnimatedScale(
          scale: _visible ? 1.0 : 1.04,
          duration: duration,
          curve: StorefrontMotionTokens.curveOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Aparición progresiva sutil al entrar en el viewport.
/// Se suscribe al Scrollable desplazable ancestro (ignorando GridViews internos
/// con NeverScrollableScrollPhysics) y respeta movimiento reducido.
class StorefrontReveal extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final double offsetY;

  const StorefrontReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 14,
  });

  @override
  State<StorefrontReveal> createState() => _StorefrontRevealState();
}

class _StorefrontRevealState extends State<StorefrontReveal> {
  bool _visible = false;
  final List<ScrollPosition> _positions = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_visible) return;
    if (StorefrontMotionTokens.isReducedMotion(context)) {
      _visible = true;
      return;
    }

    _detachListeners();
    context.visitAncestorElements((element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        final scrollable = element.state as ScrollableState;
        final pos = scrollable.position;
        if (!_positions.contains(pos)) {
          _positions.add(pos);
          pos.addListener(_checkVisibility);
        }
      }
      return true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkVisibility();
    });
  }

  void _detachListeners() {
    for (final pos in _positions) {
      pos.removeListener(_checkVisibility);
    }
    _positions.clear();
  }

  @override
  void dispose() {
    _detachListeners();
    super.dispose();
  }

  void _checkVisibility() {
    if (_visible || !mounted) return;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.attached) return;

    final viewportHeight = MediaQuery.sizeOf(context).height;
    final top = renderObject.localToGlobal(Offset.zero).dy;

    if (top <= viewportHeight * 1.08) {
      _detachListeners();
      if (widget.delay == Duration.zero) {
        setState(() => _visible = true);
      } else {
        Future.delayed(widget.delay, () {
          if (mounted) setState(() => _visible = true);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = StorefrontMotionTokens.isReducedMotion(context);
    if (reducedMotion) return widget.child;

    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.panel,
    );

    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: duration,
      curve: StorefrontMotionTokens.curveOut,
      child: AnimatedContainer(
        duration: duration,
        curve: StorefrontMotionTokens.curveOut,
        transform: Matrix4.translationValues(
          0,
          _visible ? 0 : widget.offsetY,
          0,
        ),
        child: widget.child,
      ),
    );
  }
}
