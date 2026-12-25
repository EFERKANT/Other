// Cihazdaki verinin ileride hesaba kayıpsız taşınabilmesi (KHV-ARC-002).
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:ev_kahvesi/data/database.dart';
import 'package:ev_kahvesi/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';

import '../helpers.dart' show bundle;

/// Tablo adından dışa aktarım anahtarına.
const _exportKey = {
  'kv_entries': 'kv',
  'user_recipes': 'recipes',
  'favorites': 'favorites',
  'beans': 'beans',
  'brews': 'brews',
  'event_log': 'events',
};

Future<void> _fill(AppDatabase db) async {
  final v60 = bundle.recipes
      .firstWhere((r) => r.id == 'sys-v60')
      .copyWith(id: 'r-1', owner: RecipeOwner.user, name: 'Benim V60');
  await db.writeJson('settings', {'onboardingDone': true});
  await db.writeJson('draft:taste:b-1', {'notes': 'geçici'});
  await db.saveUserRecipe(v60);
  await db.setFavorite('r-1', favorite: true);
  await db.saveBean(
    BeansCompanion.insert(id: 'k-1', name: 'Kenya', createdAt: DateTime(2026)),
  );
  await db.insertBrew(
    BrewsCompanion.insert(
      id: 'b-1',
      brewedAt: DateTime(2026, 11, 20),
      recipeId: 'r-1',
      lineageId: 'r-1',
      methodId: 'v60',
      recipeJson: jsonEncode(v60.toJson()),
    ),
  );
  await db.logEvent('maintenance_done', {'task': 'descale'});
}

void main() {
  test('dışa aktarım her kullanıcı tablosunu kapsar; içe aktarınca kayıp '
      'olmaz; olaylar cihaza özgü sayısal kimlik taşımaz; geçici taslak '
      'girmez (KHV-ARC-002, ARC-004, KHV-NFR-030, KHV-NFR-030.3)', () async {
    final a = AppDatabase(NativeDatabase.memory());
    final b = AppDatabase(NativeDatabase.memory());
    addTearDown(a.close);
    addTearDown(b.close);
    await _fill(a);
    final data = await a.exportAll(at: DateTime(2026, 11, 28));

    for (final t in a.allTables) {
      expect(
        _exportKey.keys,
        contains(t.actualTableName),
        reason: 'yeni tablo dışa aktarıma eklenmeli: ${t.actualTableName}',
      );
      final rows = data[_exportKey[t.actualTableName]] as List<Object?>;
      final count = await a
          .customSelect('SELECT COUNT(*) AS c FROM ${t.actualTableName}')
          .getSingle();
      final expected = t.actualTableName == 'kv_entries'
          ? count.read<int>('c') -
                1 // taslak
          : count.read<int>('c');
      expect(rows, hasLength(expected), reason: t.actualTableName);
    }
    final events = (data['events']! as List<Object?>).cast<Map>();
    expect(events.every((e) => !e.containsKey('id')), isTrue);
    expect(
      (data['kv']! as List<Object?>).cast<Map>().map((e) => e['key']),
      isNot(contains('draft:taste:b-1')),
    );

    await b.importAll(jsonDecode(jsonEncode(data)) as Map<String, Object?>);
    final again = await b.exportAll(at: DateTime(2026, 11, 28));
    for (final k in ['recipes', 'favorites', 'beans', 'brews']) {
      expect(jsonEncode(again[k]), jsonEncode(data[k]), reason: k);
    }
    final evB = (again['events']! as List<Object?>).cast<Map>();
    // İçe aktarma kendi olayını da ekler.
    expect(evB.where((e) => e['type'] == 'maintenance_done'), hasLength(1));
  });

  test('kayıt kimlikleri cihazdan bağımsız UUID v4; hesaba taşınırken '
      'çakışmaz (KHV-ARC-002, KHV-ARC-001)', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final id = container.read(idProvider);
    final ids = {for (var i = 0; i < 1000; i++) id()};
    expect(ids, hasLength(1000));
    final v4 = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    expect(ids.every(v4.hasMatch), isTrue);
  });
}
