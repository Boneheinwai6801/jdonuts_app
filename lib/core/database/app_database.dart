import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

class Members extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Products extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Banners extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Shops extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Challenges extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SeedRevisions extends Table {
  TextColumn get id => text()();
  IntColumn get revision => integer()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CartItems extends Table {
  TextColumn get id => text()();
  IntColumn get quantity => integer()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Members,
    Products,
    Banners,
    Shops,
    Challenges,
    CartItems,
    SeedRevisions,
  ],
)
class AppDatabase extends _$AppDatabase {
  new() : super(driftDatabase(name: 'jdonuts'));
  new forTesting(super.e);

  static const _seedRevision = 4;
  static const _publicCatalog = {'products', 'banners', 'shops'};
  @override
  int get schemaVersion => 2;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(seedRevisions);
    },
  );

  Future<void> seed({bool refresh = false}) async {
    final files = ['member', 'products', 'banners', 'shops', 'challenges'];
    final values = await Future.wait(
      files.map(
        (name) async =>
            jsonDecode(await rootBundle.loadString('assets/seed/$name.json')),
      ),
    );
    await transaction(() async {
      final revision = await customSelect(
        "SELECT revision FROM seed_revisions WHERE id = 'catalog'",
      ).getSingleOrNull();
      final catalogRevision = revision?.read<int>('revision') ?? 0;
      for (var i = 0; i < files.length; i++) {
        final table = i == 0 ? 'members' : files[i];
        final count = await customSelect('SELECT COUNT(*) AS n FROM $table')
            .getSingle();
        final rows = values[i] is List
            ? values[i] as List<dynamic>
            : [values[i]];
        if ((refresh && _publicCatalog.contains(table)) ||
            count.read<int>('n') == 0) {
          for (final row in rows) {
            await _writeSeedRow(table, row as Map<String, dynamic>);
          }
        } else if (catalogRevision < _seedRevision) {
          for (final row in rows) {
            await _mergeCatalogRow(table, row as Map<String, dynamic>);
          }
        }
      }
      if (catalogRevision < _seedRevision) {
        await customStatement(
          "INSERT INTO seed_revisions (id, revision) VALUES ('catalog', ?) ON CONFLICT(id) DO UPDATE SET revision = excluded.revision",
          [_seedRevision],
        );
      }
    });
    markTablesUpdated({members, products, banners, shops, challenges});
  }

  Future<void> _writeSeedRow(
    String table,
    Map<String, dynamic> row,
  ) => customStatement(
    'INSERT INTO $table (id, payload) VALUES (?, ?) ON CONFLICT(id) DO UPDATE SET payload = excluded.payload',
    [row['id'], jsonEncode(row)],
  );

  Future<void> _mergeCatalogRow(String table, Map<String, dynamic> seed) async {
    final existing = await customSelect(
      'SELECT payload FROM $table WHERE id = ?',
      variables: [Variable.withString(seed['id'] as String)],
    ).getSingleOrNull();
    if (existing == null) {
      await _writeSeedRow(table, seed);
      return;
    }
    final current =
        jsonDecode(existing.read<String>('payload')) as Map<String, dynamic>;
    final assetKey = table == 'members' ? 'photoAsset' : 'imageAsset';
    final oldAsset = current[assetKey];
    const retiredProductAssets = {
      'assets/images/cake_coconut.webp',
      'assets/images/fancy_strawberry.webp',
      'assets/images/filling_strawberry.webp',
      'assets/images/frosted_chocolate.webp',
      'assets/images/monster_black.webp',
      'assets/images/monster_blue.webp',
      'assets/images/monster_yellow.webp',
    };
    final usesLegacyAsset =
        oldAsset != null &&
        (oldAsset == seed['legacyImageAsset'] ||
            retiredProductAssets.contains(oldAsset));
    final replacementAsset = seed[assetKey];
    final oldUrl = current['imageUrl'];
    final replacesUrl = oldUrl != null && oldUrl == seed['legacyImageUrl'];
    final installAsset =
        replacementAsset != null &&
        replacementAsset != oldAsset &&
        (oldAsset == null || usesLegacyAsset);
    if (installAsset || replacesUrl) {
      if (installAsset) current[assetKey] = replacementAsset;
      if (replacesUrl) current.remove('imageUrl');
      current['imageUrl'] ??= seed['imageUrl'];
      if (table == 'banners' && usesLegacyAsset && oldUrl == null) {
        current['title'] = seed['title'];
        current['tag'] = seed['tag'];
      }
      await _writeSeedRow(table, current);
    }
  }

  Stream<List<Map<String, dynamic>>> watchRecords(String table) {
    // Drift tables have different generated types.
    // ignore: omit_local_variable_types
    final Set<ResultSetImplementation<dynamic, dynamic>> watched =
        switch (table) {
          'members' => {members},
          'products' => {products},
          'banners' => {banners},
          'shops' => {shops},
          'challenges' => {challenges},
          _ => throw ArgumentError.value(table),
        };
    return customSelect(
      'SELECT payload FROM $table',
      readsFrom: watched,
    ).watch().map(
      (rows) => rows
          .map(
            (row) =>
                jsonDecode(row.read<String>('payload')) as Map<String, dynamic>,
          )
          .toList(),
    );
  }

  Future<void> addToCart(String id, int quantity) => customStatement(
    'INSERT INTO cart_items (id, quantity) VALUES (?, ?) ON CONFLICT(id) DO UPDATE SET quantity = quantity + excluded.quantity',
    [id, quantity],
  );
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
final seededDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final db = ref.watch(databaseProvider);
  await db.seed();
  return db;
});
// Riverpod does not expose the family type from its public API.
// ignore: specify_nonobvious_property_types
final recordsProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String>((
      ref,
      table,
    ) async* {
      final db = await ref.watch(seededDatabaseProvider.future);
      yield* db.watchRecords(table);
    });
