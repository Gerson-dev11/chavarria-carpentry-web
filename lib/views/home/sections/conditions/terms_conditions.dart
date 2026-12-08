import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TermsAndConditionsPage extends StatelessWidget {
  const TermsAndConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Términos y Condiciones'),
        backgroundColor: const Color(0xFF333333),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TÉRMINOS Y CONDICIONES DE CARPINTERÍA CHAVARRÍA',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'Última actualización: 2026\n',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              Text(
                '''
1. INTRODUCCIÓN
Bienvenido/a a Carpintería Chavarría. Estos Términos y Condiciones regulan el acceso y uso de nuestros servicios, productos y plataforma. Al realizar una solicitud de pedido o cotización, aceptas estos términos.

2. SOBRE NOSOTROS
Carpintería Chavarría fabrica muebles personalizados, realiza restauración de madera y ofrece servicios de carpintería con más de 15 años de experiencia.

3. SERVICIOS OFRECIDOS
- Muebles personalizados
- Restauración
- Venta de productos terminados
- Instalación y entregas

4. PEDIDOS Y COTIZACIONES
Las solicitudes registradas desde el catálogo web generan una cotización inicial en estado "Pendiente de confirmación", la cual se coordina directamente con el cliente antes de iniciar producción o entrega.

5. PLAZOS DE ENTREGA
Los plazos se informan al confirmar el pedido. Puede haber demoras externas por materiales o clima.

6. GARANTÍA
6 meses por defectos de fabricación; no incluye mal uso o daños por clima.

7. PROTECCIÓN DE DATOS
Tus datos se usan solo para gestionar solicitudes y pedidos, cumpliendo las políticas de seguridad vigentes.

CONTACTO:
Email: carpinteriachavarria@gmail.com
WhatsApp: +503 2230-4976
Dirección: Ruta Militar, Colonia San Francisco, San Miguel.
''',
                textAlign: TextAlign.justify,
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
