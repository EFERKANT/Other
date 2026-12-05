import 'package:material_ui/material_ui.dart';

/// Arayüz dilinin tek kaynağı (KB-046, KHV-HMI-033). "Enstrüman" dili:
/// film arayüzü (FUI) gibi okunan ölçüm cihazı: koyu camgöbeği zemin, ince
/// ışık çizgileri, tek parlak vurgu, kesik köşeler, tarama çizgisi.
///
/// `Color(...)` değeri yalnız bu dosyada yazılır; widget'lar renkleri
/// [AppTokens.of] veya `Theme.of(context).colorScheme` üzerinden alır
/// (CLAUDE.md, design_rules_test). Kontrastlar KHV-HMI-034'e göre seçildi:
/// ikincil yazı zeminde en az 4,5:1; vurgu dolgusu üstündeki yazı en az
/// 4,5:1. Parıltı ([glow]) yalnız bu dosyadaki [AppTokens.glowShadow] ile
/// verilir.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  /// Bir palet oluşturur.
  const AppTokens({
    required this.canvas,
    required this.surfaceRecessed,
    required this.inkPrimary,
    required this.inkMuted,
    required this.hairline,
    required this.accent,
    required this.accentFill,
    required this.onAccentFill,
    required this.alert,
    required this.onAlert,
    required this.aberration,
    required this.glowStrength,
  });

  /// Gece paleti; uygulamanın asıl hâli (sistem koyu temadayken).
  static const dark = AppTokens(
    // KB-040: koyu zemin parlaklığı 0,025'in üstünde (0,027).
    canvas: Color(0xFF1B3136),
    surfaceRecessed: Color(0xFF13262A),
    inkPrimary: Color(0xFFE9FDFF),
    // Zeminde 8,2:1.
    inkMuted: Color(0xFF93D3DB),
    hairline: Color(0xFF3B6C73),
    accent: Color(0xFF5CF2FF),
    accentFill: Color(0xFF5CF2FF),
    onAccentFill: Color(0xFF04191C),
    alert: Color(0xFFFFB14A),
    onAlert: Color(0xFF221300),
    aberration: Color(0xFFB48CFF),
    glowStrength: 0.55,
  );

  /// Gündüz paleti: ozalit (blueprint) kâğıdı (sistem açık temadayken,
  /// KHV-NFR-009).
  static const light = AppTokens(
    canvas: Color(0xFFE8F3F4),
    surfaceRecessed: Color(0xFFD7E8EA),
    inkPrimary: Color(0xFF062F35),
    // Zeminde 5,7:1.
    inkMuted: Color(0xFF2F5F66),
    hairline: Color(0xFF8DBAC0),
    accent: Color(0xFF007E8C),
    // Üstünde açık yazı 6,2:1.
    accentFill: Color(0xFF006B77),
    onAccentFill: Color(0xFFF2FBFC),
    alert: Color(0xFF8A4B00),
    onAlert: Color(0xFFFFF6EA),
    aberration: Color(0xFF6A3FD1),
    glowStrength: 0.25,
  );

  /// Ekran zemini.
  final Color canvas;

  /// Gömülü panel: okuma şeritleri, alanlar, ikincil düğmeler.
  final Color surfaceRecessed;

  /// Birincil yazı, etkin simge.
  final Color inkPrimary;

  /// İkincil bilgi, etkin olmayan etiket, mikro başlık.
  final Color inkMuted;

  /// İnce çizgi: bölücü, gösterge çentiği, köşe çerçevesi.
  final Color hairline;

  /// Tek parlak vurgu (ekranın %10'undan azı): etkin durum, gösterge
  /// yayı, birincil eylem.
  final Color accent;

  /// Üstünde yazı taşıyan vurgu dolgusu.
  final Color accentFill;

  /// Vurgu dolgusu üstündeki yazı.
  final Color onAccentFill;

  /// Uyarı ve hata (simge ve metinle birlikte, KHV-HMI-035).
  final Color alert;

  /// Uyarı dolgusu üstündeki yazı.
  final Color onAlert;

  /// Başlıktaki renk kaymasının ikinci rengi (yalnız süs).
  final Color aberration;

  /// Parıltının saydamlığı (gündüz kâğıdında az).
  final double glowStrength;

  /// Vurgu parıltısı. Gölge değil ışıktır: yalnız vurgu renginde, yayılır,
  /// kaydırmaz.
  List<BoxShadow> glowShadow({double blur = 18, double strength = 1}) => [
    BoxShadow(
      color: accent.withValues(alpha: glowStrength * strength),
      blurRadius: blur,
    ),
  ];

  /// Yazı parıltısı.
  List<Shadow> glowText({double blur = 12}) => [
    Shadow(
      color: accent.withValues(alpha: glowStrength),
      blurRadius: blur,
    ),
  ];

  /// Temadaki palet.
  static AppTokens of(BuildContext context) =>
      Theme.of(context).extension<AppTokens>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  /// Bir fiziksel piksel kalınlığındaki ince çizgi.
  static double hairlineWidth(BuildContext context) =>
      1 / MediaQuery.devicePixelRatioOf(context);

  // Aralık ölçeği (4'ün katları).
  /// 4
  static const double s1 = 4;

  /// 8
  static const double s2 = 8;

  /// 12
  static const double s3 = 12;

  /// 16
  static const double s4 = 16;

  /// 20: ekran kenar boşluğu.
  static const double gutter = 20;

  /// 24
  static const double s6 = 24;

  /// 32
  static const double s8 = 32;

  /// 48
  static const double s12 = 48;

  /// Denetimlerin kesik köşesi.
  static const double radiusControl = 8;

  /// Birincil eylemin kesik köşesi.
  static const double radiusPrimary = 14;

  /// Alttan açılan sayfanın üst köşesi.
  static const double radiusSheet = 14;

  /// En küçük dokunma hedefi (Android 48 dp, KHV-HMI-025.1).
  static const double minTouch = 48;

  /// Kesik köşeli denetim biçimi.
  static BeveledRectangleBorder chamfer({
    double cut = radiusControl,
    BorderSide side = BorderSide.none,
  }) => BeveledRectangleBorder(
    side: side,
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(cut),
      bottomRight: Radius.circular(cut),
    ),
  );

  /// Sönümlü mekanik yay; zıplamaz.
  static const tactileSpring = SpringDescription(
    mass: 0.9,
    stiffness: 300,
    damping: 28,
  );

  /// Başlık, metin ve dev okumalar.
  static const fontSans = 'ChakraPetch';

  /// Etiket ve hizalı sayı satırları.
  static const fontMono = 'JetBrainsMono';

  /// Eşit genişlikli rakamlar (JetBrains Mono zaten eşit genişlikli).
  static const tabular = [FontFeature.tabularFigures()];

  /// Dev başlık ve ana okuma: büyük harf, ışıklı.
  TextStyle display({double size = 46}) => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: 0.95,
    letterSpacing: size * 0.02,
    color: inkPrimary,
    shadows: glowText(),
  );

  /// Gösterge içindeki ince dev sayı.
  TextStyle gauge({double size = 50}) => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w300,
    fontSize: size,
    height: 1,
    color: inkPrimary,
    shadows: glowText(blur: 14),
  );

  /// Ekran başlığı.
  TextStyle get screenTitle => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w700,
    fontSize: 28,
    height: 1.05,
    letterSpacing: 0.4,
    color: inkPrimary,
  );

  /// Bölüm başlığı.
  TextStyle get title => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w500,
    fontSize: 20,
    height: 1.2,
    letterSpacing: 0.2,
    color: inkPrimary,
  );

  /// Gövde metni (16 sp, KHV-HMI-028.1).
  TextStyle get body => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    height: 1.45,
    color: inkPrimary,
  );

  /// İkincil gövde metni.
  TextStyle get bodyMuted => body.copyWith(color: inkMuted, fontSize: 15);

  /// 11 px büyük harf mikro etiket (KHV-HMI-028.2 alt sınırı).
  TextStyle get micro => TextStyle(
    fontFamily: fontMono,
    fontWeight: FontWeight.w500,
    fontSize: 11,
    height: 1.3,
    letterSpacing: 1.4,
    color: inkMuted,
  );

  /// Sayı okuması (değer satırları, süreler).
  TextStyle readout({double size = 15}) => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w500,
    fontSize: size,
    height: 1.15,
    color: inkPrimary,
  );

  /// Hizalı sayı satırı (tablo, süre).
  TextStyle mono({double size = 13}) => TextStyle(
    fontFamily: fontMono,
    fontWeight: FontWeight.w400,
    fontSize: size,
    height: 1.3,
    color: inkPrimary,
    fontFeatures: tabular,
  );

  @override
  AppTokens copyWith() => this;

  @override
  AppTokens lerp(AppTokens? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Eski "Sohbet" sahnesi ve yöntem çizimlerinin renkleri (KB-026). Sahne yeni
/// arayüz diline taşınınca kaldırılacak; renkleri tek kaynakta durur.
@immutable
class SceneColors extends ThemeExtension<SceneColors> {
  /// Varsayılan (gece) sahne renkleri.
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

  /// Açık tema: sabah ışığı (KB-040).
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
    glint: Color(0xFFF6F5F0),
    table: Color(0xFFCDB9A8),
    foam: Color(0xFFF6F5F0),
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

  /// Kayısı vurgu.
  final Color apricot;

  /// Bakır.
  final Color copper;

  /// Demlenmiş kahve.
  final Color coffee;

  /// Espresso kreması.
  final Color crema;

  /// Buzlu kahve.
  final Color iced;

  /// Cam.
  final Color glass;

  /// Metal.
  final Color metal;

  /// Sahne üstündeki yazı.
  final Color text;

  @override
  SceneColors copyWith() => this;

  @override
  SceneColors lerp(SceneColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
