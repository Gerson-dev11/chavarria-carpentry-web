import 'package:supabase_flutter/supabase_flutter.dart';

class FavoritesService {
  SupabaseClient get _supabase => Supabase.instance.client;

  Future<List<int>> getFavoriteProductIds(String userId) async {
    final data = await _supabase
        .from('favoritos')
        .select('producto_id')
        .eq('user_id', userId);

    return (data as List)
        .map((row) => (row['producto_id'] as num).toInt())
        .toList();
  }

  Future<void> addFavorite({
    required String userId,
    required int productoId,
  }) async {
    await _supabase.from('favoritos').upsert({
      'user_id': userId,
      'producto_id': productoId,
    });
  }

  Future<void> removeFavorite({
    required String userId,
    required int productoId,
  }) async {
    await _supabase
        .from('favoritos')
        .delete()
        .eq('user_id', userId)
        .eq('producto_id', productoId);
  }
}
