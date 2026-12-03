import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jdonuts_app/app.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';
import 'package:jdonuts_app/features/auth/data/fake_auth_repository.dart';
import 'package:jdonuts_app/features/auth/data/session_store.dart';
import 'package:material_ui/material_ui.dart';

class TestStore implements SessionStore {
  final data = <String, String>{};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async {
    data[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    data.remove(key);
  }
}

void main() {
  testWidgets('phone validation and OTP failure are shown', (tester) async {
    final repository = FakeAuthRepository(TestStore(), delay: Duration.zero);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: const JDonutsApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.image(const AssetImage('assets/images/logo.png')),
      findsWidgets,
    );
    await tester.tap(find.text("Let's get started"));
    await tester.pumpAndSettle();
    expect(find.text('Enter your phone number'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123');
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue'),
    );
    expect(button.onPressed, isNull);
    await tester.enterText(find.byType(TextField), '0912345678');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Verify your number'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '000000');
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong code. Try again.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text("What's your name?"), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text('First name is required'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Hania');
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '2');
    await tester.enterText(find.byType(TextField).at(1), '30');
    await tester.enterText(find.byType(TextField).at(2), '2000');
    await tester.pump();
    expect(find.text('Enter a real date'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'))
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField).at(1), '20');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text("Welcome to the world of J'donuts"), findsOneWidget);
  });
  testWidgets('unknown login offers registration', (tester) async {
    final repository = FakeAuthRepository(TestStore(), delay: Duration.zero);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: const JDonutsApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Already have an account? Log in'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0912345678');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text('This number is not registered.'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });
}
