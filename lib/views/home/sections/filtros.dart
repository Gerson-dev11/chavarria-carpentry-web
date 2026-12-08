import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/views/home/widgets/animations/custom_chargin.dart';
import 'package:final_project/views/home/widgets/custom_tomar_productos.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Catalogos extends StatelessWidget {
  const Catalogos({super.key});

  @override
  Widget build(BuildContext context) {
    final productosVM = context.watch<ProductViewModel>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    if (productosVM.isLoading) {
      return const Center(child: FullScreenLoader());
    }

    final productosParaMostrar = productosVM.todosLosProductos
        .where((p) => p.estaDisponible)
        .take(isMobile ? 6 : 12)
        .toList();

    if (productosParaMostrar.isEmpty) {
      return const Center(child: Text('No hay productos disponibles.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: productosParaMostrar.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 2 : 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.65,
      ),
      itemBuilder: (context, index) =>
          ProductCard(producto: productosParaMostrar[index]),
    );
  }
}
