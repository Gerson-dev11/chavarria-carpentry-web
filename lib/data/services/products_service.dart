import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductService {
  SupabaseClient get _supabase => Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getProducts() async {
    final data = await _supabase
        .from('productos')
        .select('*, categorias(nombre)')
        .order('id_producto', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  Future<Map<String, dynamic>?> getProductById(int id) async {
    return await _supabase
        .from('productos')
        .select('*, categorias(nombre)')
        .eq('id_producto', id)
        .maybeSingle();
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final data = await _supabase
        .from('categorias')
        .select()
        .order('nombre', ascending: true);

    return List<Map<String, dynamic>>.from(data);
  }

  Future<Map<String, dynamic>> addProduct(
      Map<String, dynamic> productData) async {
    return await _supabase
        .from('productos')
        .insert(productData)
        .select('*, categorias(nombre)')
        .single();
  }

  Future<Map<String, dynamic>> updateProduct(
    int productId,
    Map<String, dynamic> productData,
  ) async {
    return await _supabase
        .from('productos')
        .update(productData)
        .eq('id_producto', productId)
        .select('*, categorias(nombre)')
        .single();
  }

  Future<void> deleteProduct(int productId) async {
    await _supabase.from('productos').delete().eq('id_producto', productId);
  }

  Future<String> uploadProductImage({
    required Uint8List bytes,
    required String fileName,
    String contentType = 'image/jpeg',
  }) async {
    final sanitized = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final storagePath =
        'catalogo/${DateTime.now().millisecondsSinceEpoch}_$sanitized';

    await _supabase.storage.from('productos').uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: true,
          ),
        );

    return _supabase.storage.from('productos').getPublicUrl(storagePath);
  }
}
