import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/theme/app_typography.dart';
import 'package:final_project/core/widgets/app_container.dart';
import 'package:final_project/core/widgets/storefront_action_button.dart';
import 'package:final_project/core/widgets/storefront_footer.dart';
import 'package:final_project/data/models/pedido.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/viewmodel_pedidos.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Formulario editorial de solicitud de cotización sin autenticación.
class RealizarCompraPage extends StatefulWidget {
  const RealizarCompraPage({super.key});

  @override
  State<RealizarCompraPage> createState() => _RealizarCompraPageState();
}

class _RealizarCompraPageState extends State<RealizarCompraPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _direccionController = TextEditingController();
  final _notasController = TextEditingController();

  Pedido? _pedidoConfirmado;
  String? _submitError;

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    _direccionController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _confirmarSolicitud() async {
    if (!_formKey.currentState!.validate()) return;

    final cartVM = context.read<CartViewModel>();
    final pedidosVM = context.read<PedidosViewModel>();
    final productVM = context.read<ProductViewModel>();

    await cartVM.revalidateWithProducts(productVM.todosLosProductos);
    if (!mounted) return;

    if (cartVM.items.isEmpty) {
      setState(() => _submitError = 'Agrega piezas antes de enviar la cotización.');
      return;
    }

    setState(() => _submitError = null);

    try {
      final pedido = await pedidosVM.submitQuoteOrder(
        items: cartVM.items,
        nombreContacto: _nombreController.text.trim(),
        direccionEntrega: _direccionController.text.trim(),
        telefonoContacto: _telefonoController.text.trim(),
        notas: _notasController.text.trim(),
      );
      await cartVM.limpiarCarritoRemoto();
      if (!mounted) return;
      setState(() => _pedidoConfirmado = pedido);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitError = 'No pudimos registrar la solicitud: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartVM = context.watch<CartViewModel>();
    final pedidosVM = context.watch<PedidosViewModel>();
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AppBreakpoints.isDesktop(width);
    final isMobile = AppBreakpoints.isMobile(width);

    return ColoredBox(
      color: AppColors.background,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppMaxWidthContainer(
              padding: EdgeInsets.fromLTRB(
                AppBreakpoints.horizontalPadding(width),
                isMobile ? AppSpacing.lg : AppSpacing.xxl,
                AppBreakpoints.horizontalPadding(width),
                isMobile ? AppSpacing.xxl : AppSpacing.xxxl,
              ),
              child: _pedidoConfirmado != null
                  ? _buildComprobante(_pedidoConfirmado!, pedidosVM)
                  : _buildFormulario(cartVM, pedidosVM, isDesktop, isMobile),
            ),
            const StorefrontFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildFormulario(
    CartViewModel cartVM,
    PedidosViewModel pedidosVM,
    bool isDesktop,
    bool isMobile,
  ) {
    if (cartVM.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tu lista de cotización está vacía.',
              style: AppTypography.editorial(fontSize: 32, fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Agrega muebles desde el catálogo para solicitar una cotización personalizada.',
              style: AppTypography.ui(fontSize: 15, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            StorefrontActionButton(
              label: 'Explorar catálogo',
              showArrow: true,
              onPressed: () => context.go('/catalogo'),
            ),
          ],
        ),
      );
    }

    final formColumn = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Solicitar cotización',
            style: AppTypography.editorial(
              fontSize: isDesktop ? 44 : (isMobile ? 32 : 38),
              fontWeight: FontWeight.w400,
              height: 1.08,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Déjanos tus datos de contacto. No necesitas crear una cuenta; nuestro taller te responderá con disponibilidad y tiempos de entrega.',
            style: AppTypography.ui(
              fontSize: 14.5,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          TextFormField(
            controller: _nombreController,
            decoration: const InputDecoration(labelText: 'Nombre completo *'),
            validator: (v) =>
                (v == null || v.trim().length < 2) ? 'Ingresa tu nombre' : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _telefonoController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Teléfono o WhatsApp *'),
            validator: (v) => (v == null || v.trim().length < 7)
                ? 'Ingresa un teléfono válido'
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _direccionController,
            decoration: const InputDecoration(labelText: 'Dirección o ciudad de entrega *'),
            validator: (v) => (v == null || v.trim().length < 4)
                ? 'Indica dónde se entregará el pedido'
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _notasController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notas o medidas especiales (opcional)',
            ),
          ),
          if (_submitError != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _submitError!,
              style: AppTypography.ui(fontSize: 13.5, color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          StorefrontActionButton(
            label: 'Enviar solicitud de cotización',
            isLoading: pedidosVM.isSubmitting,
            showArrow: true,
            expand: isMobile,
            onPressed: pedidosVM.isSubmitting ? null : _confirmarSolicitud,
          ),
        ],
      ),
    );

    final summaryColumn = Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Piezas incluidas',
            style: AppTypography.editorial(fontSize: 26, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final item in cartVM.items) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.cantidad} × ${item.nombre}',
                      style: AppTypography.ui(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '\$${item.total.toStringAsFixed(2)}',
                    style: AppTypography.ui(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total estimado',
                style: AppTypography.ui(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              Text(
                '\$${cartVM.total.toStringAsFixed(2)}',
                style: AppTypography.editorial(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: formColumn),
              const SizedBox(width: 56),
              Expanded(flex: 5, child: summaryColumn),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              formColumn,
              const SizedBox(height: AppSpacing.xl),
              summaryColumn,
            ],
          );
  }

  Widget _buildComprobante(Pedido pedido, PedidosViewModel pedidosVM) {
    final clienteNombre = _nombreController.text.trim().isNotEmpty
        ? _nombreController.text.trim()
        : 'Visitante';
    final resumen = pedidosVM.buildWhatsAppSummary(
      pedido,
      clienteNombre: clienteNombre,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Solicitud #${pedido.idPedido} registrada',
            style: AppTypography.editorial(fontSize: 40, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Gracias, $clienteNombre. Hemos registrado tu solicitud de cotización por \$${pedido.total.toStringAsFixed(2)}. Puedes enviarnos el resumen directamente por WhatsApp para agilizar la atención.',
            style: AppTypography.ui(
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.65,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            children: [
              StorefrontActionButton(
                label: 'Enviar resumen por WhatsApp',
                showArrow: true,
                onPressed: () async {
                  final uri = Uri.parse(
                    'https://wa.me/50322304976?text=${Uri.encodeComponent(resumen)}',
                  );
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
              ),
              StorefrontActionButton(
                label: 'Copiar resumen',
                variant: StorefrontButtonVariant.outline,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: resumen));
                },
              ),
              StorefrontActionButton(
                label: 'Volver al catálogo',
                variant: StorefrontButtonVariant.link,
                showArrow: true,
                onPressed: () => context.go('/catalogo'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
