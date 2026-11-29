import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

/// Göz yormayan renk dili (KB-041, K-9): sıcak nötr zemin, tek vurgu rengi
/// (süt köpüğü kahvesi); "Sohbet" sahnesi yumuşak tonlarla kalır (KB-026). Widget kodunda doğrudan renk değeri
/// kullanılmaz; yalnız ColorScheme rolleri ve [SceneColors] kullanılır
/// (KHV-HMI-033). Koyu tema saf siyah/beyaz kullanmaz (KHV-HMI-036).
const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFD2B08F),
  onPrimary: Color(0xFF2A2624),
  primaryContainer: Color(0xFF4A3C31),
  onPrimaryContainer: Color(0xFFF1E2D3),
  secondary: Color(0xFFC9BBAF),
  onSecondary: Color(0xFF2A2624),
  secondaryContainer: Color(0xFF4A433E),
  onSecondaryContainer: Color(0xFFEFE9E3),
  tertiary: Color(0xFFB5C4AE),
  onTertiary: Color(0xFF232A20),
  tertiaryContainer: Color(0xFF3A4535),
  onTertiaryContainer: Color(0xFFDDE8D6),
  error: Color(0xFFF2B8B5),
  onError: Color(0xFF601410),
  errorContainer: Color(0xFF8C1D18),
  onErrorContainer: Color(0xFFF9DEDC),
  surface: Color(0xFF35302D),
  onSurface: Color(0xFFEFE9E3),
  onSurfaceVariant: Color(0xFFC7BCB1),
  surfaceContainerLowest: Color(0xFF2E2A27),
  surfaceContainerLow: Color(0xFF3C3633),
  surfaceContainer: Color(0xFF423C38),
  surfaceContainerHigh: Color(0xFF4B4440),
  surfaceContainerHighest: Color(0xFF554D48),
  outline: Color(0xFF9A8F85),
  outlineVariant: Color(0xFF625953),
  inverseSurface: Color(0xFFEFE9E3),
  onInverseSurface: Color(0xFF2A2624),
  inversePrimary: Color(0xFF7A5A43),
  shadow: Color(0xFF161412),
  scrim: Color(0xFF161412),
  surfaceTint: Color(0xFFD2B08F),
);

const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF7A5A43),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFF3ECE4),
  onPrimaryContainer: Color(0xFF3A2A1E),
  secondary: Color(0xFF6B5E55),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFECE6E0),
  onSecondaryContainer: Color(0xFF2B2724),
  tertiary: Color(0xFF5E6B5A),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFE6EBE3),
  onTertiaryContainer: Color(0xFF1F271D),
  error: Color(0xFFB3261E),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFF9DEDC),
  onErrorContainer: Color(0xFF410E0B),
  surface: Color(0xFFF6F4F1),
  onSurface: Color(0xFF2B2724),
  onSurfaceVariant: Color(0xFF615851),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFFFFFFF),
  surfaceContainer: Color(0xFFEFEBE6),
  surfaceContainerHigh: Color(0xFFE9E4DE),
  surfaceContainerHighest: Color(0xFFE2DBD3),
  outline: Color(0xFF857B73),
  outlineVariant: Color(0xFFD9D2CA),
  inverseSurface: Color(0xFF2B2724),
  onInverseSurface: Color(0xFFEFE9E3),
  inversePrimary: Color(0xFFD2B08F),
  shadow: Color(0xFF2B2724),
  scrim: Color(0xFF2B2724),
  surfaceTint: Color(0xFF7A5A43),
);

/// Ana ekran sahnesi ve yöntem çizimlerinin renkleri (KB-026). Çizim olduğu
/// için ColorScheme rollerine bağlanmaz. Sistemin gündüz/gece ayarını izler:
/// koyu temada gün batımı, açık temada sabah ışığı (KB-040).
@immutable
class SceneColors extends ThemeExtension<SceneColors> {
  /// Varsayılan "Sohbet" sahne renkleri.
  const SceneColors({
    this.sky = const [
      Color(0xFF3E3833),
      Color(0xFF4A423C),
      Color(0xFF5A4F47),
      Color(0xFF6E5F52),
      Color(0xFF82705F),
    ],
    this.sun = const Color(0xFFD9C2A0),
    this.ridge = const Color(0xFF4F4741),
    this.sea = const Color(0xFF4A433E),
    this.glint = const Color(0xFFD2B08F),
    this.table = const Color(0xFF5A4F47),
    this.foam = const Color(0xFFEFE9E3),
    this.saucer = const Color(0xFFBDB2A7),
    this.apricot = const Color(0xFFD2B08F),
    this.copper = const Color(0xFFA8826A),
    this.coffee = const Color(0xFF5E4433),
    this.crema = const Color(0xFFB8916E),
    this.iced = const Color(0xFF7E634F),
    this.glass = const Color(0xFF9C928A),
    this.metal = const Color(0xFF8A8079),
    this.text = const Color(0xFFEFE9E3),
  });

  /// Açık tema: sabah ışığı. Yazı ve çizgiler koyu; demleme penceresi
  /// orta tonda, açık su ve buhar okunur (KB-040).
  static const day = SceneColors(
    sky: [
      Color(0xFFE4E8EB),
      Color(0xFFEAECEC),
      Color(0xFFF1EDE8),
      Color(0xFFEBE1D6),
      Color(0xFFE0D0BF),
    ],
    sun: Color(0xFFE8CFA2),
    ridge: Color(0xFFC4B9B0),
    sea: Color(0xFF7F909C),
    glint: Color(0xFFFFFFFF),
    table: Color(0xFFCDB9A8),
    foam: Color(0xFFFFFFFF),
    saucer: Color(0xFFE2DBD3),
    copper: Color(0xFFA8826A),
    coffee: Color(0xFF6B4F3A),
    crema: Color(0xFFC9A27F),
    iced: Color(0xFF8C6E58),
    glass: Color(0xFFD9D2CA),
    metal: Color(0xFF9C928A),
    text: Color(0xFF2B2724),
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
