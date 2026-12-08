import 'package:flutter/foundation.dart';

/// Controlador global para el panel lateral del carrito de cotización.
/// Vive fuera de las páginas individuales para preservar estado al navegar.
class CartPanelController extends ChangeNotifier {
  bool _isOpen = false;

  bool get isOpen => _isOpen;

  void open() {
    if (_isOpen) return;
    _isOpen = true;
    notifyListeners();
  }

  void close() {
    if (!_isOpen) return;
    _isOpen = false;
    notifyListeners();
  }

  void toggle() {
    _isOpen = !_isOpen;
    notifyListeners();
  }
}
