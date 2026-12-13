import 'package:material_ui/material_ui.dart';

/// Tamanho de letra ajustável nos ecrãs de leitura.
mixin FontSizeAdjustment<T extends StatefulWidget> on State<T> {
  static const double min = 14;
  static const double max = 28;

  double _fontSize = 18;

  double get currentFontSize => _fontSize;

  void adjustFontSize(double delta) {
    setState(() => _fontSize = (_fontSize + delta).clamp(min, max));
  }
}
