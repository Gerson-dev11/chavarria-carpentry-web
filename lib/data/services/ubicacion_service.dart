import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class UbicacionService {
  static const List<String> _departamentosZonaOriental = [
    'San Miguel',
    'Morazán',
    'Usulután',
    'La Unión',
  ];

  /// Verifica si el usuario se encuentra dentro de la zona de cobertura usando
  /// `geolocator` (compatible con Web y plataformas nativas, sin `dart:html`).
  static Future<({bool permitido, String mensaje})> verificarCobertura() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return (
          permitido: false,
          mensaje: 'Los servicios de ubicación están deshabilitados.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return (
            permitido: false,
            mensaje: 'Permiso de ubicación denegado.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return (
          permitido: false,
          mensaje: 'Permiso de ubicación bloqueado permanentemente.',
        );
      }

      final position = await Geolocator.getCurrentPosition();
      final esZonaOriental = await _verificarZonaOriental(
        position.latitude,
        position.longitude,
      );

      if (esZonaOriental) {
        return (
          permitido: true,
          mensaje: 'Ubicación verificada dentro de Zona Oriental.',
        );
      }

      return (
        permitido: false,
        mensaje:
            'Actualmente solo ofrecemos cobertura de envío directo en la Zona Oriental de El Salvador.',
      );
    } catch (e) {
      return (
        permitido: false,
        mensaje: 'No se pudo obtener tu ubicación: $e',
      );
    }
  }

  static Future<bool> _verificarZonaOriental(double lat, double lon) async {
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lon',
    );

    final response = await http.get(
      url,
      headers: {'User-Agent': 'CarpinteriaChavarriaPortfolio/1.0'},
    );

    if (response.statusCode != 200) return false;

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final address = (data['address'] as Map<String, dynamic>?) ?? const {};
    final state = (address['state'] as String?) ?? '';
    final region = (address['region'] as String?) ?? '';
    final county = (address['county'] as String?) ?? '';

    final departamento = state.isNotEmpty
        ? state
        : (county.isNotEmpty ? county : region);

    return _departamentosZonaOriental.contains(departamento);
  }
}
