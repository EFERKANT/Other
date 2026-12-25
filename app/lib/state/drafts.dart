import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import 'providers.dart';

/// Arka plana alınan uygulamada açık sayfanın konumu (KHV-HMI-040).
const lastRouteKey = 'draft:route';

/// Uygulama kapanıp yeniden açıldığında geri dönülmeyen konumlar: rehberli
/// demlemenin kendi devam akışı (KHV-HMI-023), kurulum ve tek seferlik
/// içe aktarma.
bool restorableRoute(String location) =>
    location != '/' &&
    !location.startsWith('/brew') &&
    !location.startsWith('/onboarding') &&
    !location.startsWith('/import');

/// Sayfa konumuna ait formun taslak anahtarı; formu olmayan sayfada
/// `null` (KHV-HMI-040).
String? draftKeyFor(String location) {
  final path = Uri.parse(location).path;
  final seg = path.split('/').where((s) => s.isNotEmpty).toList();
  return switch (seg) {
    ['taste', final id] => 'taste:$id',
    ['beans', final id] => 'bean:$id',
    ['log', 'new'] => 'manual',
    ['feedback'] => 'feedback',
    ['recipe', final id] => 'recipe:$id',
    ['calculator'] => 'calculator',
    ['community', 'new'] => 'post',
    ['community', 'post', final id] => 'comment:$id',
    _ => null,
  };
}

/// Açık formu uygulama arka plana alınınca cihaza yazar, form yeniden
/// açıldığında geri yükler (KHV-HMI-040).
///
/// Taslak, form kaydedilince veya kullanıcı formu kapatınca (uygulama ön
/// plandayken sayfa yok edilince) silinir. Uygulama arka planda kapatılırsa
/// taslak kalır ve dönüşte kaldığı yerden devam edilir.
mixin FormDraft<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  /// Formu ayırt eden anahtar (ör. `taste:<id>`).
  String get draftKey;

  /// Saklanacak alanlar (JSON).
  Map<String, Object?> draftValue();

  /// Saklanan alanları forma yazar; `setState` içinde çağrılır.
  void restoreDraft(Map<String, Object?> value);

  // initState'te alınır: sayfa sökülürken `ref` kullanılamaz (KB-036).
  late final AppDatabase _draftDb;
  late final _observer = _DraftObserver(saveDraft);

  String get _key => 'draft:$draftKey';

  @override
  void initState() {
    super.initState();
    _draftDb = ref.read(databaseProvider);
    WidgetsBinding.instance.addObserver(_observer);
  }

  /// Formun kendi yüklemesi bittikten sonra çağrılır; taslak varsa
  /// alanları günceller ve `true` döner.
  Future<bool> loadDraft() async {
    final v = await _draftDb.readJson(_key);
    if (v == null || !mounted) return false;
    setState(() => restoreDraft(v));
    return true;
  }

  /// Taslağı şimdi yazar.
  Future<void> saveDraft() => _draftDb.writeJson(_key, draftValue());

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_observer);
    // Yalnız ön plandayken kapatılan form bilerek kapatılmıştır; arka
    // planda sökülen sayfanın taslağı dönüş için kalır.
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) {
      unawaited(_draftDb.deleteKey(_key));
    }
    super.dispose();
  }
}

class _DraftObserver with WidgetsBindingObserver {
  _DraftObserver(this.save);

  final Future<void> Function() save;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // iOS'ta uygulama değiştiriciden kapatmada `paused` gelmeyebilir;
    // `inactive` anında da yazılır (KB-036).
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(save());
    }
  }
}
