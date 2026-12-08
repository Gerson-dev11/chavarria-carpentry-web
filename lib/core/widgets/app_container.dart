import 'package:final_project/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Contenedor centrado con ancho máximo de 1440px y márgenes adaptativos.
class AppMaxWidthContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const AppMaxWidthContainer({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.maxContentWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = AppBreakpoints.horizontalPadding(width);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: horizontal),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}
