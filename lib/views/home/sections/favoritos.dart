import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/favoritos.dart';
import 'package:final_project/views/home/widgets/custom_appbar_universal.dart';
import 'package:final_project/views/home/widgets/custom_footer.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class FavoritosPage extends StatelessWidget {
  const FavoritosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final productVM = context.watch<ProductViewModel>();
    final favVM = context.watch<FavoritosViewModel>();
    final isSmall = MediaQuery.of(context).size.width < 600;

    final favoritos = productVM.todosLosProductos
        .where((p) => favVM.isFavorite(p.idProducto))
        .toList();

    return UniversalTopBarWrapper(
      allProducts: productVM.todosLosProductos,
      expandedHeight: 280,
      appBarColor: const Color(0xFF3E3E3E),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/home2.png', fit: BoxFit.cover),
            const ColoredBox(color: Color.fromRGBO(0, 0, 0, 0.45)),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Mis Favoritos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isSmall ? 28 : 36,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: favVM.isLoading || productVM.isLoading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : favoritos.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            const Icon(Icons.favorite_border,
                                size: 56, color: Colors.grey),
                            const SizedBox(height: 12),
                            const Text('No tienes productos favoritos aún.'),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => context.go('/catalogo'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Explorar catálogo'),
                            ),
                          ],
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          int crossAxisCount = 2;
                          if (constraints.maxWidth >= 1200) {
                            crossAxisCount = 5;
                          } else if (constraints.maxWidth >= 900) {
                            crossAxisCount = 4;
                          } else if (constraints.maxWidth >= 600) {
                            crossAxisCount = 3;
                          }

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: favoritos.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.85,
                            ),
                            itemBuilder: (context, index) {
                              final producto = favoritos[index];
                              return Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Icon(Icons.favorite,
                                              color: Colors.red, size: 18),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.grey,
                                              size: 18,
                                            ),
                                            onPressed: () => favVM.toggleFavorite(
                                              producto.idProducto,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => context.push(
                                            '/producto/${producto.idProducto}',
                                            extra: producto,
                                          ),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.amber[50],
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: (producto.urlImagen ?? '')
                                                    .isNotEmpty
                                                ? Image.network(
                                                    producto.urlImagen!,
                                                    fit: BoxFit.contain,
                                                    errorBuilder:
                                                        (_, __, ___) =>
                                                            const Icon(
                                                      Icons.image_not_supported,
                                                    ),
                                                  )
                                                : const Icon(
                                                    Icons.image_not_supported,
                                                  ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        producto.nombre,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${producto.precioFinal.toStringAsFixed(2)}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
          const SizedBox(height: 24),
          const AppFooter(),
        ],
      ),
    );
  }
}
