import 'package:final_project/data/models/pedido.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/viewmodel_pedidos.dart';
import 'package:final_project/views/home/widgets/custom_showdialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class RealizarCompraPage extends StatefulWidget {
  const RealizarCompraPage({super.key});

  @override
  State<RealizarCompraPage> createState() => _RealizarCompraPageState();
}

class _RealizarCompraPageState extends State<RealizarCompraPage> {
  final _formKey = GlobalKey<FormState>();
  final _direccionController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _notasController = TextEditingController();

  Pedido? _pedidoConfirmado;
  bool _prefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefilled) {
      _prefilled = true;
      final profile = context.read<AuthViewModel>().profile;
      _direccionController.text = profile?.direccion ?? '';
      _telefonoController.text = profile?.telefono ?? '';
    }
  }

  @override
  void dispose() {
    _direccionController.dispose();
    _telefonoController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _confirmarSolicitud() async {
    if (!_formKey.currentState!.validate()) return;

    final cartVM = context.read<CartViewModel>();
    final pedidosVM = context.read<PedidosViewModel>();

    if (cartVM.items.isEmpty) {
      showFeedbackDialog(
        context: context,
        title: 'Carrito vacío',
        message: 'Agrega productos antes de confirmar una solicitud.',
        isSuccess: false,
      );
      return;
    }

    try {
      final pedido = await pedidosVM.submitQuoteOrder(
        items: cartVM.items,
        direccionEntrega: _direccionController.text.trim(),
        telefonoContacto: _telefonoController.text.trim(),
        notas: _notasController.text.trim(),
      );

      await cartVM.limpiarCarritoRemoto();

      if (!mounted) return;
      setState(() => _pedidoConfirmado = pedido);
    } catch (e) {
      if (!mounted) return;
      showFeedbackDialog(
        context: context,
        title: 'Error',
        message: e.toString().replaceFirst('Exception: ', ''),
        isSuccess: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartVM = context.watch<CartViewModel>();
    final pedidosVM = context.watch<PedidosViewModel>();
    final authVM = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            if (_pedidoConfirmado != null) {
              context.go('/');
            } else {
              context.go('/carrito');
            }
          },
        ),
        title: Text(
          _pedidoConfirmado != null
              ? 'Comprobante de Solicitud'
              : 'Confirmar Solicitud de Cotización',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: _pedidoConfirmado != null
                ? _buildComprobante(_pedidoConfirmado!, pedidosVM, authVM)
                : _buildFormularioConfirmacion(cartVM, pedidosVM),
          ),
        ),
      ),
    );
  }

  Widget _buildFormularioConfirmacion(
    CartViewModel cartVM,
    PedidosViewModel pedidosVM,
  ) {
    if (cartVM.items.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.shopping_bag_outlined,
                  size: 56, color: Colors.orange),
              const SizedBox(height: 12),
              const Text(
                'Tu carrito está vacío.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/catalogo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Ir al catálogo'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 3,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Detalle de productos',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(),
                ...cartVM.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.cantidad}x ${item.nombre}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        Text(
                          '\$${item.total.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total estimado',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '\$${cartVM.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 3,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Datos de contacto y entrega',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _direccionController,
                    decoration: const InputDecoration(
                      labelText: 'Dirección de entrega',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Ingresa una dirección de entrega'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _telefonoController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono de contacto',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Ingresa un teléfono de contacto'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notasController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notas o especificaciones (opcional)',
                      hintText:
                          'Ej: Acabado en nogal, horario preferido de entrega...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed:
                          pedidosVM.isSubmitting ? null : _confirmarSolicitud,
                      icon: pedidosVM.isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(
                        pedidosVM.isSubmitting
                            ? 'Registrando solicitud...'
                            : 'Confirmar solicitud de pedido',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComprobante(
    Pedido pedido,
    PedidosViewModel pedidosVM,
    AuthViewModel authVM,
  ) {
    final resumen = pedidosVM.buildWhatsAppSummary(
      pedido,
      clienteNombre: authVM.displayName,
    );

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Icon(Icons.check_circle, color: Colors.green, size: 72),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Solicitud #${pedido.idPedido} registrada',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Chip(
                label: Text(pedido.estado),
                backgroundColor: Colors.orange.shade100,
              ),
            ),
            const Divider(height: 32),
            ...pedido.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.cantidad}x ${item.nombreProducto} (\$${item.precioUnitario.toStringAsFixed(2)})',
                      ),
                    ),
                    Text(
                      '\$${item.subtotal.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total estimado',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$${pedido.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: resumen));
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Desglose copiado al portapapeles para WhatsApp.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copiar desglose para WhatsApp'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[700],
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse(
                      'https://wa.me/50322304976?text=${Uri.encodeComponent(resumen)}',
                    );
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                  icon: const Icon(FontAwesomeIcons.whatsapp),
                  label: const Text('Enviar por WhatsApp'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/pedidos'),
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('Ver mis pedidos'),
                ),
                TextButton.icon(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.home),
                  label: const Text('Volver al inicio'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
