import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

export 'package:lucide_icons_flutter/lucide_icons_300.dart' show LucideIcons300;

/// Dokunsal arayüzün ortak parçaları (KB-045, "Enstrüman" dili KB-046). Varsayılan Material kromu
/// (AppBar, NavigationBar, ListTile, Card, AlertDialog) yerine bunlar
/// kullanılır; ölçüler [AppTokens]'tan gelir.

/// Bir fiziksel piksellik kıl çizgi; kenardan kenara (KB-045).
class Hairline extends StatelessWidget {
  const Hairline({super.key, this.indent = 0});

  /// Sol girinti.
  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: indent),
    child: SizedBox(
      height: AppTokens.hairlineWidth(context),
      width: double.infinity,
      child: ColoredBox(color: AppTokens.of(context).hairline),
    ),
  );
}

/// 11 px büyük harf, geniş aralıklı mikro etiket. Türkçe büyük harf
/// dönüşümü yerel kurala göre yapılır (i → İ).
class MicroLabel extends StatelessWidget {
  const MicroLabel(this.text, {super.key, this.color, this.semanticsLabel});

  final String text;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Text(
    trUpper(text),
    semanticsLabel: semanticsLabel ?? text,
    style: AppTokens.of(context).micro.copyWith(color: color),
  );
}

/// Türkçe büyük harf: i → İ, ı → I.
String trUpper(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Basınca yaylı küçülme ve dokunsal geri bildirim; mürekkep dalgası yok
/// (KB-045). Sistem "hareketi azalt" açıkken ölçek değişmez (KHV-HMI-024.1).
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    required this.onPressed,
    this.primary = false,
    this.scale = 0.97,
  });

  final Widget child;
  final VoidCallback? onPressed;

  /// Birincil durum değişimi: orta şiddette titreşim.
  final bool primary;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController.unbounded(vsync: this, value: 1);

  /// Sistemin "hareketi azalt" ayarı; dokunma iptali söküm sırasında
  /// gelebildiği için bağlamdan değil buradan okunur.
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
  }

  void _to(double target) {
    if (_still) {
      _c.value = 1;
      return;
    }
    _c.animateWith(
      SpringSimulation(AppTokens.tactileSpring, _c.value, target, 0),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    // test: dokunsal parçalar: basınca küçülür
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _to(widget.scale) : null,
      onTapCancel: enabled ? () => _to(1) : null,
      onTapUp: enabled ? (_) => _to(1) : null,
      onTap: enabled
          ? () {
              widget.primary
                  ? HapticFeedback.mediumImpact()
                  : HapticFeedback.lightImpact();
              widget.onPressed!();
            }
          : null,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) =>
            Transform.scale(scale: _c.value, child: child),
        child: widget.child,
      ),
    );
  }
}

/// Simge düğmesi: 48 dp dokunma alanı, tek renk ince çizgi simge, renkli
/// zemin yok (KHV-HMI-025.1, KB-045).
class TactileIconButton extends StatelessWidget {
  const TactileIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 22,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    // Tooltip ekran okuyucu etiketini de verir.
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        // test: dokunsal parçalar: simge düğmesi
        child: PressScale(
          onPressed: onPressed,
          child: SizedBox.square(
            dimension: AppTokens.minTouch,
            child: Icon(
              icon,
              size: size,
              color: onPressed == null ? t.hairline : t.accent,
            ),
          ),
        ),
      ),
    );
  }
}

/// Birincil düğme biçimi.
enum TactileButtonKind {
  /// Çizgili (ikincil).
  ink,

  /// Işıklı vurgu dolgusu (en önemli tek eylem; ekranın %10'undan azı).
  accent,

  /// Gömülü panel (üçüncül).
  recessed,
}

