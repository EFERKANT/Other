import 'package:material_ui/material_ui.dart';

/// Arayüz dilinin tek kaynağı (KB-047, KHV-HMI-033). "Tezgâh" dili: ekranın
/// kahramanı fotogerçekçi kahve sahnesidir (`ui/brew_scene.dart`). Arayüz
/// nötr ve sessizdir; renk, ışık ve doku fotoğraftan gelir.
///
/// `Color(...)` değeri yalnız bu dosyada yazılır; widget'lar renkleri
/// [AppTokens.of] veya `Theme.of(context).colorScheme` üzerinden alır
/// (CLAUDE.md, design_rules_test). Kontrastlar KHV-HMI-034'e göre seçildi:
/// ikincil yazı zeminde en az 4,5:1; vurgu dolgusu üstündeki yazı en az
/// 4,5:1.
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
  });

  /// Gece paleti ve fotoğraf üstü arayüz: sahnenin arka duvarıyla aynı ton,
  /// görsel zemine dikişsiz erir.
  static const dark = AppTokens(
    // KB-040: koyu zemin parlaklığı 0,025'in üstünde (0,026).
    canvas: Color(0xFF302C2A),
    surfaceRecessed: Color(0xFF3D3835),
    inkPrimary: Color(0xFFF8F7F6),
    // Panelde 6:1.
    inkMuted: Color(0xFFC6C0BB),
    hairline: Color(0xFF5D5651),
    accent: Color(0xFFF8F7F6),
    accentFill: Color(0xFFF8F7F6),
    onAccentFill: Color(0xFF1C1917),
    alert: Color(0xFFFFB14A),
    onAlert: Color(0xFF221300),
  );

  /// Gündüz paleti: nötr açık gri (KHV-NFR-009).
  static const light = AppTokens(
    canvas: Color(0xFFF4F4F3),
    surfaceRecessed: Color(0xFFE5E4E3),
    inkPrimary: Color(0xFF1C1917),
    // Panelde 5,6:1.
    inkMuted: Color(0xFF57524E),
    hairline: Color(0xFFC3BFBB),
    accent: Color(0xFF1C1917),
    accentFill: Color(0xFF1C1917),
    onAccentFill: Color(0xFFF8F7F6),
    alert: Color(0xFF8A4B00),
    onAlert: Color(0xFFFFF6EA),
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

  /// Vurgu: zeminin tam karşıtı (gece açık, gündüz koyu); etkin durum ve
  /// birincil eylem.
  final Color accent;

  /// Üstünde yazı taşıyan vurgu dolgusu.
  final Color accentFill;

  /// Vurgu dolgusu üstündeki yazı.
  final Color onAccentFill;

  /// Uyarı ve hata (simge ve metinle birlikte, KHV-HMI-035).
  final Color alert;

  /// Uyarı dolgusu üstündeki yazı.
  final Color onAlert;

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

  /// Denetimlerin köşesi.
  static const double radiusControl = 14;

  /// Birincil eylemin ve panelin köşesi.
  static const double radiusPrimary = 20;

  /// Alttan açılan sayfanın üst köşesi.
  static const double radiusSheet = 28;

  /// En küçük dokunma hedefi (Android 48 dp, KHV-HMI-025.1).
  static const double minTouch = 48;

  /// Sürekli eğrili köşe (iOS donanımıyla aynı aile); hap biçimi değil.
  static RoundedSuperellipseBorder shape({
    double radius = radiusControl,
    BorderSide side = BorderSide.none,
  }) => RoundedSuperellipseBorder(
    side: side,
    borderRadius: BorderRadius.circular(radius),
  );

  /// Sönümlü mekanik yay; zıplamaz.
  static const tactileSpring = SpringDescription(
    mass: 0.9,
    stiffness: 300,
    damping: 28,
  );

  /// Bütün metinler.
  static const fontSans = 'Figtree';

  /// Eşit genişlikli rakamlar.
  static const tabular = [FontFeature.tabularFigures()];

  /// Dev başlık ve ana okuma.
  TextStyle display({double size = 46}) => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: 1,
    letterSpacing: -size * 0.025,
    color: inkPrimary,
    fontFeatures: tabular,
  );

  /// Ekran başlığı.
  TextStyle get screenTitle => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w800,
    fontSize: 30,
    height: 1.1,
    letterSpacing: -0.6,
    color: inkPrimary,
  );

  /// Bölüm başlığı.
  TextStyle get title => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w600,
    fontSize: 20,
    height: 1.2,
    letterSpacing: -0.2,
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

  /// Küçük etiket (KHV-HMI-028.2 alt sınırının üstünde).
  TextStyle get micro => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w500,
    fontSize: 13,
    height: 1.3,
    color: inkMuted,
  );

  /// Sayı okuması (değer satırları, süreler).
  TextStyle readout({double size = 15}) => TextStyle(
    fontFamily: fontSans,
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: 1.15,
    letterSpacing: -size * 0.01,
    color: inkPrimary,
    fontFeatures: tabular,
  );

  /// Hizalı sayı satırı (tablo, süre).
  TextStyle mono({double size = 14}) =>
      body.copyWith(fontSize: size, height: 1.3, fontFeatures: tabular);

  @override
  AppTokens copyWith() => this;

  @override
  AppTokens lerp(AppTokens? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
