import 'package:final_project/data/models/categoria.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:final_project/data/services/products_service.dart';
import 'package:final_project/repositories/productos_usuario.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeProductService extends ProductService {
  @override
  Future<List<Map<String, dynamic>>> getProducts() async => [
        {
          'id_producto': 1,
          'nombre': 'Mesa de Roble',
          'precio': 250.0,
          'porcentaje_descuento': 10,
          'stock': 5,
          'disponible': true,
          'id_categoria': 2,
          'categorias': {'nombre': 'Comedor'},
        },
        {
          'id_producto': 2,
          'nombre': 'Escritorio Minimalista',
          'precio': 180.0,
          'porcentaje_descuento': 0,
          'stock': 3,
          'disponible': true,
          'id_categoria': 4,
          'categorias': {'nombre': 'Oficina'},
        },
      ];

  @override
  Future<List<Map<String, dynamic>>> getCategories() async => [
        {'id_categoria': 2, 'nombre': 'Comedor'},
        {'id_categoria': 4, 'nombre': 'Oficina'},
      ];
}

void main() {
  test('ProductViewModel loads and filters products in memory', () async {
    final repo = ProductRepository(_FakeProductService());
    final vm = ProductViewModel(repo);

    await vm.loadProducts();

    expect(vm.todosLosProductos.length, 2);
    expect(vm.categorias.map((Categoria c) => c.nombre), ['Comedor', 'Oficina']);

    final soloOficina = vm.filtrarEnMemoria(categoria: 'Oficina');
    expect(soloOficina.length, 1);
    expect(soloOficina.first.nombre, 'Escritorio Minimalista');

    final soloOfertas = vm.filtrarEnMemoria(soloOfertas: true);
    expect(soloOfertas.length, 1);
    expect(soloOfertas.first.precioFinal, closeTo(225.0, 0.01));
  });

  test('Producto.fromMap parses nested category and discount price', () {
    final producto = Producto.fromMap({
      'id_producto': 10,
      'nombre': 'Silla Cedro',
      'precio': 100,
      'porcentaje_descuento': 20,
      'stock': 4,
      'disponible': true,
      'categorias': {'nombre': 'Comedor'},
    });

    expect(producto.nombreCategoria, 'Comedor');
    expect(producto.precioFinal, 80.0);
    expect(producto.estaDisponible, isTrue);
  });
}
