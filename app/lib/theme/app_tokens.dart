import 'package:material_ui/material_ui.dart';

/// Arayüz dilinin tek kaynağı (KB-045, KHV-HMI-033). Endüstriyel, dokunsal
/// donanım dili: üç tonlu yüzey, kıl çizgi, tek vurgu rengi, gölge yok.
///
/// `Color(...)` değeri yalnız bu dosyada yazılır; widget'lar renkleri
/// [AppTokens.of] veya `Theme.of(context).colorScheme` üzerinden alır
/// (CLAUDE.md, design_rules_test). Kontrastlar KHV-HMI-034'e göre seçildi:
/// ikincil yazı her iki yüzeyde en az 4,5:1; vurgu dolgusu üstündeki yazı
/// en az 4,5:1.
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
  });

  /// Gündüz paleti (sistem açık temadayken, KHV-NFR-009).
  static const light = AppTokens(
    canvas: Color(0xFFF6F5F0),
    surfaceRecessed: Color(0xFFECEAE2),
    inkPrimary: Color(0xFF141413),
    // Kuraldaki #787670 açık zeminde 4,16:1 kalıyordu; 11 px etiket için
    // 4,5:1 gerekir (KHV-HMI-034). Aynı tonun koyusu: 5,03:1 / 4,56:1.
    inkMuted: Color(0xFF6B6963),
    hairline: Color(0xFFD5D2C8),
    accent: Color(0xFFD94E1F),
    // #D94E1F üstünde açık yazı 3,8:1; yazılı dolgu bir ton koyu: 4,65:1.
    accentFill: Color(0xFFC2441B),
    onAccentFill: Color(0xFFF6F5F0),
  );

  /// Gece paleti (sistem koyu temadayken). Saf siyah ve saf beyaz yok
  /// (KHV-HMI-036.1, HMI-036.2).
  static const dark = AppTokens(
    // Çok koyu olmasın (KB-040): parlaklık 0,026; ikincil yazı 5,46:1.
    canvas: Color(0xFF2E2D2A),
    surfaceRecessed: Color(0xFF383733),
    inkPrimary: Color(0xFFEEECE6),
    inkMuted: Color(0xFFA6A39B),
    hairline: Color(0xFF4A4844),
    accent: Color(0xFFF26A21),
    accentFill: Color(0xFFF26A21),
    onAccentFill: Color(0xFF1C1B19),
  );

  /// Ekran zemini.
  final Color canvas;

  /// Gömülü yüzey: okuma panelleri, alanlar, ikincil düğmeler, seçili çip.
  final Color surfaceRecessed;

  /// Birincil yazı, etkin simge, birincil dolgu.
  final Color inkPrimary;

  /// İkincil bilgi, etkin olmayan etiket, mikro başlık.
  final Color inkMuted;

  /// Kıl çizgi bölücü.
  final Color hairline;

  /// Tek renkli vurgu (ekranın %10'undan azı): etkin durum noktası,
  /// sayaç, birincil eylem.
  final Color accent;

  /// Üstünde yazı taşıyan vurgu dolgusu.
  final Color accentFill;

  /// Vurgu dolgusu üstündeki yazı.
  final Color onAccentFill;

  /// Temadaki palet.
  static AppTokens of(BuildContext context) =>
      Theme.of(context).extension<AppTokens>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  /// Bir fiziksel piksel kalınlığındaki kıl çizgi.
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

  /// Düğme ve denetimlerin köşesi.
  static const double radiusControl = 6;

  /// Alttan açılan sayfanın üst köşesi.
  static const double radiusSheet = 14;

  /// En küçük dokunma hedefi (Android 48 dp, KHV-HMI-025.1).
  static const double minTouch = 48;

  /// Sönümlü mekanik yay; zıplamaz.
  static const tactileSpring = SpringDescription(
    mass: 0.9,
    stiffness: 300,
    damping: 28,
  );

  /// Başlık ve metin yazısı.
  static const fontSans = 'Archivo';

  /// Etiket ve sayı okumaları.
  static const fontMono = 'MartianMono';

  /// Eşit genişlikli rakamlar.
  static const tabular = [FontFeature.tabularFigures()];

  /// Dev ölçü okuması (sayaç, ana değer).
  TextStyle display({double size = 64}) => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: 0.9,
    letterSpacing: -size * 0.045,
    color: inkPrimary,
    fontFeatures: tabular,
  );

  /// Ekran başlığı.
  TextStyle get screenTitle => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w800,
    fontSize: 28,
    height: 1.05,
    letterSpacing: -0.8,
    color: inkPrimary,
  );

  /// Bölüm başlığı.
  TextStyle get title => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w700,
    fontSize: 20,
    height: 1.2,
    letterSpacing: -0.3,
    color: inkPrimary,
  );

  /// Gövde metni (16 sp, KHV-HMI-028.1).
  TextStyle get body => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    height: 1.5,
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
    letterSpacing: 1.2,
    color: inkMuted,
  );

  /// Sayı okuması (tablo değerleri, süreler).
  TextStyle readout({double size = 15}) => TextStyle(
    fontFamily: fontMono,
    fontWeight: FontWeight.w400,
    fontSize: size,
    height: 1.2,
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
