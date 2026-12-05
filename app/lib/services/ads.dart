import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

/// Yüklenmiş bir banner reklam (KB-037).
abstract interface class AdBanner {
  /// Gösterilecek bileşen.
  Widget get widget;

  /// Reklamın yüksekliği (dp).
  double get height;

  /// Reklamı serbest bırakır.
  void dispose();
}

/// Google'ın rıza akışından sonraki durum (KB-039).
@immutable
class AdsReadiness {
  const AdsReadiness({required this.canRequest, required this.regionalConsent});

  /// Reklam istenebilir mi.
  final bool canRequest;

  /// Bu bölgede kişiselleştirme onayını Google'ın kendi penceresi soruyor
  /// mu (AB, İngiltere, İsviçre, ABD eyaletleri). `false` ise (ör.
  /// Türkiye) kişiselleştirme izni uygulamanın kendi sorusuyla alınır.
  final bool regionalConsent;
}

/// Reklam servisi (KB-037). Platform SDK'sı bu arayüzün arkasındadır;
/// testte sahtesi kullanılır (CLAUDE.md: platform servisleri).
abstract interface class AdsService {
  /// Google'ın rıza akışını (AB onayı, ABD eyaletleri, iOS izleme izni)
  /// çalıştırır ve sonucu döndürür.
  Future<AdsReadiness> prepare();

  /// Google'ın reklam tercihleri formu bu bölgede gerekli mi.
  Future<bool> privacyOptionsRequired();

  /// Google'ın reklam tercihleri formunu gösterir.
  Future<void> showPrivacyOptions();

  /// Banner reklam yükler; yüklenemezse (ör. çevrimdışı) `null`.
  /// [personalized] `false` ise yalnız sayfa içeriğine göre seçilen,
  /// kişiselleştirilmemiş reklam istenir (KB-039).
  Future<AdBanner?> loadBanner({
    required double width,
    required bool personalized,
  });
}

/// Reklam birimi kimlikleri (KB-037). Şimdilik Google'ın herkese açık TEST
/// birimleri; yayından önce ürün sahibinin AdMob birimleriyle
/// değiştirilir. Gizli bilgi değildir.
class AdUnits {
  const AdUnits._();

  /// Uyarlanabilir banner.
  static String get banner => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/2435281174'
      : 'ca-app-pub-3940256099942544/9214589741';
}

/// Google Mobile Ads ve User Messaging Platform ile gerçek servis.
class GoogleAdsService implements AdsService {
  bool _initialized = false;

  @override
  Future<AdsReadiness> prepare() async {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => unawaited(
        ConsentForm.loadAndShowConsentFormIfRequired((_) {
          if (!done.isCompleted) done.complete();
        }),
      ),
      (_) {
        if (!done.isCompleted) done.complete();
      },
    );
    await done.future;
    final can = await ConsentInformation.instance.canRequestAds();
    final status = await ConsentInformation.instance.getConsentStatus();
    if (can && !_initialized) {
      await MobileAds.instance.initialize();
      _initialized = true;
    }
    return AdsReadiness(
      canRequest: can,
      regionalConsent: status != ConsentStatus.notRequired,
    );
  }

  @override
  Future<bool> privacyOptionsRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  @override
  Future<void> showPrivacyOptions() async {
    final done = Completer<void>();
    await ConsentForm.showPrivacyOptionsForm((_) => done.complete());
    await done.future;
  }

  @override
  Future<AdBanner?> loadBanner({
    required double width,
    required bool personalized,
  }) async {
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(
      width.truncate(),
    );
    if (size == null) return null;
    final result = Completer<AdBanner?>();
    final ad = BannerAd(
      adUnitId: AdUnits.banner,
      size: size,
      request: AdRequest(nonPersonalizedAds: !personalized),
      listener: BannerAdListener(
        onAdLoaded: (ad) => result.complete(_GoogleBanner(ad as BannerAd)),
        onAdFailedToLoad: (ad, _) {
          unawaited(ad.dispose());
          result.complete(null);
        },
      ),
    );
    await ad.load();
    return result.future;
  }
}

class _GoogleBanner implements AdBanner {
  _GoogleBanner(this._ad);

  final BannerAd _ad;

  @override
  Widget get widget => AdWidget(ad: _ad);

  @override
  double get height => _ad.size.height.toDouble();

  @override
  void dispose() => unawaited(_ad.dispose());
}

/// Reklam servisi (KB-037).
final adsServiceProvider = Provider<AdsService>((ref) => GoogleAdsService());
