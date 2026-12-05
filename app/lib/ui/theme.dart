import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

import 'package:lucide_icons_flutter/lucide_icons_300.dart';

export '../theme/app_tokens.dart';

/// Uygulama teması: "Enstrüman" arayüz dili (KB-046). Renkler
/// yalnız [AppTokens]'tan gelir (KHV-HMI-033); `ColorScheme.fromSeed`
/// kullanılmaz, M3 renk tonlaması ve mürekkep dalgası kapalıdır.
ColorScheme _scheme(AppTokens t, Brightness b) => ColorScheme(
  brightness: b,
  // Birincil eylem ve etkin durum tek parlak vurgu rengindedir (KB-046).
  primary: t.accentFill,
  onPrimary: t.onAccentFill,
  primaryContainer: t.surfaceRecessed,
  onPrimaryContainer: t.inkPrimary,
  secondary: t.inkMuted,
  onSecondary: t.canvas,
  secondaryContainer: t.surfaceRecessed,
  onSecondaryContainer: t.inkPrimary,
  tertiary: t.accentFill,
  onTertiary: t.onAccentFill,
  tertiaryContainer: t.surfaceRecessed,
  onTertiaryContainer: t.inkPrimary,
  // Hata ve geri alınamaz işlem uyarı rengini kullanır; renk yanında
  // simge ve metin vardır (KHV-HMI-035).
  error: t.alert,
  onError: t.onAlert,
  errorContainer: t.surfaceRecessed,
  onErrorContainer: t.inkPrimary,
  surface: t.canvas,
  onSurface: t.inkPrimary,
  onSurfaceVariant: t.inkMuted,
  surfaceContainerLowest: t.canvas,
  surfaceContainerLow: t.canvas,
  surfaceContainer: t.surfaceRecessed,
  surfaceContainerHigh: t.surfaceRecessed,
  surfaceContainerHighest: t.surfaceRecessed,
  outline: t.inkMuted,
  outlineVariant: t.hairline,
  inverseSurface: t.inkPrimary,
  onInverseSurface: t.canvas,
  inversePrimary: t.canvas,
  shadow: t.inkPrimary,
  scrim: t.inkPrimary,
  surfaceTint: t.canvas,
);

/// El yazısı notlar için yazı stili ("bir arkadaşın notu", KB-026).
TextStyle handwriting(BuildContext context, {double size = 24, Color? color}) =>
    TextStyle(
      fontFamily: 'Caveat',
      fontWeight: FontWeight.w700,
      fontSize: size,
      height: 1.1,
      color: color ?? Theme.of(context).colorScheme.primary,
    );

