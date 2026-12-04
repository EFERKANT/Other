import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

export 'package:lucide_icons_flutter/lucide_icons_300.dart' show LucideIcons300;

/// Dokunsal arayüzün ortak parçaları (KB-045). Varsayılan Material kromu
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
              color: onPressed == null ? t.hairline : t.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Birincil düğme biçimi.
enum TactileButtonKind {
  /// Mürekkep dolgu (birincil).
  ink,

  /// Vurgu dolgu (en önemli tek eylem; ekranın %10'undan azı).
  accent,

  /// Gömülü yüzey (ikincil).
  recessed,
}

/// Dikdörtgen düğme, 6 px köşe, yaylı basış (KB-045).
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
    final (bg, fg) = switch (kind) {
      TactileButtonKind.ink => (t.inkPrimary, t.canvas),
      TactileButtonKind.accent => (t.accentFill, t.onAccentFill),
      TactileButtonKind.recessed => (t.surfaceRecessed, t.inkPrimary),
    };
    final disabled = onPressed == null;
    final child = Container(
      constraints: const BoxConstraints(minHeight: 52, minWidth: 52),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      decoration: BoxDecoration(
        color: disabled ? t.surfaceRecessed : bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusControl),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: disabled ? t.inkMuted : fg),
            const SizedBox(width: AppTokens.s2),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: t.body.copyWith(
                fontWeight: FontWeight.w700,
                color: disabled ? t.inkMuted : fg,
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

/// Tek seçimli etiket sırası: seçilenin altında mürekkep çizgisi; yeniden
/// dokunmak seçimi kaldırabilir. Material çipinin yerine (KB-045).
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
    final t = AppTokens.of(context);
    final items = [
      for (final MapEntry(:key, value: label) in options.entries)
        TactileChoiceItem(
          label: label,
          selected: key == selected,
          onTap: () => onSelected(key),
          tokens: t,
        ),
    ];
    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.gutter),
        child: Row(children: items),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.gutter),
      child: Wrap(children: items),
    );
  }
}

/// [TactileChoice] içindeki tek seçenek; altında seçim çizgisi (KB-045).
class TactileChoiceItem extends StatelessWidget {
  const TactileChoiceItem({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.tokens,
  });

  /// Görünen etiket (büyük harfe çevrilmeden önceki hâli).
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final AppTokens tokens;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      // test: dokunsal parçalar: seçim
      child: PressScale(
        onPressed: onTap,
        // Yalnız içerik kadar geniş; dokunma alanı en az 48 dp yüksek.
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.minTouch),
          padding: const EdgeInsetsDirectional.fromSTEB(
            0,
            AppTokens.s3,
            AppTokens.s4 + AppTokens.s1,
            AppTokens.s3,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                trUpper(label),
                style: t.micro.copyWith(
                  letterSpacing: 1,
                  color: selected ? t.inkPrimary : t.inkMuted,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 2,
                width: 18,
                child: ColoredBox(color: selected ? t.inkPrimary : t.canvas),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kenardan kenara ekran başlığı: üstte mikro etiket ve eylemler, altta
/// sola yaslı dev başlık. Sistem çubuğunun arkasına zemin rengi taşar,
/// boşluk güvenli alandan elle verilir (KHV-HMI-026.1, KB-045).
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
        AppTokens.s4,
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
              child: Text(title, style: t.display(size: titleSize)),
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

/// Alt gezinme: kıl çizgiyle ayrılmış anahtar sırası; etkin hedefin üstünde
/// vurgu rengi nokta (KHV-HMI-027, KB-045). İkon ve etiket birlikte.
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
    return ColoredBox(
      color: t.canvas,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Hairline(),
          Padding(
            padding: EdgeInsets.only(bottom: bottom),
            child: Row(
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
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox.square(
                                dimension: 6,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: i == selectedIndex
                                        ? t.accent
                                        : t.canvas,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              IconTheme(
                                data: IconThemeData(
                                  size: 22,
                                  color: i == selectedIndex
                                      ? t.inkPrimary
                                      : t.inkMuted,
                                ),
                                child: item.icon,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                trUpper(item.label),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.micro.copyWith(
                                  fontSize: 10,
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
        ],
      ),
    );
  }
}
