import 'package:final_project/core/widgets/storefront_footer.dart';
import 'package:flutter/material.dart';

/// Delegación al footer editorial compartido para evitar duplicación
/// mientras se migran las pantallas restantes en UI-04 a UI-07.
class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return const StorefrontFooter();
  }
}