/// Kesik köşeli düğme, yaylı basış (KB-045, KB-046).
class TactileButton extends StatelessWidget {
  const TactileButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = TactileButtonKind.ink,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final TactileButtonKind kind;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final disabled = onPressed == null;
    final accent = kind == TactileButtonKind.accent && !disabled;
    final (bg, fg, side) = switch (kind) {
      _ when disabled => (t.surfaceRecessed, t.inkMuted, BorderSide.none),
      TactileButtonKind.accent => (
        t.accentFill,
        t.onAccentFill,
        BorderSide.none,
      ),
      TactileButtonKind.ink => (
        t.canvas.withValues(alpha: 0),
        t.inkPrimary,
        BorderSide(color: t.accent),
      ),
      TactileButtonKind.recessed => (
        t.surfaceRecessed,
        t.inkPrimary,
        BorderSide(color: t.hairline),
      ),
    };
    final child = Container(
      constraints: const BoxConstraints(minHeight: 52, minWidth: 52),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      decoration: ShapeDecoration(
        color: bg,
        shape: AppTokens.chamfer(
          cut: accent ? AppTokens.radiusPrimary : AppTokens.radiusControl,
          side: side,
        ),
        shadows: accent ? t.glowShadow(blur: 26) : null,
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: AppTokens.s2),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: t.body.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: accent ? 1.6 : 0.4,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      enabled: !disabled,
      // test: dokunsal parçalar: düğme
      child: PressScale(
        onPressed: onPressed,
        primary: kind != TactileButtonKind.recessed,
        child: child,
      ),
    );
  }
}

/// Tek seçimli kesik köşeli anahtar sırası; seçilen ışıklı çerçeveli.
/// Yeniden dokunmak seçimi kaldırabilir. Material çipinin yerine (KB-045,
/// KB-046).
class TactileChoice<T> extends StatelessWidget {
  const TactileChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.scrollable = false,
  });

  /// Değer → görünen etiket.
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T> onSelected;

  /// Dar ekranda yana kayar; değilse alt satıra geçer.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final MapEntry(:key, value: label) in options.entries)
        TactileChoiceItem(
          label: label,
          selected: key == selected,
          onTap: () => onSelected(key),
        ),
    ];
    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.gutter,
          vertical: AppTokens.s2,
        ),
        child: Row(
          children: [
            for (final i in items)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: i,
              ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.gutter,
        AppTokens.s2,
        AppTokens.gutter,
        AppTokens.s2,
      ),
      child: Wrap(spacing: 6, runSpacing: 6, children: items),
    );
  }
}

