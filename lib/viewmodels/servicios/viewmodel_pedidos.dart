import 'package:final_project/data/models/carrito.dart';
import 'package:final_project/data/models/pedido.dart';
import 'package:final_project/repositories/auth_repository.dart';
import 'package:final_project/repositories/pedidos_repository.dart';
import 'package:flutter/foundation.dart';

class PedidosViewModel extends ChangeNotifier {
  final PedidosRepository _pedidosRepository;
  final AuthRepository _authRepository;

  PedidosViewModel(this._pedidosRepository, this._authRepository);

  List<Pedido> _pedidos = [];
  Pedido? _ultimoPedido;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  bool _loaded = false;

  List<Pedido> get pedidos => List.unmodifiable(_pedidos);
  Pedido? get ultimoPedido => _ultimoPedido;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> loadOrders({bool force = false}) async {
    if (_isLoading) return;
    if (_loaded && !force) return;

    final user = _authRepository.getCurrentUser();
    if (user == null) {
      _pedidos = [];
      _loaded = true;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pedidos = await _pedidosRepository.fetchUserOrders(user.id);
      _loaded = true;
    } catch (e) {
      _errorMessage = 'Error al cargar pedidos: $e';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Pedido> submitQuoteOrder({
    required List<CartItem> items,
    String? nombreContacto,
    String? direccionEntrega,
    String? telefonoContacto,
    String? notas,
  }) async {
    final user = _authRepository.getCurrentUser();
    if (items.isEmpty) {
      throw ArgumentError('El carrito está vacío.');
    }

    final combinedNotes = [
      if (nombreContacto != null && nombreContacto.trim().isNotEmpty)
        'Cliente: ${nombreContacto.trim()}',
      if (notas != null && notas.trim().isNotEmpty) notas.trim(),
    ].join(' | ');

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final pedido = await _pedidosRepository.createQuoteOrder(
        userId: user?.id ?? 'guest',
        items: items,
        direccionEntrega: direccionEntrega,
        telefonoContacto: telefonoContacto,
        notas: combinedNotes.isEmpty ? null : combinedNotes,
      );
      _ultimoPedido = pedido;
      _pedidos = [pedido, ..._pedidos];
      _loaded = true;
      return pedido;
    } catch (e) {
      _errorMessage = 'No se pudo registrar la solicitud: $e';
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  String buildWhatsAppSummary(Pedido pedido, {String? clienteNombre}) {
    final buffer = StringBuffer()
      ..writeln('*Solicitud de Cotización / Pedido #${pedido.idPedido}*')
      ..writeln('Carpintería Chavarría')
      ..writeln('Estado: ${pedido.estado}');

    if (clienteNombre != null && clienteNombre.trim().isNotEmpty) {
      buffer.writeln('Cliente: $clienteNombre');
    }
    if (pedido.telefonoContacto != null &&
        pedido.telefonoContacto!.trim().isNotEmpty) {
      buffer.writeln('Teléfono: ${pedido.telefonoContacto}');
    }
    if (pedido.direccionEntrega != null &&
        pedido.direccionEntrega!.trim().isNotEmpty) {
      buffer.writeln('Dirección: ${pedido.direccionEntrega}');
    }

    buffer.writeln('\n*Detalle de productos:*');
    for (final item in pedido.items) {
      buffer.writeln(
        '- ${item.cantidad}x ${item.nombreProducto} '
        '(\$${item.precioUnitario.toStringAsFixed(2)} c/u) = '
        '\$${item.subtotal.toStringAsFixed(2)}',
      );
    }

    buffer.writeln('\n*Total estimado: \$${pedido.total.toStringAsFixed(2)}*');
    if (pedido.notas != null && pedido.notas!.trim().isNotEmpty) {
      buffer.writeln('Notas: ${pedido.notas}');
    }

    return buffer.toString();
  }

  void clear() {
    _pedidos = [];
    _ultimoPedido = null;
    _loaded = false;
    _errorMessage = null;
    notifyListeners();
  }
}
