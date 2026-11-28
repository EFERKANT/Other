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

/// Reklam istenebilir mi: bayrak açık ve Google'ın bölgesel rıza akışı
/// (AB onayı, ABD eyaletleri, iOS izleme izni) reklama izin veriyor. Ayrı
/// bir uygulama rızası sorulmaz (ürün sahibi kararı, KB-038).
final adsReadyProvider = FutureProvider<bool>((ref) async {
  final content = await ref.watch(contentProvider.future);
  if (!content.flag('ads', fallback: false)) return false;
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
/// Google'ın rıza akışı kurulum bittikten sonra, reklam alanı olan sayfa
/// ilk açıldığında çalışır (KHV-HMI-038). Bayrak kapalıysa, Google izin
/// vermezse, çevrimdışıysa veya reklam yüklenemezse yer kaplamaz (KB-037,
/// KB-038, KHV-NFR-004).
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
