import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jdonuts_app/app.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/core/widgets/offline_banner.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';
import 'package:jdonuts_app/features/auth/data/fake_auth_repository.dart';
import 'package:jdonuts_app/features/auth/data/session_store.dart';
import 'package:material_ui/material_ui.dart';

class _TestStore implements SessionStore {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'fresh install renders Home, Product and Rewards in airplane mode',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      final store = _TestStore();
      final auth = FakeAuthRepository(store, delay: Duration.zero);
      const phone = '+95912345678';
      await tester.runAsync(() async {
        expect((await auth.sendOtp(phone)).isSuccess, isTrue);
        expect(
          (await auth.verifyOtp(phoneE164: phone, code: '123456')).isSuccess,
          isTrue,
        );
        expect(
          (await auth.register(
            phoneE164: phone,
            firstName: 'Offline',
            lastName: 'Member',
            dateOfBirth: DateTime(1998),
          )).isSuccess,
          isTrue,
        );
      });
      final container = ProviderContainer(
        overrides: [
          sessionStoreProvider.overrideWithValue(store),
          authRepositoryProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const JDonutsApp(),
        ),
      );
      final member = find.text('Offline Member');
      for (
        var attempt = 0;
        attempt < 50 && member.evaluate().isEmpty;
        attempt++
      ) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pumpAndSettle();
      expect(member, findsOneWidget);
      // This provider uses the real platform connectivity service.
      expect(
        container.read(onlineProvider).value,
        isFalse,
        reason:
            'Enable airplane mode and turn off Wi-Fi before running this test.',
      );
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(
        find.image(const AssetImage('assets/offline/member.webp')),
        findsOneWidget,
      );
      final monster = find.text('Monster Black Flake').first;
      await tester.scrollUntilVisible(
        monster,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(monster);
      await tester.pumpAndSettle();
      expect(find.text('JD-MF01'), findsOneWidget);
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(
        find.image(const AssetImage('assets/offline/monster_black.webp')),
        findsOneWidget,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('There are 4 J’Donut shops near you.'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.image(const AssetImage('assets/offline/shop.webp')),
        findsWidgets,
      );

      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.label == 'Rewards',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.text('680,000'), findsOneWidget);
      expect(
        find.image(const AssetImage('assets/images/reward_donut.png')),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
