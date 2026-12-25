import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

/// Uygulamanın tek renkli çizgi simgeleri (KB-041, K-9). Veriler tasarım
/// taslağındaki "Renkler ve simgeler" sayfasıyla birebir aynıdır: 32 birimlik
/// ızgara, 1,75 çizgi, yuvarlak uç. Anlamları `docs/kalite/simge-sozlugu.md`.
enum LineGlyph {
  /// V60 / damla demleme.
  v60('M5 7h22l-7 12h-8z M12 19v4h8v-4 M7 27h18'),

  /// Chemex.
  chemex('M9 4h14l-5 11 5 13H9l5-13z M11 15h10'),

  /// French press.
  frenchPress('M8 9h14v18H8z M15 9V4 M11 4h8 M8 17h14 M22 13h3v8h-3'),

  /// AeroPress.
  aeropress('M11 4h10v5H11z M10 9h12v13H10z M8 22h16 M12 26h8'),

  /// Filtre kahve makinesi.
  dripMachine(
    'M8 4h16v6H8z M10 10l2 6h8l2-6 '
    'M10 19h12v6a2 2 0 0 1-2 2h-8a2 2 0 0 1-2-2z',
  ),

  /// Moka pot.
  mokaPot('M10 27l2-10h8l2 10z M12 17l-1-6 5-4 5 4-1 6 M22 20l4-2'),

  /// Espresso makinesi.
  espresso(
    'M6 4h20v10H6z M10 14v3h12v-3 '
    'M12 21h8v4a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2z M6 28h20',
  ),

  /// Cezve (Türk kahvesi).
  turkish('M8 12h14l-2 14H10z M22 15l7-3 M13 8c0-2 2-2 2-4 M18 8c0-2 2-2 2-4'),

  /// Soğuk demleme kavanozu.
  coldBrew(
    'M10 7h12 M11 7V5h10v2 M9 10h14v15a3 3 0 0 1-3 3h-8a3 3 0 0 1-3-3z '
    'M9 16h14',
  ),

  /// Öğütücü.
  grinder('M10 12h12v15H10z M16 12V7 M11 7h10 M21 7l4-2'),

  /// Terazi.
  scale('M5 16h22v9H5z M9 16v-3h14v3 M13 21h6'),

  /// Su ısıtıcı.
  kettle(
    'M8 13h14v12a2 2 0 0 1-2 2H10a2 2 0 0 1-2-2z '
    'M22 16h3a2 2 0 0 1 0 4h-3 M11 9h8',
  ),

  /// İnce ağızlı su ısıtıcı.
  gooseneck(
    'M9 13h12v12a2 2 0 0 1-2 2h-8a2 2 0 0 1-2-2z M21 22c4 0 6-5 7-12 M12 9h6',
  ),

  /// Süt köpürtücü.
  milkFrother('M16 4v16 M13 4h6 M12 22a4 4 0 1 0 8 0a4 4 0 1 0-8 0'),

  /// Püf noktası.
  tip(
    'M12 25h8 M13 28h6 '
    'M16 4a8 8 0 0 0-5 14c1 1 1.5 2 1.5 3h7c0-1 .5-2 1.5-3A8 8 0 0 0 16 4z',
  ),

  /// Sık hata (dikkat; kırmızı değil, KHV-HMI-035).
  mistake('M5 16a11 11 0 1 0 22 0a11 11 0 1 0-22 0 M16 10v7 M16 21v.5'),

  /// Bakım.
  care('M6 26l10-10 M15 9a5 5 0 0 1 7-4l-3 3 1 3 3 1 3-3a5 5 0 0 1-4 7z'),

  /// Neler yapılır (fincan).
  cup(
    'M8 20c0 4 4 7 8 7s8-3 8-7v-6H8z M24 15h2a3 3 0 0 1 0 6h-2 '
    'M12 10c0-2 1-2 1-4 M17 10c0-2 1-2 1-4',
  ),

  /// Keşfet.
  discover('M5 16a11 11 0 1 0 22 0a11 11 0 1 0-22 0 M20 12l-2 6-6 2 2-6z'),

  /// Köşeme ekle.
  add('M16 7v18 M7 16h18'),

  /// Alt gezinme: Bugün.
  today('M7 12h15v7a7 7 0 0 1-7 7h-1a7 7 0 0 1-7-7z M22 14h2a3 3 0 0 1 0 6h-2'),

