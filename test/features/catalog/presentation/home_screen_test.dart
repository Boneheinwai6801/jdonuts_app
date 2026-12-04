import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/features/catalog/presentation/bottom_navigation.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_section_screen.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_screen.dart';
import 'package:jdonuts_app/features/catalog/presentation/product_screen.dart';
import 'package:jdonuts_app/features/settings/presentation/settings_screen.dart';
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
      'sections': ['seasonal', 'popular'],
    };
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
        GoRoute(
          path: '/catalog/:section',
          builder: (_, state) => CatalogSectionScreen(
            section: CatalogSection.fromId(state.pathParameters['section'])!,
          ),
        ),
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
                'imageAsset': 'assets/images/seasonal_banner.webp',
              },
            ]),
          ),
          recordsProvider('products').overrideWith(
            (ref) => Stream.value([
              product,
              {
                ...product,
                'id': 'blue',
                'name': 'Monster Blue Flake',
                'sections': ['seasonal'],
              },
              {
                ...product,
                'id': 'popular',
                'name': 'Popular donut',
                'sections': ['popular'],
              },
            ]),
          ),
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
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Saved member'), findsOneWidget);
    expect(find.text('500 points to next tier'), findsOneWidget);
    expect(find.text('Seasonal specials💕'), findsOneWidget);
    final seasonalHeader = find.ancestor(
      of: find.text('Seasonal specials💕'),
      matching: find.byType(SectionHeader),
    );
    final seasonalChevron = find.descendant(
      of: seasonalHeader,
      matching: find.byIcon(Icons.chevron_right),
    );
    await tester.ensureVisible(seasonalChevron);
    await tester.pumpAndSettle();
    await tester.tap(seasonalChevron);
    await tester.pumpAndSettle();
    expect(find.text('Seasonal specials'), findsOneWidget);
    expect(find.text('Monster Black Flake'), findsOneWidget);
    expect(find.text('Monster Blue Flake'), findsOneWidget);
    expect(find.text('Popular donut'), findsNothing);
    expect(find.text('4,500 Ks'), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'bLuE');
    await tester.pumpAndSettle();
    expect(find.text('Monster Black Flake'), findsNothing);
    final blue = find.text('Monster Blue Flake');
    await tester.ensureVisible(blue);
    await tester.pumpAndSettle();
    await tester.tap(blue);
    await tester.pumpAndSettle();
    expect(find.text('TEST'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    final member = find.text('Saved member');
    final seasonal = find.text('Seasonal specials💕');
    final notification = find.byIcon(Icons.notifications_none);
    final navigation = find.byType(BottomNavigation);
    final navigationBounds = tester.getRect(navigation);
    expect(navigationBounds.bottom, 568);
    expect(navigationBounds.height, 79);
    final memberTop = tester.getTopLeft(member).dy;
    final seasonalTop = tester.getTopLeft(seasonal).dy;
    final notificationCenter = tester.getCenter(notification);
    final scroll =
        tester.state<ScrollableState>(find.byType(Scrollable).first).position
          ..jumpTo(60);

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(member).dy, closeTo(memberTop - 20, .1));
    expect(tester.getTopLeft(seasonal).dy, closeTo(seasonalTop - 60, .1));
    expect(tester.getCenter(notification), notificationCenter);
    expect(tester.getRect(navigation), navigationBounds);

    scroll.jumpTo(0);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(member).dy, memberTop);
    expect(tester.getTopLeft(seasonal).dy, seasonalTop);

    await tester.timedDrag(
      find.byType(ListView).first,
      const Offset(0, -240),
      const Duration(milliseconds: 800),
    );
    await tester.pumpAndSettle();
    expect(tester.getCenter(notification), notificationCenter);
    expect(find.byIcon(Icons.donut_large), findsWidgets);
    expect(tester.takeException(), isNull);
    final productName = find.text('Monster Black Flake').first;
    await tester.ensureVisible(productName);
    await tester.pumpAndSettle();
    await tester.tap(productName);
    await tester.pumpAndSettle();
    expect(find.text('TEST'), findsOneWidget);
    await tester.scrollUntilVisible(find.text("What's this?"), 120);
    await tester.pumpAndSettle();
    expect(find.text("What's this?"), findsOneWidget);
    final increase = find.byTooltip('Increase quantity');
    await tester.ensureVisible(increase);
    await tester.pumpAndSettle();
    await tester.tap(increase);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('9,000 MMK', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Decrease quantity'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.remove))
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final shop = find.text('Shop A');
    await tester.scrollUntilVisible(
      shop,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(shop, findsOneWidget);
    expect(tester.takeException(), isNull);

    Finder tab(String label) => find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label == label,
    );
    await tester.tap(tab('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.tap(tab('Settings'));
    await tester.pumpAndSettle();
    expect(tester.widget<Semantics>(tab('Settings')).properties.selected, true);
    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();
    expect(tester.widget<Semantics>(tab('Home')).properties.selected, true);
  });
}
