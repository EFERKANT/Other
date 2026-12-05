import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kahve_core/kahve_core.dart';

part 'database.g.dart';

/// Anahtar-değer ayarları; ayarlar, ekipman profili ve aktif demleme
/// durumu JSON olarak tutulur (KHV-HMI-040, KHV-NFR-003).
class KvEntries extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Kullanıcı tarifleri (KHV-FR-RCP-006, RCP-013).
class UserRecipes extends Table {
  TextColumn get id => text()();
  TextColumn get methodId => text()();
  TextColumn get json => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Favori tarif kimlikleri; sistem tarifleri de favorilenebilir
/// (KHV-FR-RCP-011).
class Favorites extends Table {
  TextColumn get recipeId => text()();

  @override
  Set<Column<Object>> get primaryKey => {recipeId};
}

/// Çekirdek kaydı (KHV-FR-LOG-004, LOG-008, ENG-003).
class Beans extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get roaster => text().withDefault(const Constant(''))();
  TextColumn get origin => text().withDefault(const Constant(''))();
  TextColumn get roastLevel => text().withDefault(const Constant('medium'))();
  DateTimeColumn get roastDate => dateTime().nullable()();
  RealColumn get packageG => real().nullable()();
  RealColumn get remainingG => real().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Demleme kaydı (KHV-FR-LOG-001, KHV-FR-RCP-014).
///
/// Tarifin demleme anındaki hali [recipeJson] olarak saklanır; tarif sonradan
/// silinse veya değişse de kayıt kendi parametrelerini gösterir.
class Brews extends Table {
  TextColumn get id => text()();
  DateTimeColumn get brewedAt => dateTime()();
  TextColumn get recipeId => text()();

  /// Dial-in zinciri kimliği: kök (kaynak) tarifin kimliği.
  TextColumn get lineageId => text()();
  TextColumn get methodId => text()();
  TextColumn get recipeJson => text()();
  TextColumn get beanId => text().nullable()();
  TextColumn get equipmentJson => text().withDefault(const Constant('{}'))();
  IntColumn get actualTimeS => integer().nullable()();
  TextColumn get assessmentJson => text().nullable()();
  IntColumn get score => integer().nullable()();
  TextColumn get correctionJson => text().nullable()();
  BoolColumn get correctionAccepted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get manual => boolean().withDefault(const Constant(false))();

  /// Terazide tartılan kahve (g); yalnız sonuç değeri saklanır
  /// (KHV-FR-SCL-009). Şema v2.
  RealColumn get actualCoffeeG => real().nullable()();

  /// Terazide ölçülen toplam su veya espresso çıktısı (g). Şema v2.
  RealColumn get actualWaterG => real().nullable()();

  /// Anı: kiminle içildi; ad listesi (JSON). Yalnız cihazda kalır, paylaşım
  /// kartına girmez (KB-032).
  TextColumn get companionsJson => text().withDefault(const Constant('[]'))();

  /// Anı: nerede içildi (KB-032).
  TextColumn get place => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Yapılandırılmış olay kaydı (KHV-ARC-004).
class EventLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();
  TextColumn get type => text()();
  TextColumn get payload => text().withDefault(const Constant('{}'))();
}

/// Uygulamanın yerel veritabanı. Şema sürümlenir (KHV-NFR-028); her şema
/// değişikliğinde [schemaVersion] artırılır ve `migration` içine adım
/// eklenir, `test/data/migration_test.dart` güncellenir.
@DriftDatabase(
  tables: [KvEntries, UserRecipes, Favorites, Beans, Brews, EventLog],
)
class AppDatabase extends _$AppDatabase {
  /// [clock] kayıt zamanları için duvar saatidir; testte sahtesi verilir
  /// (CLAUDE.md zaman kuralı, KB-023).
  AppDatabase(super.e, {this.clock = DateTime.now});

