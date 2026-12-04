import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/core/widgets/skeleton_loading.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/features/catalog/presentation/product_screen.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  testWidgets('online images show bundled artwork or shimmer while loading', (
    tester,
  ) async {
    const url = 'https://example.test/donut.png';
    const asset = 'assets/images/logo.png';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [onlineProvider.overrideWith((_) => Stream.value(true))],
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) {
              if (ref.watch(onlineProvider).value != true) {
                return const SizedBox.shrink();
              }
              // Exercise the image callbacks without performing network I/O.
              final image = const CatalogImage(
                record: {'imageUrl': url, 'imageAsset': asset},
              ).build(context, ref) as Container;
              final network = image.child! as CachedNetworkImage;
              final remoteOnly =
                  (const CatalogImage(
                        record: {'imageUrl': url},
                      ).build(context, ref) as Container).child!
                      as CachedNetworkImage;
              expect(network.imageUrl, url);
              return Column(
                children: [
                  SizedBox.square(
                    dimension: 80,
                    child: network.placeholder!(context, url),
                  ),
                  SizedBox.square(
                    dimension: 80,
                    child: network.errorWidget!(context, url, Exception()),
                  ),
                  SizedBox.square(
                    dimension: 80,
                    child: remoteOnly.placeholder!(context, url),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(Shimmer), findsOneWidget);
    expect(find.image(const AssetImage(asset)), findsNWidgets(2));
  });

  testWidgets('product skeleton is static when reduced motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          recordsProvider('products').overrideWith(
            (_) => Stream.fromFuture(
              Future.delayed(const Duration(milliseconds: 100), () => []),
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const ProductScreen(id: 'missing'),
        ),
      ),
    );
    expect(find.byType(SkeletonLoading), findsOneWidget);
    expect(find.byType(SkeletonBox), findsWidgets);
    expect(find.byType(Shimmer), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byType(SkeletonLoading), findsNothing);
    expect(find.text('Nothing here yet'), findsOneWidget);
  });
}
