import 'package:final_project/viewmodels/servicios/viewmodel_pedidos.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HistorialPedidos extends StatefulWidget {
  const HistorialPedidos({super.key});

  @override
  State<HistorialPedidos> createState() => _HistorialPedidosState();
}

class _HistorialPedidosState extends State<HistorialPedidos> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PedidosViewModel>().loadOrders();
      }
    });
  }

  String _formatearFecha(DateTime? fecha) {
    if (fecha == null) return 'Sin fecha';
    return DateFormat('dd/MM/yyyy HH:mm').format(fecha.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final pedidosVM = context.watch<PedidosViewModel>();

    if (pedidosVM.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (pedidosVM.errorMessage != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pedidosVM.errorMessage!,
            style: const TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () => pedidosVM.loadOrders(force: true),
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      );
    }

    final pedidos = pedidosVM.pedidos;
    if (pedidos.isEmpty) {
      return const Text('No tienes solicitudes de pedido registradas aún.');
    }

    return Column(
      children: pedidos.map((pedido) {
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.shade100),
            boxShadow: const [
              BoxShadow(
                color: Color.fromARGB(24, 0, 0, 0),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Solicitud #${pedido.idPedido} • ${_formatearFecha(pedido.createdAt)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(
                      pedido.estado,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    backgroundColor: Colors.orange.shade50,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Table(
                border: TableBorder.all(color: Colors.orange.shade100, width: 1),
                columnWidths: const {
                  0: FlexColumnWidth(3),
                  1: FlexColumnWidth(1.5),
                  2: FlexColumnWidth(2),
                  3: FlexColumnWidth(2),
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  const TableRow(
                    decoration: BoxDecoration(color: Color(0xFFFFF8E1)),
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Producto',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Cant.',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Precio U.',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Subtotal',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  ...pedido.items.map(
                    (detalle) => TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(detalle.nombreProducto),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text('${detalle.cantidad}'),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                              '\$${detalle.precioUnitario.toStringAsFixed(2)}'),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child:
                              Text('\$${detalle.subtotal.toStringAsFixed(2)}'),
                        ),
                      ],
                    ),
                  ),
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFFFF3E0)),
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(10),
                        child: Text(
                          'Total estimado:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox.shrink(),
                      const SizedBox.shrink(),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          '\$${pedido.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.deepOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    final text = pedidosVM.buildWhatsAppSummary(pedido);
                    await Clipboard.setData(ClipboardData(text: text));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Resumen copiado al portapapeles para WhatsApp.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Copiar para WhatsApp'),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
