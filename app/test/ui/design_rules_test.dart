import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Arayüz dili kuralları (KB-045, CLAUDE.md "Arayüz dili"): kart, varsayılan
/// başlık/gezinme çubuğu, ortada açılan pencere, gölge, Material simgesi,
/// hap (pill) biçimi, saf beyaz/siyah ve mürekkep dalgası yasak.
///
/// Göç sürerken cırcır: `design_rules_baseline.json` her dosyada kalan eski
/// kullanım sayısını tutar. Sayı ARTAMAZ; azalınca dosya da güncellenir
/// (test bunu ister), böylece ilerleme geri alınamaz. Listede olmayan dosya
/// (her yeni dosya) sıfırdan başlar.
const _patterns = {
  'Card': r'\bCard\(',
  'ListTile': r'\b(?:Switch|Checkbox|Radio)?ListTile\(',
  'ExpansionTile': r'\bExpansionTile\(',
  'AppBar': r'\b(?:Sliver)?AppBar\(',
  'NavigationBar': r'\b(?:Bottom)?NavigationBar\(',
  'HudDialog': r'\b(?:Alert|Simple)?Dialog\(|\bshowDialog\b',
  'ModalSheet': r'\bshowModalBottomSheet\b',
  'Shadow': r'\bBoxShadow\b|\bshadowColor\b',
  'Elevation': r'\belevation:\s*(?!0\b)',
  'MaterialIcons': r'\bIcons\.|\bCupertinoIcons\.',
  'FromSeed': r'fromSeed',
  'Pill': r'\bStadiumBorder\b|circular\(999\)',
  'PureColors': r'Colors\.(?:white|black)\b',
  'Ripple': r'\bInkWell\(|\bInkResponse\(',
};

Map<String, Map<String, int>> _scan() {
  final out = <String, Map<String, int>>{};
  for (final f in Directory('lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart') || f.path.endsWith('.g.dart')) {
      continue;
    }
    final path = f.path.replaceAll(r'\', '/');
    // Yorum satırları sayılmaz.
    final src = f
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
    final counts = <String, int>{
      for (final MapEntry(:key, :value) in _patterns.entries)
        key: RegExp(value).allMatches(src).length,
    };
    // Tema, Material bileşenlerinin varsayılan yüksekliğini sıfırlar.
    if (path == 'lib/ui/theme.dart') counts['Elevation'] = 0;
    // Gölge gerekirse yalnız token dosyasında tanımlanır (KB-047).
    if (path == 'lib/theme/app_tokens.dart') counts.remove('Shadow');
    counts.removeWhere((_, v) => v == 0);
    if (counts.isNotEmpty) out[path] = counts;
  }
  return out;
}

void main() {
  test('arayüz dili: yasak bileşen sayısı artmaz, azalınca kilitlenir '
      '(KB-045, KHV-HMI-033)', () {
    final baseline =
        (jsonDecode(
          File('test/ui/design_rules_baseline.json').readAsStringSync(),
        ) as Map<String, Object?>).map(
          (k, v) => MapEntry(k, (v! as Map).cast<String, int>()),
        );
    final now = _scan();
    final grew = <String>[];
    final shrank = <String>[];
    for (final MapEntry(key: path, value: counts) in now.entries) {
      for (final MapEntry(key: rule, value: n) in counts.entries) {
        final allowed = baseline[path]?[rule] ?? 0;
        if (n > allowed) grew.add('$path: $rule $n (izin $allowed)');
      }
    }
    for (final MapEntry(key: path, value: counts) in baseline.entries) {
      for (final MapEntry(key: rule, value: allowed) in counts.entries) {
        final n = now[path]?[rule] ?? 0;
        if (n < allowed) shrank.add('$path: $rule $n < $allowed');
      }
    }
    expect(grew, isEmpty, reason: 'Yeni kodda yasak bileşen kullanılamaz.');
    expect(
      shrank,
      isEmpty,
      reason: 'Göç ilerledi: test/ui/design_rules_baseline.json güncellenmeli.',
    );
  });

  test('ColorScheme.fromSeed ve saf beyaz/siyah hiç yok (KB-045)', () {
    final now = _scan();
    expect([
      for (final MapEntry(key: p, value: c) in now.entries)
        if (c.containsKey('FromSeed') || c.containsKey('PureColors')) p,
    ], isEmpty);
  });
}