  /// Kayıt zamanı kaynağı.
  final DateTime Function() clock;

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // v1 → v2: gerçekleşen doz ve su (KHV-FR-SCL-009, KHV-ARC-007).
      if (from < 2) {
        await m.addColumn(brews, brews.actualCoffeeG);
        await m.addColumn(brews, brews.actualWaterG);
      }
      // v2 → v3: anı alanları, kiminle ve nerede (KB-032).
      if (from < 3) {
        await m.addColumn(brews, brews.companionsJson);
        await m.addColumn(brews, brews.place);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // --- Anahtar-değer ---

  Future<Map<String, Object?>?> readJson(String key) async {
    final row = await (select(
      kvEntries,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    if (row == null) return null;
    return (jsonDecode(row.value) as Map).cast<String, Object?>();
  }

  Future<void> writeJson(String key, Map<String, Object?> value) =>
      into(kvEntries).insertOnConflictUpdate(
        KvEntriesCompanion.insert(key: key, value: jsonEncode(value)),
      );

  Future<void> deleteKey(String key) =>
      (delete(kvEntries)..where((t) => t.key.equals(key))).go();

  /// Form taslaklarını siler; [keep] verilirse o formunki kalır
  /// (KHV-HMI-040, KB-036).
  Future<void> clearDrafts({String? keep}) =>
      (delete(kvEntries)..where(
            (t) =>
                t.key.like('draft:%') &
                t.key.equals('draft:route').not() &
                (keep == null
                    ? const Constant(true)
                    : t.key.equals('draft:$keep').not()),
          ))
          .go();

  // --- Tarifler ---

  Stream<List<Recipe>> watchUserRecipes() =>
      (select(
        userRecipes,
      )..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch().map(
        (rows) => [
          for (final r in rows)
            Recipe.fromJson(
              (jsonDecode(r.json) as Map).cast<String, Object?>(),
            ),
        ],
      );

  Future<void> saveUserRecipe(Recipe r) =>
      into(userRecipes).insertOnConflictUpdate(
        UserRecipesCompanion.insert(
          id: r.id,
          methodId: r.method.id,
          json: jsonEncode(r.toJson()),
          updatedAt: clock(),
        ),
      );

  Future<void> deleteUserRecipe(String id) async {
    await (delete(userRecipes)..where((t) => t.id.equals(id))).go();
    await (delete(favorites)..where((t) => t.recipeId.equals(id))).go();
  }

  Stream<Set<String>> watchFavorites() =>
      select(favorites).watch().map((r) => {for (final f in r) f.recipeId});

  Future<void> setFavorite(String recipeId, {required bool favorite}) =>
      favorite
      ? into(
          favorites,
        ).insertOnConflictUpdate(FavoritesCompanion.insert(recipeId: recipeId))
      : (delete(favorites)..where((t) => t.recipeId.equals(recipeId))).go();

  // --- Çekirdekler ---

  Stream<List<Bean>> watchBeans({bool includeArchived = true}) {
    final q = select(beans)
      ..orderBy([
        (t) => OrderingTerm.asc(t.archived),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    if (!includeArchived) q.where((t) => t.archived.equals(false));
    return q.watch();
  }

  Future<Bean?> beanById(String id) =>
      (select(beans)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> saveBean(BeansCompanion b) =>
      into(beans).insertOnConflictUpdate(b);

  /// Demleme kaydı olan çekirdek silinemez (KHV-FR-LOG-009).
  Future<bool> deleteBean(String id) async {
    final used = await (select(brews)..where((t) => t.beanId.equals(id))).get();
    if (used.isNotEmpty) return false;
    await (delete(beans)..where((t) => t.id.equals(id))).go();
    return true;
  }

  // --- Demlemeler ---

  Stream<List<Brew>> watchBrews() =>
      (select(brews)..orderBy([(t) => OrderingTerm.desc(t.brewedAt)])).watch();

  Stream<Brew?> watchBrew(String id) =>
      (select(brews)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<Brew?> brewById(String id) =>
      (select(brews)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Aynı dial-in zincirindeki değerlendirilmiş demlemeler, eskiden yeniye.
  Future<List<Brew>> lineage(String lineageId, {String? excludeId}) {
    final q = select(brews)
      ..where(
        (t) =>
            t.lineageId.equals(lineageId) &
            t.assessmentJson.isNotNull() &
            (excludeId == null
                ? const Constant(true)
                : t.id.equals(excludeId).not()),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.brewedAt)]);
    return q.get();
  }

  /// Demlemeyi kaydeder; yeni kayıtta kullanılan dozu çekirdek stoğundan
  /// düşer (KHV-FR-ENG-003).
  Future<void> insertBrew(BrewsCompanion b, {double? doseG}) =>
      transaction(() async {
        await into(brews).insert(b);
        final beanId = b.beanId.present ? b.beanId.value : null;
        if (beanId != null && doseG != null) {
          final bean = await beanById(beanId);
          if (bean?.remainingG != null) {
            await (update(beans)..where((t) => t.id.equals(beanId))).write(
              BeansCompanion(
                remainingG: Value(deductStock(bean!.remainingG!, doseG)),
              ),
            );
          }
        }
        await logEvent('brew', {'id': b.id.value});
      });

  Future<void> updateBrew(String id, BrewsCompanion b) =>
      (update(brews)..where((t) => t.id.equals(id))).write(b);

  Future<void> deleteBrew(String id) =>
      (delete(brews)..where((t) => t.id.equals(id))).go();

  Future<void> restoreBrew(Brew b) => into(brews).insertOnConflictUpdate(b);

  /// Anılarda daha önce yazılan adlar, en sık kullanılan önce (KB-032).
  Future<List<String>> knownCompanions({int limit = 8}) async {
    final counts = <String, int>{};
    for (final row in await (selectOnly(
      brews,
    )..addColumns([brews.companionsJson])).get()) {
      final raw = row.read(brews.companionsJson) ?? '[]';
      for (final name in (jsonDecode(raw) as List<Object?>).cast<String>()) {
        counts[name] = (counts[name] ?? 0) + 1;
      }
    }
    final names = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return names.take(limit).toList();
  }

  // --- Olaylar ---

  Future<void> logEvent(String type, Map<String, Object?> payload) =>
      into(eventLog).insert(
        EventLogCompanion.insert(
          at: clock(),
          type: type,
          payload: Value(jsonEncode(payload)),
        ),
      );

  /// Yedek dosyası biçim sürümü (KHV-NFR-030).
  static const backupFormat = 1;

  /// Tüm yerel veriyi taşınabilir JSON olarak dışa aktarır (KHV-NFR-030).
  /// Olay kaydı yedeğe alınmaz.
  Future<Map<String, Object?>> exportAll({required DateTime at}) async => {
    'app': 'ev_kahvesi',
    'format': backupFormat,
    'schema': schemaVersion,
    'exportedAt': at.toIso8601String(),
    // Eşleştirilmiş terazinin cihaz kimliği yedeğe girmez; başka cihazda
    // anlamsızdır ve telefonda kalmalıdır (KB-028).
    // Açık form taslakları geçicidir, yedeğe girmez (KHV-HMI-040).
    'kv': [
      for (final r in await select(kvEntries).get())
        if (!r.key.startsWith('draft:'))
          if (r.key == 'settings')
            r
                .copyWith(
                  value: jsonEncode(
                    (jsonDecode(r.value) as Map)..remove('pairedScale'),
                  ),
                )
                .toJson()
          else
            r.toJson(),
    ],
    'recipes': [for (final r in await select(userRecipes).get()) r.toJson()],
    'favorites': [for (final r in await select(favorites).get()) r.toJson()],
    'beans': [for (final r in await select(beans).get()) r.toJson()],
    'brews': [for (final r in await select(brews).get()) r.toJson()],
    // Olay kaydı da kullanıcı verisidir; cihaza özgü sayısal kimlik
    // taşınmaz, başka cihazda veya hesapta yeniden verilir (KHV-ARC-002,
    // ARC-004).
    'events': [
      for (final e in await select(eventLog).get())
        {'at': e.at.toIso8601String(), 'type': e.type, 'payload': e.payload},
    ],
  };

  /// Yedeği doğrular ve mevcut verinin yerine yükler. Doğrulama başarısızsa
  /// mevcut veriye dokunulmaz ve [FormatException] fırlatılır.
  Future<void> importAll(Map<String, Object?> data) async {
    if (data['app'] != 'ev_kahvesi') {
      throw const FormatException('Bu dosya bir Ev Kahvesi yedeği değil.');
    }
    final format = data['format'];
    if (format is! int || format > backupFormat) {
      throw const FormatException(
        'Yedek, uygulamanın daha yeni bir sürümüyle alınmış.',
      );
    }
    List<Map<String, Object?>> rows(String key) => [
      for (final r in (data[key] as List<Object?>? ?? const []))
        (r! as Map).cast<String, Object?>(),
    ];
    final List<KvEntry> kv;
    final List<UserRecipe> recipes;
    final List<Favorite> favs;
    final List<Bean> beanRows;
    final List<Brew> brewRows;
    final List<EventLogCompanion> events;
    try {
      kv = rows('kv').map(KvEntry.fromJson).toList();
      recipes = rows('recipes').map(UserRecipe.fromJson).toList();
      for (final r in recipes) {
        Recipe.fromJson((jsonDecode(r.json) as Map).cast<String, Object?>());
      }
      favs = rows('favorites').map(Favorite.fromJson).toList();
      beanRows = rows('beans').map(Bean.fromJson).toList();
      // Şema 3'ten önceki yedeklerde anı alanları yoktur (KB-032).
      brewRows = rows('brews')
          .map((r) => Brew.fromJson({'companionsJson': '[]', ...r}))
          .toList();
      // Olaylar yedeğe sonradan eklendi; eski yedekte yoktur.
      events = [
        for (final e in rows('events'))
          EventLogCompanion.insert(
            at: DateTime.parse(e['at']! as String),
            type: e['type']! as String,
            payload: Value(e['payload'] as String? ?? '{}'),
          ),
      ];
    } on Object {
      throw const FormatException('Yedek dosyası bozuk veya eksik.');
    }
    await transaction(() async {
      await wipe();
      await batch((b) {
        b
          ..insertAll(kvEntries, kv)
          ..insertAll(userRecipes, recipes)
          ..insertAll(favorites, favs)
          ..insertAll(beans, beanRows)
          ..insertAll(brews, brewRows)
          ..insertAll(eventLog, events);
      });
      await logEvent('import', {'brews': brewRows.length});
    });
  }

  /// Tüm yerel veriyi siler (KHV-FR-SET-003).
  Future<void> wipe() => transaction(() async {
    for (final t in allTables) {
      await delete(t).go();
    }
  });
}
