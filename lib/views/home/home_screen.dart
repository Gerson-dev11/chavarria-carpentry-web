import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/views/home/widgets/custom_appbar_universal.dart';
import 'package:final_project/views/home/widgets/custom_carrusel.dart';
import 'package:final_project/views/home/widgets/custom_enviar_categorias.dart';
import 'package:final_project/views/home/widgets/custom_footer.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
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
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productos = context.watch<ProductViewModel>().todosLosProductos;
    final isSmall = MediaQuery.of(context).size.width < 600;

    return UniversalTopBarWrapper(
      allProducts: productos,
      expandedHeight: 600,
      appBarColor: const Color(0xFF3E3E3E),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            const FadingImageCarousel(
              imagePaths: [
                'assets/images/home1.png',
                'assets/images/home2.png',
                'assets/images/home3.png',
                'assets/images/home4.png',
              ],
            ),
            // Scrim ligero sin BackdropFilter para mantener alto rendimiento en Web
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(0, 0, 0, 0.35),
                    Color.fromRGBO(0, 0, 0, 0.55),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isSmall ? 24 : 140),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: isSmall
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    'Carpintería Chavarría',
                    style: TextStyle(
                      fontSize: isSmall ? 24 : 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: isSmall ? TextAlign.center : TextAlign.left,
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment:
                        isSmall ? Alignment.center : Alignment.centerLeft,
                    child: ElevatedButton(
                      onPressed: () {
                        final textoBuscado = _searchController.text.trim();
                        if (textoBuscado.isNotEmpty) {
                          context.go(
                            '/catalogo?q=${Uri.encodeComponent(textoBuscado)}',
                          );
                        } else {
                          context.go('/catalogo');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      child: const Text('Ver Productos'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Encuentra los mejores muebles en\nCarpintería Chavarría.\nDescubre nuestra variedad de productos\ndiseñados para tu hogar y oficina.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isSmall ? 13 : 14,
                    ),
                    textAlign: isSmall ? TextAlign.center : TextAlign.left,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      searchController: _searchController,
      child: const Column(
        children: [
          DestacadosYCategorias(),
          AppFooter(),
        ],
      ),
    );
  }
}
