import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/features/rewards/presentation/rewards_screen.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('rewards shows member and challenge progress on a small screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final member = <String, dynamic>{
      'tier': 'silver',
      'tierProgress': .72,
      'totalPoints': 680000,
      'pointsToNextTier': 500,
      'rewardsBadgeCount': 3,
    };
    final challenges = <Map<String, dynamic>>[
      {
        'id': 'one',
        'title': 'Eat 4 Coco donuts',
        'progress': 4,
        'goal': 4,
        'rewardPts': 100,
        'kind': 'donut',
      },
      {
        'id': 'two',
        'title': 'Drink coffee',
        'progress': 9,
        'goal': 12,
        'rewardPts': 100,
        'kind': 'coffee',
      },
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onlineProvider.overrideWith((ref) => Stream.value(true)),
          recordsProvider('members')
              .overrideWith((ref) => Stream.value([member])),
          recordsProvider('challenges')
              .overrideWith((ref) => Stream.value(challenges)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: const RewardsScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('680,000'), findsOneWidget);
    expect(find.text('Total points'), findsOneWidget);
    expect(find.text('Silver'), findsOneWidget);
    expect(find.text('500 pts remaining to become Gold'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('4/4'), 150);
    expect(find.text('4/4'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final gift = find.text('Gift');
    await tester.scrollUntilVisible(gift, -150);
    await Scrollable.ensureVisible(tester.element(gift), alignment: .35);
    await tester.pump();
    await tester.tap(gift);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Nothing here yet'), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == 'Menu',
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Coming soon'), findsOneWidget);
  });
  testWidgets('enabling reduced motion settles the open Rewards screen', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onlineProvider.overrideWith((ref) => Stream.value(true)),
          recordsProvider('members').overrideWith(
            (ref) => Stream.value([
              {
                'tier': 'silver',
                'tierProgress': .72,
                'totalPoints': 680000,
                'rewardsBadgeCount': 3,
              },
            ]),
          ),
          recordsProvider('challenges').overrideWith((ref) => Stream.value([])),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RewardsScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('680,000'), findsNothing);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pumpAndSettle();
    expect(find.textContaining('680,000'), findsOneWidget);
  });
}
