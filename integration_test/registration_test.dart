import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jdonuts_app/app.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';
import 'package:jdonuts_app/features/auth/data/fake_auth_repository.dart';
import 'package:jdonuts_app/features/auth/data/session_store.dart';
import 'package:material_ui/material_ui.dart';

class TestStore implements SessionStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('register, open home, and view a product', (tester) async {
    final auth = FakeAuthRepository(TestStore(), delay: Duration.zero);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          onlineProvider.overrideWith((ref) => Stream.value(true)),
        ],
        child: const JDonutsApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text("Let's get started"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0912345678');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Hania');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '1');
    await tester.enterText(find.byType(TextField).at(1), '1');
    await tester.enterText(find.byType(TextField).at(2), '2000');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text("Welcome to the world of J'donuts"), findsOneWidget);
    await tester.tap(find.text("Let's explore"));
    for (var attempt = 0; attempt < 100; attempt++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (find.text('Monster Black Flake').evaluate().isNotEmpty) break;
    }
    expect(find.text('Seasonal specials💕'), findsOneWidget);
    await tester.ensureVisible(find.text('Monster Black Flake').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Monster Black Flake').first);
    await tester.pumpAndSettle();
    expect(find.text("What's this?"), findsOneWidget);
  });
}
