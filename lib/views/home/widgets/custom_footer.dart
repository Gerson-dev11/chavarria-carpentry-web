import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: isMobile ? double.infinity : 280,
                child: _buildLogoAndSocial(),
              ),
              const SizedBox(width: 40, height: 24),
              if (!isMobile)
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _buildColumn(context, 'Información para clientes', const [
                        {'label': 'Términos y condiciones', 'route': '/terminos'},
                        {'label': 'Catálogo', 'route': '/catalogo'},
                        {'label': 'Soporte', 'route': '/soporte'},
                      ]),
                      _buildColumn(context, 'Gestión de la cuenta', const [
                        {'label': 'Mi perfil', 'route': '/perfil'},
                        {'label': 'Historial de pedidos', 'route': '/pedidos'},
                        {'label': 'Favoritos', 'route': '/favoritos'},
                      ]),
                    ],
                  ),
                )
              else
                Wrap(
                  spacing: 48,
                  runSpacing: 24,
                  children: [
                    _buildColumn(context, 'Información para clientes', const [
                      {'label': 'Términos y condiciones', 'route': '/terminos'},
                      {'label': 'Catálogo', 'route': '/catalogo'},
                      {'label': 'Soporte', 'route': '/soporte'},
                    ]),
                    _buildColumn(context, 'Gestión de la cuenta', const [
                      {'label': 'Mi perfil', 'route': '/perfil'},
                      {'label': 'Historial de pedidos', 'route': '/pedidos'},
                      {'label': 'Favoritos', 'route': '/favoritos'},
                    ]),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 32),
          const Divider(color: Colors.white24),
          const SizedBox(height: 20),
          Center(
            child: Wrap(
              spacing: 24,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                _footerItem(
                  '2008 - 2026 ©. Todos los derechos reservados\nCarpintería Chavarría\nConfort y Personalidad',
                  isMobile,
                ),
                _dividerOrSpacer(isMobile),
                _footerItem(
                  'Ruta Militar. Colonia San Francisco, San Miguel.\ncarpinteriachavarria@gmail.com | +503 2230-4976',
                  isMobile,
                ),
                _dividerOrSpacer(isMobile),
                _footerItem('Carpintería Chavarría S.A. de C.V.', isMobile),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoAndSocial() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.play_arrow, color: Colors.orange, size: 28),
            SizedBox(width: 8),
            Text(
              'CHAVARRÍA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'DISFRUTA AL MÁXIMO',
          style: TextStyle(
            color: Colors.orangeAccent,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const Text('Síguenos', style: TextStyle(color: Colors.white)),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              icon: const Icon(FontAwesomeIcons.facebook,
                  color: Colors.orange, size: 18),
              onPressed: () => _launchURL('https://facebook.com'),
            ),
            IconButton(
              icon: const Icon(FontAwesomeIcons.instagram,
                  color: Colors.orange, size: 18),
              onPressed: () => _launchURL('https://instagram.com'),
            ),
            IconButton(
              icon: const Icon(FontAwesomeIcons.whatsapp,
                  color: Colors.orange, size: 18),
              onPressed: () => _launchURL('https://wa.me/50322304976'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildColumn(
      BuildContext context, String title, List<Map<String, String>> items) {
    return SizedBox(
      width: 190,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...items.map((item) {
            final label = item['label']!;
            final route = item['route']!;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: InkWell(
                onTap: () => context.go(route),
                child: Text(
                  label,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _footerItem(String text, bool isMobile) {
    return SizedBox(
      width: isMobile ? double.infinity : 300,
      child: Text(
        text,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _dividerOrSpacer(bool isMobile) {
    return isMobile
        ? const SizedBox(height: 12)
        : const SizedBox(
            height: 40,
            child: VerticalDivider(
              color: Color.fromARGB(155, 255, 255, 255),
              thickness: 1,
            ),
          );
  }

  static Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
