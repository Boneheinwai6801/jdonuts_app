import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_screen.dart';
import 'package:jdonuts_app/features/catalog/presentation/product_screen.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Home uses saved member and catalog data and opens a product', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final product = <String, dynamic>{
      'id': 'black',
      'name': 'Monster Black Flake',
      'code': 'TEST',
      'priceMmk': 4500,
      'isNew': true,
      'discountPercent': null,
      'description': 'A donut',
      'imageAsset': 'assets/images/monster_black.webp',
      'sections': ['seasonal', 'popular'],
    };
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
        GoRoute(
          path: '/product/:id',
          builder: (_, state) => ProductScreen(
            id: state.pathParameters['id']!,
            heroTag: state.extra as String?,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onlineProvider.overrideWith((ref) => Stream.value(true)),
          recordsProvider('members').overrideWith(
            (ref) => Stream.value([
              {
                'name': 'Saved member',
                'tier': 'silver',
                'pointsToNextTier': 500,
                'notificationCount': 2,
              },
            ]),
          ),
          recordsProvider('banners').overrideWith(
            (ref) => Stream.value([
              {
                'id': 'banner',
                'title': 'Fresh treats',
                'tag': 'Popular',
                'imageAsset': 'assets/images/monster_black.webp',
              },
            ]),
          ),
          recordsProvider('products')
              .overrideWith((ref) => Stream.value([product])),
          recordsProvider('shops').overrideWith(
            (ref) => Stream.value([
              {
                'name': 'Shop A',
                'address': 'Yangon',
                'imageAsset': 'assets/images/logo.png',
              },
            ]),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.3),
              disableAnimations: true,
            ),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Saved member'), findsOneWidget);
    expect(find.text('500 points to next tier'), findsOneWidget);
    expect(find.text('Seasonal specials💕'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(
      find.image(const AssetImage('assets/images/monster_black.webp')),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
    final productName = find.text('Monster Black Flake').first;
    await Scrollable.ensureVisible(tester.element(productName), alignment: .35);
    await tester.pumpAndSettle();
    await tester.tap(productName);
    await tester.pumpAndSettle();
    expect(find.text('TEST'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -260));
    await tester.pumpAndSettle();
    expect(find.text("What's this?"), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Shop A'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Shop A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
