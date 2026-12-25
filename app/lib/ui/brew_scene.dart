import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import 'tactile.dart';
import 'theme.dart';

/// Sahnenin tasarım alanı; görseller 1:2,1 oranında üretilir
/// (`tool/scenes/render.py`).
const _w = 1000.0;
const _h = 2100.0;

/// Dinlenme görseli tasarım alanından bu kat geniştir (`build.py` WIDE).
const sceneWide = 1.35;

/// Seviye karesi sayısı (`tool/scenes/build.py` FRAMES).
const sceneFrames = 8;

/// Seviye karelerinin sahnedeki yeri: sol, üst, sağ, alt (0..1). Moka potta
/// sıvı görünmez. `tool/scenes/build.py` REGIONS ile aynıdır (test).
const sceneRegions = <BrewMethod, (double, double, double, double)>{
  BrewMethod.v60: (.24, .42, .88, .68),
  BrewMethod.chemex: (.18, .42, .84, .69),
  BrewMethod.espresso: (.30, .34, .84, .66),
  BrewMethod.frenchPress: (.22, .34, .82, .68),
  BrewMethod.aeropress: (.26, .08, .76, .50),
  BrewMethod.dripMachine: (.20, .37, .88, .68),
  BrewMethod.coldBrew: (.18, .38, .82, .69),
  BrewMethod.turkish: (.15, .30, .80, .47),
};

/// Dökme görseli olan yöntemler.
const scenePours = {BrewMethod.v60, BrewMethod.chemex, BrewMethod.espresso};

/// Buharın çıktığı nokta (x, y) ve gücü; soğuk demlemede yok.
const _steamAt = <BrewMethod, (double, double, double)>{
  BrewMethod.v60: (.5, .275, .5),
  BrewMethod.chemex: (.5, .30, .5),
  BrewMethod.espresso: (.5, .535, .4),
  BrewMethod.frenchPress: (.5, .30, .3),
  BrewMethod.dripMachine: (.45, .50, .25),
  BrewMethod.turkish: (.45, .42, .6),
  BrewMethod.mokaPot: (.30, .29, .5),
};

/// Yöntemin sahne görselinin yolu; [day] aydınlık sabah sahnesi.
String sceneAsset(BrewMethod m, {String part = '', bool day = false}) =>
    'assets/scenes/${day ? 'day/' : ''}${m.name}$part.webp';

/// Gündüz üst yazının arkasındaki perdenin gücü (tepe, yazının altı): beyaz
/// seramiği soldurmaz, koyu gövdeli araçta yazıyı okutur (KHV-HMI-034).
(double, double) dayVeil(BrewMethod m) => switch (m) {
  BrewMethod.dripMachine => (.94, .86),
  BrewMethod.aeropress || BrewMethod.mokaPot => (.8, .6),
  _ => (.65, .36),
};

