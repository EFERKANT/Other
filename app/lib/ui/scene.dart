import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import 'line_icons.dart';

/// Listelerde yöntem simgesi: demleme aracının tek renkli çizgisi. Malzeme
/// simgelerinin yerine geçer; başka anlamda kullanılmaz (KB-018, KB-041).
class MethodGlyph extends StatelessWidget {
  /// Yöntem simgesi oluşturur.
  const MethodGlyph(this.method, {super.key, this.size = 28});

  /// Çizilecek yöntem.
  final BrewMethod method;

  /// Kenar uzunluğu.
  final double size;

  @override
  Widget build(BuildContext context) =>
      // Tek renkli çizgi simgesi (KB-041, K-9). Yanında her zaman yöntem
      // adı yazar; ekran okuyucu iki kez okumasın (LineIcon süs olarak).
      LineIcon(LineGlyph.forMethod(method), size: size);
}
