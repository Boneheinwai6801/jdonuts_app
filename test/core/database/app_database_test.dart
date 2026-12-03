import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jdonuts_app/core/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('seeds catalog once and refreshes stored data', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.seed();
    await db.seed();
    final products = await db.watchRecords('products').first;
    final members = await db.watchRecords('members').first;
    expect(products.length, 6);
    expect(members.single['totalPoints'], 680000);
    await db.customStatement(
      "UPDATE products SET payload = '{}' WHERE id = 'p_coconut'",
    );
    await db.seed(refresh: true);
    expect(
      (await db.watchRecords('products').first).firstWhere(
        (p) => p['id'] == 'p_coconut',
      )['name'],
      'Coconut Donut',
    );
    await db.addToCart('p_coconut', 2);
    await db.addToCart('p_coconut', 1);
    expect(
      (await db.customSelect('SELECT quantity FROM cart_items').getSingle())
          .read<int>('quantity'),
      3,
    );
  });
}
