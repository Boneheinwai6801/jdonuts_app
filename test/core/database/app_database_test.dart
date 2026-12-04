import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/database/catalog_refresh.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('seeds catalog once and refreshes stored data', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.seed();
    await db.seed();
    final products = await db.watchRecords('products').first;
    final members = await db.watchRecords('members').first;
    expect(products.length, 11);
    expect(members.single['totalPoints'], 680000);
    await db.customStatement(
      "UPDATE products SET payload = '{}' WHERE id = 'p_coconut'",
    );
    await db.customStatement('UPDATE challenges SET payload = ? WHERE id = ?', [
      jsonEncode({'id': 'c_1', 'progress': 7}),
      'c_1',
    ]);
    final refresh = CatalogRefresh(db);
    final pending = refresh.refresh();
    expect(refresh.refresh(), same(pending));
    await pending;
    expect(
      (await db.watchRecords('products').first).firstWhere(
        (p) => p['id'] == 'p_coconut',
      )['name'],
      'Coconut Donut',
    );
    expect(
      (await db.watchRecords('challenges').first).firstWhere(
        (record) => record['id'] == 'c_1',
      )['progress'],
      7,
    );
    await db.addToCart('p_coconut', 2);
    await db.addToCart('p_coconut', 1);
    expect(
      (await db.customSelect('SELECT quantity FROM cart_items').getSingle())
          .read<int>('quantity'),
      3,
    );
  });
  test(
    'version one catalog upgrades without replacing member or cart data',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'jdonuts-migration-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/catalog.sqlite');
      final oldDb = AppDatabase.forTesting(NativeDatabase(file));
      await oldDb.seed();
      await oldDb.customStatement('DELETE FROM products WHERE id = ?', [
        'p_monster_black',
      ]);
      await oldDb.customStatement(
        'UPDATE products SET payload = ? WHERE id = ?',
        [
          jsonEncode({
            'id': 'p_coconut',
            'name': 'Custom name',
            'priceMmk': 777,
            'imageAsset': 'assets/images/coconut.png',
            'imageUrl': null,
            'sections': ['popular'],
          }),
          'p_coconut',
        ],
      );
      await oldDb.customStatement(
        'UPDATE members SET payload = ? WHERE id = ?',
        [
          jsonEncode({'id': 'm_001', 'name': 'Existing member'}),
          'm_001',
        ],
      );
      await oldDb.addToCart('p_coconut', 3);
      await oldDb.customStatement('DROP TABLE seed_revisions');
      await oldDb.customStatement('PRAGMA user_version = 1');
      await oldDb.close();

      final upgraded = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(upgraded.close);
      await upgraded.seed();
      final products = await upgraded.watchRecords('products').first;
      final coconut = products.firstWhere((p) => p['id'] == 'p_coconut');
      expect(coconut['name'], 'Custom name');
      expect(coconut['priceMmk'], 777);
      expect(coconut['imageAsset'], 'assets/offline/cake_coconut.webp');
      expect(coconut['imageUrl'], contains('Cake%20Coconut.png'));
      expect(products.any((p) => p['id'] == 'p_monster_black'), isTrue);
      expect(
        (await upgraded.watchRecords('members').first).single['name'],
        'Existing member',
      );
      await upgraded.seed(refresh: true);
      expect(
        (await upgraded.watchRecords('members').first).single['name'],
        'Existing member',
      );
      expect(
        (await upgraded
                .customSelect('SELECT quantity FROM cart_items')
                .getSingle())
            .read<int>('quantity'),
        3,
      );
    },
  );

  test(
    'catalog upgrade installs offline photos and preserves online URLs',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.seed();
      await db.customStatement(
        "UPDATE seed_revisions SET revision = 2 WHERE id = 'catalog'",
      );
      await db.customStatement('UPDATE products SET payload = ? WHERE id = ?', [
        jsonEncode({
          'id': 'p_coconut',
          'name': 'Existing product',
          'imageAsset': 'assets/images/cake_coconut.webp',
          'imageUrl': 'https://example.test/coconut.png',
        }),
        'p_coconut',
      ]);

      await db.seed();
      final coconut = (await db.watchRecords('products').first).firstWhere(
        (p) => p['id'] == 'p_coconut',
      );
      expect(coconut['imageAsset'], 'assets/offline/cake_coconut.webp');
      expect(coconut['imageUrl'], 'https://example.test/coconut.png');
      expect(coconut['name'], 'Existing product');
    },
  );

  test('every cold-start record references a bundled image', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.seed();

    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final bundled = manifest.listAssets().toSet();
    for (final table in [
      'products',
      'banners',
      'shops',
      'members',
      'challenges',
    ]) {
      final records = await db.watchRecords(table).first;
      expect(records, isNotEmpty);
      for (final record in records) {
        final asset = record['imageAsset'] ?? record['photoAsset'];
        expect(bundled, contains(asset), reason: "$table/${record['id']}");
      }
    }
  });
}
