import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Contenedor fotográfico con zoom sutil al pasar el cursor sin mover el layout.
class StorefrontHoverZoomImage extends StatelessWidget {
  final String? networkUrl;
  final String? assetPath;
  final bool hovered;
  final BoxFit fit;
  final double zoomScale;
  final Widget? fallback;

  const StorefrontHoverZoomImage({
    super.key,
    this.networkUrl,
    this.assetPath,
    this.hovered = false,
    this.fit = BoxFit.cover,
    this.zoomScale = 1.045,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final reducedMotion = StorefrontMotionTokens.isReducedMotion(context);
    final duration = StorefrontMotionTokens.effective(
      context,
      StorefrontMotionTokens.panel,
    );

    final Widget image;
    if (networkUrl != null && networkUrl!.isNotEmpty) {
      image = Image.network(
        networkUrl!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _buildFallback(),
      );
    } else if (assetPath != null && assetPath!.isNotEmpty) {
      image = Image.asset(
        assetPath!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _buildFallback(),
      );
    } else {
      image = _buildFallback();
    }

    return ClipRect(
      child: ColoredBox(
        color: AppColors.surfaceSecondary,
        child: AnimatedScale(
          scale: !reducedMotion && hovered
              ? zoomScale.clamp(1.0, StorefrontMotionTokens.maxHoverScale)
              : 1.0,
          duration: duration,
          curve: StorefrontMotionTokens.curveOut,
          child: image,
        ),
      ),
    );
  }

  Widget _buildFallback() {
    if (assetPath != null && assetPath!.isNotEmpty && networkUrl != null) {
      return Image.asset(
        assetPath!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
      );
    }
    return fallback ??
        const Center(
          child: Icon(
            Icons.chair_outlined,
            size: 32,
            color: AppColors.textMuted,
          ),
        );
  }
}