/// [TactileChoice] içindeki tek seçenek (KB-046).
class TactileChoiceItem extends StatelessWidget {
  const TactileChoiceItem({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  /// Görünen etiket (büyük harfe çevrilmeden önceki hâli).
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      // test: dokunsal parçalar: seçim
      child: PressScale(
        onPressed: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppTokens.minTouch,
            minWidth: AppTokens.minTouch,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
          decoration: ShapeDecoration(
            color: selected
                ? t.accent.withValues(alpha: 0.14)
                : t.canvas.withValues(alpha: 0),
            shape: AppTokens.chamfer(
              side: BorderSide(color: selected ? t.accent : t.hairline),
            ),
            shadows: selected ? t.glowShadow(blur: 14, strength: 0.6) : null,
          ),
          // Yalnız içerik kadar geniş, dikeyde ortalı.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                trUpper(label),
                style: t.micro.copyWith(
                  fontSize: 12,
                  letterSpacing: 1.1,
                  color: selected ? t.inkPrimary : t.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kenardan kenara ekran başlığı: üstte mikro etiket ve eylemler, altta
/// büyük harfli ışıklı başlık (renk kaymalı). Sistem çubuğunun arkasına
/// zemin taşar, boşluk güvenli alandan elle verilir (KHV-HMI-026.1, KB-045,
/// KB-046).
class EdgeHeader extends StatelessWidget {
  const EdgeHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.actions = const [],
    this.leading,
    this.titleSize = 44,
  });

  final String title;
  final String? eyebrow;
  final List<Widget> actions;
  final Widget? leading;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.gutter,
        top + AppTokens.s2,
        AppTokens.s2,
        AppTokens.s3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ?leading,
              if (eyebrow != null)
                Expanded(child: MicroLabel(eyebrow!))
              else
                const Spacer(),
              ...actions,
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppTokens.s3),
            child: Semantics(
              header: true,
              label: title,
              excludeSemantics: true,
              child: GlitchText(
                trUpper(title),
                style: t.display(size: titleSize),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Alt gezinme hedefi.
class TactileNavItem {
  const TactileNavItem({required this.label, required this.icon});

  final String label;
  final Widget icon;
}

/// Alt gezinme: ince ışık çizgisiyle ayrılmış anahtar sırası; etkin hedefin
/// üstünde ışıklı çubuk (KHV-HMI-027, KB-045, KB-046). İkon ve etiket
/// birlikte.
class TactileNavBar extends StatelessWidget {
  const TactileNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<TactileNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surfaceRecessed,
        border: Border(top: BorderSide(color: t.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, item) in items.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == selectedIndex,
                  label: item.label,
                  excludeSemantics: true,
                  // test: alt gezinme 4 hedefli
                  child: PressScale(
                    onPressed: () => onSelected(i),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 64),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 16,
                            height: 2,
                            decoration: BoxDecoration(
                              color: i == selectedIndex ? t.accent : t.hairline,
                              boxShadow: i == selectedIndex
                                  ? t.glowShadow(blur: 8)
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 6),
                          IconTheme(
                            data: IconThemeData(
                              size: 22,
                              color: i == selectedIndex ? t.accent : t.inkMuted,
                            ),
                            child: item.icon,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            trUpper(item.label),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.micro.copyWith(
                              letterSpacing: 1,
                              color: i == selectedIndex
                                  ? t.inkPrimary
                                  : t.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Sürekli süs hareketlerinin (tarama ışığı, dönen gösterge, renk kayması)
/// genel anahtarı. Sistemin "hareketi azalt" ayarı açıkken zaten durur
/// (KHV-HMI-024.1); bu anahtar pil tasarrufu ve `pumpAndSettle` kullanan
/// testler içindir (KB-046).
abstract final class AmbientMotion {
  /// Sürekli süs hareketleri açık mı.
  static bool enabled = true;

  /// Bu bağlamda süs hareketi oynatılabilir mi.
  static bool of(BuildContext context) =>
      enabled && !MediaQuery.disableAnimationsOf(context);
}

/// Ekranın arkasındaki tarama çizgileri ve yavaşça aşağı akan tarama
/// ışığı (KB-046). Dokunmayı engellemez; ekran okuyucuya görünmez.
class ScanlineBackdrop extends StatefulWidget {
  const ScanlineBackdrop({super.key, required this.child});

  final Widget child;

  @override
  State<ScanlineBackdrop> createState() => _ScanlineBackdropState();
}

class _ScanlineBackdropState extends State<ScanlineBackdrop>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AmbientMotion.of(context)) {
      if (!_c.isAnimating) unawaited(_c.repeat());
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _ScanPainter(t: t, band: _c),
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _ScanPainter extends CustomPainter {
  _ScanPainter({required this.t, required this.band}) : super(repaint: band);

  final AppTokens t;
  final Animation<double> band;

  @override
  void paint(Canvas canvas, Size size) {
    // Arkada merkezden yayılan hafif ışık.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.45),
          radius: 0.9,
          colors: [
            t.accent.withValues(alpha: t.glowStrength * 0.16),
            t.canvas.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    final line = Paint()..color = t.accent.withValues(alpha: 0.045);
    for (var y = 0.0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), line);
    }
    if (band.isAnimating || band.value > 0) {
      final top = -120 + (size.height + 240) * band.value;
      final r = Rect.fromLTWH(0, top, size.width, 120);
      canvas.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              t.accent.withValues(alpha: 0),
              t.accent.withValues(alpha: 0.07),
              t.accent.withValues(alpha: 0),
            ],
          ).createShader(r),
      );
    }
  }

  @override
  bool shouldRepaint(_ScanPainter old) => old.t != t;
}

/// Bir alanın dört köşesine ince köşe çerçevesi (HUD) çizer (KB-046).
class CornerFrame extends StatelessWidget {
  const CornerFrame({super.key, required this.child, this.arm = 18});

  final Widget child;

  /// Köşe kolunun uzunluğu.
  final double arm;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _CornerPainter(AppTokens.of(context).accent, arm),
    child: child,
  );
}

class _CornerPainter extends CustomPainter {
  _CornerPainter(this.color, this.arm);

  final Color color;
  final double arm;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0, arm)
      ..lineTo(0, 0)
      ..lineTo(arm, 0)
      ..moveTo(s.width - arm, 0)
      ..lineTo(s.width, 0)
      ..lineTo(s.width, arm)
      ..moveTo(s.width, s.height - arm)
      ..lineTo(s.width, s.height)
      ..lineTo(s.width - arm, s.height)
      ..moveTo(arm, s.height)
      ..lineTo(0, s.height)
      ..lineTo(0, s.height - arm);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_CornerPainter old) =>
      old.color != color || old.arm != arm;
}

/// Ölçüm göstergesi: dışta yavaş dönen çentik halkası, içte ters dönen
/// kesikli halka ve ışıklı ilerleme yayı; ortada [child] (KB-046).
/// [progress] 0..1.
class GaugeRing extends StatefulWidget {
  const GaugeRing({
    super.key,
    required this.progress,
    required this.child,
    this.size = 232,
  });

  final double progress;
  final Widget child;
  final double size;

  @override
  State<GaugeRing> createState() => _GaugeRingState();
}

class _GaugeRingState extends State<GaugeRing>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AmbientMotion.of(context)) {
      if (!_c.isAnimating) unawaited(_c.repeat());
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: CustomPaint(
      painter: _GaugePainter(
        t: AppTokens.of(context),
        turn: _c,
        progress: widget.progress.clamp(0, 1),
      ),
      child: Center(child: widget.child),
    ),
  );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.t, required this.turn, required this.progress})
    : super(repaint: turn);

  final AppTokens t;
  final Animation<double> turn;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final a = turn.value * 2 * math.pi;
    // Dış çentik halkası.
    final tick = Paint()
      ..color = t.accent.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (var i = 0; i < 60; i++) {
      final ang = a + i * math.pi / 30;
      final len = i % 5 == 0 ? 10.0 : 5.0;
      final d = Offset(math.cos(ang), math.sin(ang));
      canvas.drawLine(c + d * (r - len), c + d * r, tick);
    }
    // İçte ters dönen kesikli halka.
    final dash = Paint()
      ..color = t.accent.withValues(alpha: 0.4)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final r2 = r - 18;
    for (var i = 0; i < 48; i++) {
      final start = -a * 1.6 + i * math.pi / 24;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r2),
        start,
        math.pi / 48,
        false,
        dash,
      );
    }
    // İlerleme yayı: iz ve ışıklı dolu kısım.
    final r3 = r - 30;
    final rect = Rect.fromCircle(center: c, radius: r3);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi,
      false,
      Paint()
        ..color = t.accent.withValues(alpha: 0.14)
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke,
    );
    final sweep = 2 * math.pi * progress;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = t.accent.withValues(alpha: t.glowStrength)
        ..strokeWidth = 10
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = t.accent
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.t != t || old.progress != progress;
}

