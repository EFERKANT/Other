import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../services/ads.dart';
import '../state/providers.dart';
import '../state/settings.dart';

/// Reklam özelliği içerik bayrağıyla açılır; bayrak yoksa kapalı
/// (KB-037, KHV-ARC-006).
bool adsEnabled(WidgetRef ref) =>
    ref.watch(contentProvider).value?.flag('ads', fallback: false) ?? false;

/// Reklam istenebilir mi: bayrak açık, kullanıcı açıkça izin vermiş ve
/// Google'ın rıza akışı reklama izin veriyor (KB-037, KHV-NFR-034).
final adsReadyProvider = FutureProvider<bool>((ref) async {
  final content = await ref.watch(contentProvider.future);
  if (!content.flag('ads', fallback: false)) return false;
  final consent = ref.watch(
    settingsProvider.select((s) => s.value?.adsConsent),
  );
  if (consent != true) return false;
  return ref.read(adsServiceProvider).prepare();
});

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
/// Rıza sorulmadıysa yerinde rıza kartı gösterilir; reddedilirse, bayrak
/// kapalıysa, çevrimdışıysa veya reklam yüklenemezse yer kaplamaz
/// (KB-037, KHV-NFR-004, NFR-034, KHV-HMI-039).
class AdSlot extends ConsumerStatefulWidget {
  const AdSlot({super.key, required this.placement});

  final AdPlacement placement;

  @override
  ConsumerState<AdSlot> createState() => _AdSlotState();
}

class _AdSlotState extends ConsumerState<AdSlot> {
  AdBanner? _banner;
  bool _requested = false;

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  Future<void> _load(double width) async {
    final banner = await ref
        .read(adsServiceProvider)
        .loadBanner(width: width)
        .catchError((Object _) => null);
    if (!mounted) {
      banner?.dispose();
      return;
    }
    setState(() => _banner = banner);
  }

  @override
  Widget build(BuildContext context) {
    if (!adsEnabled(ref)) return const SizedBox.shrink();
    final s = ref.watch(settingsProvider).value;
    if (s == null || !s.onboardingDone) return const SizedBox.shrink();
    if (s.adsConsent == null) return const AdConsentCard();
    if (s.adsConsent == false) return const SizedBox.shrink();
    if (!(ref.watch(adsReadyProvider).value ?? false)) {
      return const SizedBox.shrink();
    }
    if (!_requested) {
      _requested = true;
      final width = MediaQuery.sizeOf(context).width;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_load(width));
      });
    }
    final b = _banner;
    if (b == null) return const SizedBox.shrink();
    return Semantics(
      container: true,
      label: 'Reklam',
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Reklam',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(height: b.height, child: b.widget),
          ],
        ),
      ),
    );
  }
}

/// Reklam için açık rıza; izin vermek ve vermemek eşit adım ve eşit
/// görsel ağırlıktadır, önceden seçili değildir (KHV-HMI-039, NFR-034,
/// KB-037).
class AdConsentCard extends ConsumerWidget {
  const AdConsentCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(settingsProvider.notifier);
    Future<void> answer(bool v) =>
        ctrl.change((s) => s.copyWith(adsConsent: v));
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ev Kahvesi\'ni reklamla destekler misiniz?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'İzin verirseniz liste sonlarında "Reklam" etiketli tek bir '
              'alan görünür. Reklam için Google cihaz bilgilerinizi işler ve '
              'yurtdışına aktarır. Rehberli demlemede ve tat ekranında reklam '
              'olmaz. Kararınızı Ayarlar > Gizlilik\'ten değiştirebilirsiniz.',
            ),
            const SizedBox(height: 12),
            OverflowBar(
              spacing: 12,
              overflowSpacing: 8,
              children: [
                // test: rıza kartında "İzin verme" seçilince
                OutlinedButton(
                  onPressed: () => answer(false),
                  child: const Text('İzin verme'),
                ),
                // test: "İzin ver" sonrası Google rıza akışı
                OutlinedButton(
                  onPressed: () => answer(true),
                  child: const Text('İzin ver'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
