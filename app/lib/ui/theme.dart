import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

/// "Sohbet" görsel yönü: akşamüstü ışığı, gün batımı renkleri, masada iki
/// fincan (ürün sahibi kararı, KB-026). Widget kodunda doğrudan renk değeri
/// kullanılmaz; yalnız ColorScheme rolleri ve [SceneColors] kullanılır
/// (KHV-HMI-033). Koyu tema saf siyah/beyaz kullanmaz (KHV-HMI-036).
const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFF6A96C),
  onPrimary: Color(0xFF2B1E2F),
  primaryContainer: Color(0xFF6B3A54),
  onPrimaryContainer: Color(0xFFFCE7D6),
  secondary: Color(0xFFE2A0AE),
  onSecondary: Color(0xFF2B1E2F),
  secondaryContainer: Color(0xFF5A2F45),
  onSecondaryContainer: Color(0xFFFCE7D6),
  tertiary: Color(0xFFFBD38D),
  onTertiary: Color(0xFF2B1E2F),
  tertiaryContainer: Color(0xFF5C4A2A),
  onTertiaryContainer: Color(0xFFFCE7D6),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  // Ürün sahibi: "çok karanlık" (KB-040); zemin ve yüzeyler birkaç ton
  // açıldı, saf siyah yok (KHV-HMI-036), kontrast testli (KHV-HMI-034).
  surface: Color(0xFF3B2B42),
  onSurface: Color(0xFFFCE7D6),
  onSurfaceVariant: Color(0xFFEAD8E2),
  surfaceContainerLowest: Color(0xFF32243A),
  surfaceContainerLow: Color(0xFF433249),
  surfaceContainer: Color(0xFF4A3851),
  surfaceContainerHigh: Color(0xFF544159),
  surfaceContainerHighest: Color(0xFF5E4A64),
  outline: Color(0xFFB39CB9),
  outlineVariant: Color(0xFF6B5272),
  inverseSurface: Color(0xFFFCE7D6),
  onInverseSurface: Color(0xFF2B1E2F),
  inversePrimary: Color(0xFF8A4A1F),
  shadow: Color(0xFF120C14),
  scrim: Color(0xFF120C14),
  surfaceTint: Color(0xFFF6A96C),
);

const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF9A4119),
  onPrimary: Color(0xFFFFFBF7),
  primaryContainer: Color(0xFFFFD9C2),
  onPrimaryContainer: Color(0xFF3A1606),
  secondary: Color(0xFF8E3D57),
  onSecondary: Color(0xFFFFFBF7),
  secondaryContainer: Color(0xFFFFD9E2),
  onSecondaryContainer: Color(0xFF3A0A1C),
  tertiary: Color(0xFF6E5A10),
  onTertiary: Color(0xFFFFFBF7),
  tertiaryContainer: Color(0xFFF9E08A),
  onTertiaryContainer: Color(0xFF221B00),
  error: Color(0xFFBA1A1A),
  onError: Color(0xFFFFFBF7),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF410002),
  surface: Color(0xFFFFF4EA),
  onSurface: Color(0xFF2B1E2F),
  onSurfaceVariant: Color(0xFF5B4260),
  surfaceContainerLowest: Color(0xFFFFFBF7),
  surfaceContainerLow: Color(0xFFFBEADB),
  surfaceContainer: Color(0xFFF6E0CF),
  surfaceContainerHigh: Color(0xFFF1D6C3),
  surfaceContainerHighest: Color(0xFFEBCCB7),
  outline: Color(0xFF85727F),
  outlineVariant: Color(0xFFD8C2CC),
  inverseSurface: Color(0xFF2B1E2F),
  onInverseSurface: Color(0xFFFCE7D6),
  inversePrimary: Color(0xFFF6A96C),
  shadow: Color(0xFF2B1E2F),
  scrim: Color(0xFF2B1E2F),
  surfaceTint: Color(0xFF9A4119),
);