ThemeData buildTheme(Brightness brightness) {
  final t = brightness == Brightness.dark ? AppTokens.dark : AppTokens.light;
  final scheme = _scheme(t, brightness);
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: AppTokens.fontSans,
    // Mürekkep dalgası yok; basışta ölçek ve ton değişir (KB-045, KB-046).
    splashFactory: NoSplash.splashFactory,
    highlightColor: t.surfaceRecessed,
    splashColor: t.surfaceRecessed,
  );
  final text = base.textTheme;
  // Kesik köşe (KB-046).
  final control = AppTokens.chamfer();
  return base.copyWith(
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    scaffoldBackgroundColor: t.canvas,
    dividerColor: t.hairline,
    extensions: [
      t,
      if (brightness == Brightness.dark)
        const SceneColors()
      else
        SceneColors.day,
    ],
    // Gövde metni 16 sp (KHV-HMI-028.1); başlıklar sıkı aralıklı.
    textTheme: text.copyWith(
      headlineLarge: t.display(size: 40),
      headlineMedium: t.screenTitle,
      headlineSmall: t.screenTitle.copyWith(fontSize: 24),
      titleLarge: t.title,
      titleMedium: t.title.copyWith(fontSize: 17),
      titleSmall: t.title.copyWith(fontSize: 15),
      bodyLarge: t.body,
      bodyMedium: t.body.copyWith(fontSize: 15),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: t.canvas,
      foregroundColor: t.inkPrimary,
      surfaceTintColor: t.canvas,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: t.title,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: t.surfaceRecessed,
      shape: control,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: t.accent,
      unselectedLabelColor: t.inkMuted,
      labelStyle: t.micro.copyWith(fontSize: 12),
      unselectedLabelStyle: t.micro.copyWith(fontSize: 12),
      indicatorColor: t.accent,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: t.hairline,
      overlayColor: WidgetStatePropertyAll(t.canvas.withValues(alpha: 0)),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: AppTokens.chamfer(cut: 4),
      side: BorderSide(color: t.hairline, width: 1.5),
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.accentFill : null,
      ),
      checkColor: WidgetStatePropertyAll(t.onAccentFill),
    ),
    dividerTheme: DividerThemeData(color: t.hairline, thickness: 0.5),
    listTileTheme: const ListTileThemeData(minVerticalPadding: 8),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(control)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(control),
        side: WidgetStatePropertyAll(BorderSide(color: t.accent, width: 1)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(control)),
    ),
    chipTheme: ChipThemeData(
      shape: control,
      side: BorderSide(color: t.hairline),
      backgroundColor: t.canvas,
      selectedColor: t.surfaceRecessed,
      checkmarkColor: t.inkPrimary,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      selectedIcon: const Icon(LucideIcons300.check, size: 18),
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(control),
        side: WidgetStatePropertyAll(BorderSide(color: t.hairline)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? t.accent.withValues(alpha: 0.14)
              : t.canvas.withValues(alpha: 0),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? t.accent : t.inkMuted,
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(control)),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 2,
      activeTrackColor: t.accent,
      inactiveTrackColor: t.hairline,
      thumbColor: t.accent,
      overlayColor: t.accent.withValues(alpha: 0.12),
      trackShape: const RectangularSliderTrackShape(),
      thumbShape: const _ChamferThumb(),
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(t.surfaceRecessed),
      shape: WidgetStatePropertyAll(control),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.canvas,
      indicatorColor: t.surfaceRecessed,
      surfaceTintColor: t.canvas,
      elevation: 0,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 0,
      highlightElevation: 0,
      backgroundColor: t.accentFill,
      foregroundColor: t.onAccentFill,
      shape: control,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.canvas,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusSheet),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.canvas,
      elevation: 0,
      shape: control,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: t.canvas,
      elevation: 0,
      shape: AppTokens.chamfer(side: BorderSide(color: t.hairline)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.surfaceRecessed,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: t.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: t.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: t.accent),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.inkPrimary,
      contentTextStyle: t.body.copyWith(color: t.canvas, fontSize: 15),
      elevation: 0,
      shape: control,
      behavior: SnackBarBehavior.floating,
    ),
    // Platform varsayılan geçişi (iOS'ta kenardan geri kaydırma), süre
    // 400 ms'yi aşmaz (KHV-HMI-027, HMI-029).
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: AndroidPageTransitions(),
        TargetPlatform.iOS: IosPageTransitions(),
      },
    ),
  );
}

/// Android sistem geçişi (öngörülü geri dahil), 300 ms (KHV-HMI-029;
/// varsayılan 450 ms).
class AndroidPageTransitions extends PredictiveBackPageTransitionsBuilder {
  /// Oluşturur.
  const AndroidPageTransitions();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);
}

/// iOS itme geçişi ve kenardan geri kaydırma, 350 ms (yerel iOS'a yakın;
/// KHV-HMI-027, HMI-029; Flutter varsayılanı 500 ms).
class IosPageTransitions extends CupertinoPageTransitionsBuilder {
  /// Oluşturur.
  const IosPageTransitions();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 350);
}

/// Kaydırıcı tutamağı: kesik köşeli kare, yuvarlak değil (KB-046).
class _ChamferThumb extends SliderComponentShape {
  const _ChamferThumb();

  static const double _size = 18;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(_size);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final rect = Rect.fromCenter(center: center, width: _size, height: _size);
    final path = AppTokens.chamfer(cut: 5).getOuterPath(rect);
    context.canvas.drawPath(
      path,
      Paint()..color = sliderTheme.thumbColor ?? sliderTheme.activeTrackColor!,
    );
  }
}