/// Işıklı başlık; arada bir kısa renk kayması (glitch) yapar. "Hareketi
/// azalt" açıkken durağandır (KHV-HMI-024.1, KB-046).
class GlitchText extends StatefulWidget {
  const GlitchText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<GlitchText> createState() => _GlitchTextState();
}

class _GlitchTextState extends State<GlitchText> {
  Timer? _timer;
  double _shift = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (AmbientMotion.of(context)) {
      _timer = Timer.periodic(const Duration(seconds: 6), (_) => _kick());
    } else {
      _shift = 0;
    }
  }

  Future<void> _kick() async {
    for (final s in const [2.0, -1.0, 0.0]) {
      if (!mounted) return;
      setState(() => _shift = s);
      await Future<void>.delayed(const Duration(milliseconds: 60));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final base = widget.style;
    return Transform.translate(
      offset: Offset(_shift, 0),
      child: Text(
        widget.text,
        style: base.copyWith(
          shadows: [
            ...?base.shadows,
            Shadow(
              color: t.aberration.withValues(alpha: 0.35),
              offset: Offset(2 + _shift, 0),
            ),
            Shadow(
              color: t.accent.withValues(alpha: 0.35),
              offset: Offset(-2 - _shift, 0),
            ),
          ],
        ),
      ),
    );
  }
}