/// Gündüz temasında sabah ışığı, gece temasında akşam ışığı (KB-048).
bool _isDay(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light;

/// Erişilebilirlik için sahnenin sözlü tarifi (KHV-HMI-031).
String sceneLabel(BrewMethod m) => switch (m) {
  BrewMethod.turkish => 'Bakır cezvede köpüren Türk kahvesi ve iki fincan',
  BrewMethod.v60 => 'Cam sürahinin üstünde beyaz seramik V60',
  BrewMethod.chemex => 'Ahşap yakalı cam Chemex',
  BrewMethod.espresso => 'Portafiltrenin altında cam fincanda espresso',
  BrewMethod.frenchPress => 'Cam ve çelik French press',
  BrewMethod.aeropress => 'Beyaz kupanın üstünde AeroPress',
  BrewMethod.dripMachine => 'Siyah filtre kahve makinesi ve cam sürahi',
  BrewMethod.mokaPot => 'Alüminyum moka pot ve iki fincan',
  BrewMethod.coldBrew => 'Cold brew kavanozu ve buzlu iki bardak',
};

/// Yöntemin fotogerçekçi canlı sahnesi (KB-047): [level] ilerledikçe sıvı
/// yükselir, dökme adımında ([pouring]) su akar, üstünde buhar yükselir.
/// Işığı temaya uyar (KB-048). Verilen alanı doldurur; ekran okuyucuya [sceneLabel] okunur. [animate]
/// kapalıyken veya "hareketi azalt" açıkken durağandır (KHV-HMI-024.1).
class BrewScene extends StatefulWidget {
  /// Bir sahne oluşturur.
  const BrewScene({
    super.key,
    required this.method,
    this.level,
    this.pouring = false,
    this.animate = true,
    this.alignment = const Alignment(0, -0.6),
    this.decorative = false,
    this.wide = false,
  });

  /// Gösterilecek yöntem.
  final BrewMethod method;

  /// Sıvı seviyesi, 0..1; `null` hazır (vitrin) hâli.
  final double? level;

  /// Su dökülüyor mu.
  final bool pouring;

  /// Buhar ve kamera hareketi oynasın mı.
  final bool animate;

  /// Taşan görselin hizası.
  final Alignment alignment;

  /// Yanında aynı bilgiyi veren metin varsa ekran okuyucudan gizlenir.
  final bool decorative;

  /// Geniş kadraj: ekipmanın bütünü ve çevresi görünür (ana sayfa, afiş).
  final bool wide;

  @override
  State<BrewScene> createState() => _BrewSceneState();
}

class _BrewSceneState extends State<BrewScene>
    with SingleTickerProviderStateMixin {
  static ui.FragmentProgram? _program;
  static Future<ui.FragmentProgram>? _loading;

  late final Ticker _ticker = createTicker((e) {
    _time.value = _base + e.inMicroseconds / 1e6;
  });
  final _time = ValueNotifier<double>(0);
  double _base = 0;
  ui.FragmentShader? _steam;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      _program ??= await (_loading ??= ui.FragmentProgram.fromAsset(
        'shaders/steam.frag',
      ));
      if (mounted) setState(() => _steam = _program!.fragmentShader());
    } on Exception {
      // Shader yoksa sahne buharsız gösterilir.
      _loading = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
    _precache();
  }

  @override
  void didUpdateWidget(BrewScene old) {
    super.didUpdateWidget(old);
    _sync();
    if (old.method != widget.method) _precache();
  }

  /// Demleme sırasında kare geçişi beklemesin.
  void _precache() {
    if (widget.level == null) return;
    final day = _isDay(context);
    for (final part in [
      if (sceneRegions.containsKey(widget.method))
        for (var i = 0; i < sceneFrames; i++) '_$i',
      if (scenePours.contains(widget.method)) '_pour',
    ]) {
      unawaited(
        precacheImage(
          AssetImage(sceneAsset(widget.method, part: part, day: day)),
          context,
          onError: (_, _) {},
        ),
      );
    }
  }

  void _sync() {
    if (widget.animate && AmbientMotion.of(context)) {
      if (!_ticker.isActive) unawaited(_ticker.start());
    } else if (_ticker.isActive) {
      _ticker.stop();
      _base = _time.value;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _steam?.dispose();
    super.dispose();
  }

  Widget _image(String asset, {double opacity = 1}) => Image.asset(
    asset,
    fit: BoxFit.fill,
    gaplessPlayback: true,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    opacity: opacity == 1 ? null : AlwaysStoppedAnimation(opacity),
    errorBuilder: (_, _, _) => const SizedBox.expand(),
  );

  @override
  Widget build(BuildContext context) {
    final m = widget.method;
    final region = sceneRegions[m];
    final steam = _steamAt[m];
    final still = MediaQuery.disableAnimationsOf(context);
    final fade = still ? Duration.zero : const Duration(milliseconds: 500);
    final level = widget.level;
    final day = _isDay(context);
    final stack = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -(sceneWide - 1) / 2 * _w,
          top: 0,
          width: sceneWide * _w,
          height: _h,
          child: _image(sceneAsset(m, day: day)),
        ),
        if (scenePours.contains(m))
          Positioned.fill(
            child: AnimatedOpacity(
              duration: fade,
              opacity: widget.pouring ? 1 : 0,
              child: _image(sceneAsset(m, part: '_pour', day: day)),
            ),
          ),
        if (level != null && region != null)
          Positioned.fromRect(
            rect: Rect.fromLTRB(
              region.$1 * _w,
              region.$2 * _h,
              region.$3 * _w,
              region.$4 * _h,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: level.clamp(0, 1)),
              duration: fade,
              builder: (context, v, _) {
                final f = v * (sceneFrames - 1);
                final lo = f.floor().clamp(0, sceneFrames - 1);
                final mix = f - lo;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _image(sceneAsset(m, part: '_$lo', day: day)),
                    if (mix > 0.01)
                      _image(
                        sceneAsset(m, part: '_${lo + 1}', day: day),
                        opacity: mix,
                      ),
                  ],
                );
              },
            ),
          ),
        if (_steam != null && steam != null && !still)
          Positioned(
            left: (steam.$1 - .28) * _w,
            top: (steam.$2 - .27) * _h,
            width: .56 * _w,
            height: .27 * _h,
            child: CustomPaint(
              painter: _SteamPainter(_steam!, _time, steam.$3),
            ),
          ),
      ],
    );
    return Semantics(
      image: !widget.decorative,
      label: widget.decorative ? null : sceneLabel(m),
      excludeSemantics: true,
      child: RepaintBoundary(
        child: ClipRect(
          child: AnimatedBuilder(
            animation: _time,
            // Kamera çok yavaş yaklaşıp uzaklaşır.
            builder: (context, child) => Transform.scale(
              scale: 1.015 + .015 * math.sin(_time.value / 6),
              alignment: widget.alignment,
              child: child,
            ),
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: widget.alignment,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: widget.wide ? sceneWide * _w : _w,
                height: _h,
                child: Center(
                  child: SizedBox(width: _w, height: _h, child: stack),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SteamPainter extends CustomPainter {
  _SteamPainter(this.shader, this.time, this.strength) : super(repaint: time);

  final ui.FragmentShader shader;
  final ValueNotifier<double> time;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time.value + 4)
      ..setFloat(3, strength);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_SteamPainter old) =>
      old.shader != shader || old.strength != strength;
}

/// Liste satırında yöntemin küçük fotoğrafı. Yanında her zaman yöntem adı
/// yazar; ekran okuyucuya süs olarak gizlidir (KB-047).
class SceneThumb extends StatelessWidget {
  /// Oluşturur.
  const SceneThumb(this.method, {super.key, this.size = 60});

  /// Yöntem.
  final BrewMethod method;

  /// Kenar uzunluğu.
  final double size;

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: ShapeBorderClipper(shape: AppTokens.shape()),
    child: ColoredBox(
      color: AppTokens.of(context).surfaceRecessed,
      child: Image.asset(
        sceneAsset(method, part: '_thumb', day: _isDay(context)),
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => SizedBox.square(dimension: size),
      ),
    ),
  );
}