/// Ana ekran sahnesi ve yöntem çizimlerinin renkleri (KB-026). Çizim olduğu
/// için ColorScheme rollerine bağlanmaz. Sistemin gündüz/gece ayarını izler:
/// koyu temada gün batımı, açık temada sabah ışığı (KB-040).
@immutable
class SceneColors extends ThemeExtension<SceneColors> {
  /// Varsayılan "Sohbet" sahne renkleri.
  const SceneColors({
    this.sky = const [
      Color(0xFF4F3657),
      Color(0xFF7A4562),
      Color(0xFFB9566A),
      Color(0xFFE98A6B),
      Color(0xFFF6B27A),
    ],
    this.sun = const Color(0xFFFBD38D),
    this.ridge = const Color(0xFF5C3A58),
    this.sea = const Color(0xFF4A3A5C),
    this.glint = const Color(0xFFF6B27A),
    this.table = const Color(0xFF5C3C50),
    this.foam = const Color(0xFFFCE7D6),
    this.saucer = const Color(0xFFE2CFDA),
    this.apricot = const Color(0xFFF6A96C),
    this.copper = const Color(0xFFB9566A),
    this.coffee = const Color(0xFF6B3A2E),
    this.crema = const Color(0xFFC9874F),
    this.iced = const Color(0xFF8C5A3C),
    this.glass = const Color(0xFFC9B3C2),
    this.metal = const Color(0xFF8E7896),
    this.text = const Color(0xFFFCE7D6),
  });

  /// Açık tema: sabah ışığı. Yazı ve çizgiler koyu; demleme penceresi
  /// orta tonda, açık su ve buhar okunur (KB-040).
  static const day = SceneColors(
    sky: [
      Color(0xFFBFD8EA),
      Color(0xFFD6E4EE),
      Color(0xFFF3E3D3),
      Color(0xFFF8CDAA),
      Color(0xFFF6B27A),
    ],
    sun: Color(0xFFFFC870),
    ridge: Color(0xFF9E7E98),
    sea: Color(0xFF6E8FAA),
    glint: Color(0xFFFFF4EA),
    table: Color(0xFFB98F78),
    text: Color(0xFF2B1E2F),
  );

  /// Gökyüzü bantları, yukarıdan ufka.
  final List<Color> sky;

  /// Güneş.
  final Color sun;

  /// Uzak tepeler.
  final Color ridge;

  /// Deniz.
  final Color sea;

  /// Denizdeki ışık çizgileri.
  final Color glint;

  /// Masa.
  final Color table;

  /// Köpük, açık fincan, buhar.
  final Color foam;

  /// Fincan tabağı.
  final Color saucer;

  /// Kayısı vurgu (ikinci fincan, damlatıcı).
  final Color apricot;

  /// Bakır (cezve, kapaklar).
  final Color copper;

  /// Demlenmiş kahve.
  final Color coffee;

  /// Espresso kreması.
  final Color crema;

  /// Buzlu kahve.
  final Color iced;

  /// Cam.
  final Color glass;

  /// Metal (makine, piston).
  final Color metal;

  /// Sahne üstündeki yazı.
  final Color text;

  @override
  SceneColors copyWith() => this;

  @override
  SceneColors lerp(SceneColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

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
  final scheme = brightness == Brightness.dark ? _darkScheme : _lightScheme;
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'Figtree',
  );
  final text = base.textTheme;
  const stadium = StadiumBorder();
  return base.copyWith(
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    scaffoldBackgroundColor: scheme.surface,
    extensions: [
      if (brightness == Brightness.dark)
        const SceneColors()
      else
        SceneColors.day,
    ],
    // Gövde metni M3 bodyLarge: 16 sp (KHV-HMI-028).
    textTheme: text.copyWith(
      headlineLarge: text.headlineLarge?.copyWith(fontWeight: FontWeight.w800),
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: scheme.surface,
      titleTextStyle: text.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    listTileTheme: const ListTileThemeData(minVerticalPadding: 8),
    filledButtonTheme: const FilledButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(stadium)),
    ),
    outlinedButtonTheme: const OutlinedButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(stadium)),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant),
      selectedColor: scheme.primary,
      checkmarkColor: scheme.onPrimary,
      secondaryLabelStyle: TextStyle(color: scheme.onPrimary),
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainer),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      indicatorColor: scheme.primaryContainer,
      surfaceTintColor: scheme.surfaceContainerLowest,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
    ),
    snackBarTheme: SnackBarThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
