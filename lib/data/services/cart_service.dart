import 'package:supabase_flutter/supabase_flutter.dart';

class CartService {
  SupabaseClient get _supabase => Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getCartItems(String userId) async {
    final data = await _supabase
        .from('carrito_items')
        .select(
          'id, cantidad, producto_id, '
          'productos(id_producto, nombre, url_imagen, precio, porcentaje_descuento, stock, disponible)',
        )
        .eq('user_id', userId)
        .order('created_at', ascending: true);

    return List<Map<String, dynamic>>.from(data);
  }

  Future<Map<String, dynamic>> addCartItem({
    required String userId,
    required int productoId,
    required int cantidad,
  }) async {
    return await _supabase
        .from('carrito_items')
        .insert({
          'user_id': userId,
          'producto_id': productoId,
          'cantidad': cantidad,
        })
        .select('id')
        .single();
  }

  Future<void> updateCartItemQuantity({
    required String userId,
    required int productoId,
    required int cantidad,
  }) async {
    await _supabase
        .from('carrito_items')
        .update({'cantidad': cantidad})
        .eq('user_id', userId)
        .eq('producto_id', productoId);
  }

  Future<void> removeCartItem(int itemId) async {
    await _supabase.from('carrito_items').delete().eq('id', itemId);
  }

  Future<void> clearCart(String userId) async {
    await _supabase.from('carrito_items').delete().eq('user_id', userId);
  }
}
