import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jdonuts_app/app.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/database/catalog_refresh.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';
import 'package:jdonuts_app/features/auth/domain/auth_repository.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_screen.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Refresh extends Mock implements CatalogRefresh;

class _Auth extends Mock implements AuthRepository;

void main() {
  testWidgets('offline image uses its bundled asset without a network widget', (
    tester,
  ) async {
    const asset = 'assets/offline/monster_black.webp';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [onlineProvider.overrideWith((_) => Stream.value(false))],
        child: const MaterialApp(
          home: Center(
            child: SizedBox.square(
              dimension: 120,
              child: CatalogImage(
                record: {
                  'imageUrl': 'https://example.test/donut.png',
                  'imageAsset': asset,
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.image(const AssetImage(asset)), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('the app refreshes once when connectivity returns', (
    tester,
  ) async {
    final connectivity = StreamController<bool>();
    addTearDown(connectivity.close);
    final refresh = _Refresh();
    when(refresh.refresh).thenAnswer((_) async {});
    final session = SessionState(_Auth())..loggedIn = false;
    addTearDown(session.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onlineProvider.overrideWith((_) => connectivity.stream),
          sessionProvider.overrideWithValue(session),
          catalogRefreshProvider.overrideWithValue(refresh),
        ],
        child: const JDonutsApp(),
      ),
    );
    connectivity.add(false);
    await tester.pumpAndSettle();
    verifyNever(refresh.refresh);

    connectivity
      ..add(true)
      ..add(true);
    await tester.pumpAndSettle();
    verify(refresh.refresh).called(1);
  });

  testWidgets('Home pull-to-refresh uses the shared catalog refresh', (
    tester,
  ) async {
    final refresh = _Refresh();
    when(refresh.refresh).thenAnswer((_) async {});
    final session = SessionState(_Auth())..loggedIn = true;
    addTearDown(session.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onlineProvider.overrideWith((_) => Stream.value(true)),
          sessionProvider.overrideWithValue(session),
          catalogRefreshProvider.overrideWithValue(refresh),
          for (final table in ['members', 'banners', 'products', 'shops'])
            recordsProvider(table).overrideWith((_) => Stream.value([])),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    verify(refresh.refresh).called(1);
  });
}