  /// Alt gezinme: Köşem.
  corner('M6 6h9v9H6z M17 6h9v9h-9z M6 17h9v9H6z M17 17h9v9h-9z'),

  /// Alt gezinme: Anılar.
  memories('M6 7h20v14H12l-6 5z'),

  /// Alt gezinme: Ayarlar.
  settings(
    'M12 16a4 4 0 1 0 8 0a4 4 0 1 0-8 0 M16 4v4 M16 24v4 M4 16h4 M24 16h4 '
    'M7.5 7.5l2.8 2.8 M21.7 21.7l2.8 2.8 M7.5 24.5l2.8-2.8 M21.7 10.3l2.8-2.8',
  );

  const LineGlyph(this.data);

  /// SVG yol verisi (M, L, H, V, C, S, A, Z; büyük ve küçük harf).
  final String data;

  /// Demleme yönteminin simgesi.
  static LineGlyph forMethod(BrewMethod m) => switch (m) {
    BrewMethod.v60 => v60,
    BrewMethod.chemex => chemex,
    BrewMethod.frenchPress => frenchPress,
    BrewMethod.aeropress => aeropress,
    BrewMethod.dripMachine => dripMachine,
    BrewMethod.mokaPot => mokaPot,
    BrewMethod.espresso => espresso,
    BrewMethod.turkish => turkish,
    BrewMethod.coldBrew => coldBrew,
  };

  /// Köşedeki bir eşyanın simgesi.
  static LineGlyph forGear(Gear g, {KettleType? kettle}) => switch (g.kind) {
    GearKind.brewer => forMethod(g.method!),
    GearKind.grinder => grinder,
    GearKind.scale => scale,
    GearKind.kettle =>
      (kettle?.isGooseneck ?? false) ? gooseneck : LineGlyph.kettle,
    GearKind.milkFrother => milkFrother,
  };
}

/// Tek renkli çizgi simgesi; renk verilmezse `IconTheme` rengi. Süs
/// olduğunda [semanticLabel] boş bırakılır.
class LineIcon extends StatelessWidget {
  const LineIcon(
    this.glyph, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final LineGlyph glyph;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    final icon = SizedBox.square(
      dimension: s,
      child: CustomPaint(painter: _LinePainter(glyph, c)),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: icon)
        : Semantics(label: semanticLabel, image: true, child: icon);
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.glyph, this.color);

  final LineGlyph glyph;
  final Color color;

  static final _cache = <LineGlyph, Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    final path = _cache.putIfAbsent(glyph, () => parseSvgPath(glyph.data));
    final k = size.width / 32;
    canvas
      ..save()
      ..scale(k);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.glyph != glyph || old.color != color;
}

/// SVG yol verisini [Path]'e çevirir. Simge setinin kullandığı komutlar:
/// M L H V C S A Z (büyük harf mutlak, küçük harf göreli).
Path parseSvgPath(String d) {
  final path = Path();
  final tokens = RegExp(r'[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?')
      .allMatches(d)
      .map((m) => m.group(0)!)
      .toList();
  var i = 0;
  var cmd = '';
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  var lastCx = 0.0, lastCy = 0.0;
  double n() => double.parse(tokens[i++]);
  bool isNum() =>
      i < tokens.length && !RegExp(r'^[A-Za-z]$').hasMatch(tokens[i]);
  while (i < tokens.length) {
    if (!isNum()) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + n();
        y = oy + n();
        path.moveTo(x, y);
        sx = x;
        sy = y;
        cmd = rel ? 'l' : 'L';
      case 'L':
        x = ox + n();
        y = oy + n();
        path.lineTo(x, y);
      case 'H':
        x = (rel ? x : 0) + n();
        path.lineTo(x, y);
      case 'V':
        y = (rel ? y : 0) + n();
        path.lineTo(x, y);
      case 'C':
        final x1 = ox + n(), y1 = oy + n(), x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lastCx = x2;
        lastCy = y2;
        continue;
      case 'S':
        final x1 = 2 * x - lastCx, y1 = 2 * y - lastCy;
        final x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lastCx = x2;
        lastCy = y2;
        continue;
      case 'A':
        final rx = n(), ry = n(), rot = n(), large = n(), sweep = n();
        x = ox + n();
        y = oy + n();
        path.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large != 0,
          clockwise: sweep != 0,
        );
      case 'Z':
        path.close();
        x = sx;
        y = sy;
      default:
        throw FormatException('Desteklenmeyen yol komutu: $cmd');
    }
    lastCx = x;
    lastCy = y;
  }
  return path;
}
