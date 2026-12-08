import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/widgets/storefront_footer.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/views/home/sections/home/home_benefits_strip.dart';
import 'package:final_project/views/home/sections/home/home_categories_section.dart';
import 'package:final_project/views/home/sections/home/home_contact_section.dart';
import 'package:final_project/views/home/sections/home/home_featured_products_section.dart';
import 'package:final_project/views/home/sections/home/home_hero_section.dart';
import 'package:final_project/views/home/sections/home/home_spaces_section.dart';
import 'package:final_project/views/home/sections/home/home_statement_section.dart';
import 'package:final_project/views/home/sections/home/home_workshop_section.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<ProductViewModel>().limpiarBusqueda();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      for (final path in const [
        'assets/images/home1.png',
        'assets/images/home2.png',
        'assets/images/home3.png',
        'assets/images/home4.png',
      ]) {
        precacheImage(AssetImage(path), context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.background,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeHeroSection(),
            HomeStatementSection(),
            HomeCategoriesSection(),
            HomeFeaturedProductsSection(),
            HomeWorkshopSection(),
            HomeSpacesSection(),
            HomeBenefitsStrip(),
            HomeContactSection(),
            StorefrontFooter(),
          ],
        ),
      ),
    );
  }
}
