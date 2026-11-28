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

/// Reklam servisi (KB-037). Platform SDK'sı bu arayüzün arkasındadır;
/// testte sahtesi kullanılır (CLAUDE.md: platform servisleri).
abstract interface class AdsService {
  /// Uygulamanın kendi açık rızası alındıktan sonra çağrılır. Google'ın
  /// rıza akışını (AB onayı, iOS izleme izni) çalıştırır; reklam
  /// istenebiliyorsa `true` döner.
  Future<bool> prepare();

  /// Google'ın reklam tercihleri formu bu bölgede gerekli mi.
  Future<bool> privacyOptionsRequired();

  /// Google'ın reklam tercihleri formunu gösterir.
  Future<void> showPrivacyOptions();

  /// Banner reklam yükler; yüklenemezse (ör. çevrimdışı) `null`.
  Future<AdBanner?> loadBanner({required double width});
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
  Future<bool> prepare() async {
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
    if (can && !_initialized) {
      await MobileAds.instance.initialize();
      _initialized = true;
    }
    return can;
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
  Future<AdBanner?> loadBanner({required double width}) async {
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(
      width.truncate(),
    );
    if (size == null) return null;
    final result = Completer<AdBanner?>();
    final ad = BannerAd(
      adUnitId: AdUnits.banner,
      size: size,
      request: const AdRequest(),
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
