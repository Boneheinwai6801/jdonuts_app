import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jdonuts_app/app.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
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
  testWidgets('restore account name and persist the Settings language', (
    tester,
  ) async {
    const phone = '+95912345678';
    final store = TestStore();
    store.data
      ..['session'] = phone
      ..['users'] = jsonEncode({
        phone: {'firstName': 'May', 'lastName': 'Thu'},
      });

    Future<void> launch() => tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionStoreProvider.overrideWithValue(store),
          onlineProvider.overrideWith((ref) => Stream.value(true)),
          recordsProvider('members').overrideWith(
            (ref) => Stream.value([
              {
                'name': 'Seed member',
                'tier': 'silver',
                'pointsToNextTier': 500,
                'notificationCount': 2,
              },
            ]),
          ),
          for (final table in ['banners', 'products', 'shops'])
            recordsProvider(table).overrideWith((ref) => Stream.value([])),
        ],
        child: const JDonutsApp(),
      ),
    );

    await launch();
    await tester.pumpAndSettle();
    expect(find.text('May Thu'), findsOneWidget);
    expect(find.text('Seed member'), findsNothing);

    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Settings',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('May Thu'), findsOneWidget);
    expect(find.text(phone), findsOneWidget);
    final burmese = find.text('မြန်မာ');
    await tester.ensureVisible(burmese);
    await tester.pumpAndSettle();
    await tester.tap(burmese);
    await tester.pumpAndSettle();
    expect(find.text('အက်ပ် ဘာသာစကား'), findsOneWidget);
    expect(find.text(phone), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await launch();
    await tester.pumpAndSettle();
    expect(find.text('May Thu'), findsOneWidget);
    expect(
      Localizations.localeOf(tester.element(find.text('May Thu'))),
      const Locale('my'),
    );
  });

  testWidgets('reduced motion skips navigation and loading animations', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    const authDelay = Duration(milliseconds: 300);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(TestStore(), delay: authDelay),
          ),
        ],
        child: const JDonutsApp(),
      ),
    );
    await tester.pumpAndSettle();
    final start = find.text("LET'S GET STARTED");
    expect(
      ModalRoute.of(tester.element(start))?.transitionDuration,
      Duration.zero,
    );

    await tester.tap(find.byTooltip('Google'));
    await tester.pumpAndSettle();
    final sheet = find.text('Coming soon');
    expect(
      ModalRoute.of(tester.element(sheet))?.transitionDuration,
      Duration.zero,
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(start);
    await tester.pumpAndSettle();
    final phone = find.byType(TextField);
    expect(
      ModalRoute.of(tester.element(phone))?.transitionDuration,
      Duration.zero,
    );
    await tester.enterText(phone, '0912345678');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pump();
    expect(find.text('Please wait…'), findsOneWidget);
    expect(
      tester
          .widgetList<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .where((indicator) => indicator.value == null),
      isEmpty,
    );
    await tester.pump(authDelay);
    await tester.pumpAndSettle();
    expect(find.text('Verify your number'), findsOneWidget);
  });

  testWidgets('phone validation and OTP failure are shown', (tester) async {
    final store = TestStore();
    final repository = FakeAuthRepository(store, delay: Duration.zero);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: const JDonutsApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.image(const AssetImage('assets/images/image.png')),
      findsOneWidget,
    );
    expect(find.byTooltip('Google'), findsOneWidget);
    expect(find.byTooltip('Facebook'), findsOneWidget);
    await tester.tap(find.text("LET'S GET STARTED"));
    await tester.pumpAndSettle();
    expect(find.text('Enter your phone number'), findsOneWidget);
    final continueButton = find.widgetWithText(FilledButton, 'Continue');
    final screenBottom = tester.getBottomLeft(find.byType(Scaffold)).dy;
    final buttonBottom = tester.getBottomLeft(continueButton).dy;
    expect(screenBottom - buttonBottom, 24);
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .strokeWidth,
      6,
    );

    tester.view.viewInsets = FakeViewPadding(
      bottom: 240 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(continueButton).dy, buttonBottom - 240);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '123');
    final button = tester.widget<FilledButton>(continueButton);
    expect(button.onPressed, isNull);
    await tester.enterText(find.byType(TextField), '0912345678');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Verify your number'), findsOneWidget);
    expect(continueButton, findsNothing);
    await tester.enterText(find.byType(TextField), '00000');
    await tester.pumpAndSettle();
    expect(find.text('Wrong code. Try again.'), findsNothing);
    await tester.enterText(find.byType(TextField), '000000');
    await tester.pumpAndSettle();
    expect(find.text('Wrong code. Try again.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    expect(find.text("What's your name?"), findsOneWidget);
    expect(tester.getBottomLeft(continueButton).dy, buttonBottom);
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text('First name is required'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Hania');
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    final picker = find.byType(CupertinoDatePicker);
    expect(tester.getBottomLeft(continueButton).dy, buttonBottom);
    expect(find.byIcon(Icons.calendar_today_outlined), findsNothing);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    for (var index = 0; index < 3; index++) {
      await tester.tap(fields.at(index));
      await tester.pumpAndSettle();
      expect(picker, findsOneWidget);
      if (index < 2) {
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
      }
    }
    expect(tester.widget<TextField>(fields.first).controller!.text, isEmpty);
    tester
        .widget<CupertinoDatePicker>(picker)
        .onDateTimeChanged(DateTime(2000, 2, 29));
    await tester.tap(find.widgetWithText(FilledButton, 'OK'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(fields.at(0)).controller!.text, '2');
    expect(tester.widget<TextField>(fields.at(1)).controller!.text, '29');
    expect(tester.widget<TextField>(fields.at(2)).controller!.text, '2000');
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to the world of J’Donuts'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/image copy.png')),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, "LET'S EXPLORE"), findsOneWidget);
    expect(store.data['users'], contains('2000-02-29'));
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
    await tester.tap(
      find.text('Already have an account? Log In', findRichText: true),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0912345678');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text('This number is not registered.'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });
}
