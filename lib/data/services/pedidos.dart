import 'package:supabase_flutter/supabase_flutter.dart';

class PedidosService {
  SupabaseClient get _supabase => Supabase.instance.client;

  Future<Map<String, dynamic>> createPedido({
    required Map<String, dynamic> pedidoData,
    required List<Map<String, dynamic>> itemsData,
  }) async {
    final createdPedido = await _supabase
        .from('pedidos')
        .insert(pedidoData)
        .select()
        .single();

    final pedidoId = (createdPedido['id_pedido'] as num).toInt();

    final itemsConPedido = itemsData
        .map((item) => {
              ...item,
              'pedido_id': pedidoId,
            })
        .toList();

    final insertedItems = await _supabase
        .from('pedido_items')
        .insert(itemsConPedido)
        .select();

    return {
      ...createdPedido,
      'pedido_items': insertedItems,
    };
  }

  Future<List<Map<String, dynamic>>> getUserPedidos(String userId) async {
    final data = await _supabase
        .from('pedidos')
        .select('*, pedido_items(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }
}
