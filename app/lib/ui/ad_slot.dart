import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../services/ads.dart';
import '../state/providers.dart';
import '../state/settings.dart';
import 'tactile.dart';

/// Reklam özelliği içerik bayrağıyla açılır; bayrak yoksa kapalı
/// (KB-037, KHV-ARC-006).
bool adsEnabled(WidgetRef ref) =>
    ref.watch(contentProvider).value?.flag('ads', fallback: false) ?? false;

/// Google'ın bölgesel rıza akışının (AB onayı, ABD eyaletleri, iOS izleme
/// izni) sonucu; bayrak kapalıysa `null` (KB-038).
final adsReadyProvider = FutureProvider<AdsReadiness?>((ref) async {
  final content = await ref.watch(contentProvider.future);
  if (!content.flag('ads', fallback: false)) return null;
  return ref.read(adsServiceProvider).prepare();
});

/// Reklam kişiselleştirilsin mi (KB-039): Google'ın sorduğu bölgede onun
/// kararı geçerlidir; sormadığı bölgede (ör. Türkiye) yalnız kullanıcının
/// açık izniyle. Cevap yoksa veya "hayır" ise kişiselleştirilmemiş reklam.
bool adsPersonalized(AdsReadiness r, AppSettings s) =>
    r.regionalConsent || s.adsPersonalized == true;

/// Reklam alanının yeri. Yalnız bu sayfalarda reklam vardır; rehberli
/// demleme, tat değerlendirmesi, kurulum, formlar ve ayarlar reklamsızdır
/// (KB-037: dikkat ve emniyet).
enum AdPlacement {
  /// Ana ekran, tarif listesinin sonu.
  home,

  /// Anılar listesinin sonu.
  memories,
}

/// Liste sonunda tek banner reklam; "Reklam" etiketiyle içerikten ayrılır.
/// Google'ın rıza akışı kurulum bittikten sonra, reklam alanı olan sayfa
/// ilk açıldığında çalışır (KHV-HMI-038). Google'ın sormadığı bölgede
/// reklamın üstünde kişiselleştirme sorusu bir kez görünür (KB-039).
/// Bayrak kapalıysa, Google izin vermezse, çevrimdışıysa veya reklam
/// yüklenemezse yer kaplamaz (KB-037, KB-038, KHV-NFR-004).
class AdSlot extends ConsumerStatefulWidget {
  const AdSlot({super.key, required this.placement});

  final AdPlacement placement;

  @override
  ConsumerState<AdSlot> createState() => _AdSlotState();
}

class _AdSlotState extends ConsumerState<AdSlot> {
  AdBanner? _banner;

  /// Yüklenen reklamın kişiselleştirme durumu; seçim değişince yeniden
  /// yüklenir.
  bool? _loadedPersonalized;

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  Future<void> _load(double width, {required bool personalized}) async {
    final banner = await ref
        .read(adsServiceProvider)
        .loadBanner(width: width, personalized: personalized)
        .catchError((Object _) => null);
    if (!mounted || _loadedPersonalized != personalized) {
      banner?.dispose();
      return;
    }
    setState(() {
      _banner?.dispose();
      _banner = banner;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!adsEnabled(ref)) return const SizedBox.shrink();
    final s = ref.watch(settingsProvider).value;
    if (s == null || !s.onboardingDone) return const SizedBox.shrink();
    final r = ref.watch(adsReadyProvider).value;
    if (r == null || !r.canRequest) return const SizedBox.shrink();
    final personalized = adsPersonalized(r, s);
    if (_loadedPersonalized != personalized) {
      _loadedPersonalized = personalized;
      final width = MediaQuery.sizeOf(context).width;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_load(width, personalized: personalized));
      });
    }
    final ask = !r.regionalConsent && s.adsPersonalized == null;
    final b = _banner;
    if (b == null && !ask) return const SizedBox.shrink();
    return Semantics(
      container: true,
      label: 'Reklam',
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (ask) const AdPersonalizationCard(),
            if (b != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  personalized ? 'Reklam' : 'Reklam · kişiselleştirilmemiş',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              SizedBox(height: b.height, child: b.widget),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kişiselleştirilmiş reklam için açık rıza (KB-039, KVKK). Reklamın
/// kendisini değil yalnız kişiselleştirmeyi sorar; iki seçenek eşit adım
/// ve eşit görsel ağırlıktadır, önceden seçili değildir (KHV-HMI-039).
class AdPersonalizationCard extends ConsumerWidget {
  const AdPersonalizationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(settingsProvider.notifier);
    Future<void> answer(bool v) =>
        ctrl.change((s) => s.copyWith(adsPersonalized: v));
    return HudPanel(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Reklamlar ilgi alanınıza göre seçilsin mi?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Ev Kahvesi ücretsizdir ve reklam gösterir. İzin verirseniz '
              'Google reklamları ilgi alanınıza göre seçer; bunun için cihaz '
              'bilgilerinizi işler ve yurtdışına aktarır. İzin vermezseniz '
              'reklamlar yalnız sayfa içeriğine göre seçilir. Kararınızı '
              'Ayarlar > Gizlilik\'ten değiştirebilirsiniz.',
            ),
            const SizedBox(height: 12),
            OverflowBar(
              spacing: 12,
              overflowSpacing: 8,
              children: [
                // test: kişiselleştirme sorusunda "Hayır" seçilince
                OutlinedButton(
                  onPressed: () => answer(false),
                  child: const Text('Hayır'),
                ),
                // test: kişiselleştirme sorusunda "Evet" seçilince
                OutlinedButton(
                  onPressed: () => answer(true),
                  child: const Text('Evet'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
