import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/entrance.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';
import 'package:jdonuts_app/features/catalog/presentation/bottom_navigation.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

Future<void> _refreshOnReconnect(AppDatabase db) async {
  try {
    await db.seed(refresh: true);
  } on Exception catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
  }
}

class MainScaffold extends ConsumerWidget {
  const new({required this.index, required this.child, super.key});
  final int index;
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    ref.listen(onlineProvider, (previous, next) {
      if (previous?.value == false && next.value == true) {
        unawaited(_refreshOnReconnect(ref.read(databaseProvider)));
      }
    });
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (ref.watch(onlineProvider).value == false)
              Container(
                width: double.infinity,
                color: AppColors.error,
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(
                  l.offlineBanner,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.surface),
                ),
              ),
            Expanded(child: child),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigation(index: index),
    );
  }
}

class RecordView extends ConsumerWidget {
  const new({required this.table, required this.builder, super.key});
  final String table;
  final Widget Function(List<Map<String, dynamic>>) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(recordsProvider(table))
      .when(
        data: builder,
        loading: () => MediaQuery.disableAnimationsOf(context)
            ? const LinearProgressIndicator()
            : Shimmer.fromColors(
                baseColor: AppColors.disabled,
                highlightColor: AppColors.surface,
                period: AppMotion.shimmer,
                child: Container(
                  height: AppSpacing.xl * 2,
                  color: AppColors.surface,
                ),
              ),
        error: (_, _) => Column(
          children: [
            Text(AppLocalizations.of(context).somethingWentWrong),
            TextButton(
              onPressed: () => ref.invalidate(recordsProvider(table)),
              child: Text(AppLocalizations.of(context).retry),
            ),
          ],
        ),
      );
}

class HomeScreen extends ConsumerWidget {
  const new({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return MainScaffold(
      index: 0,
      child: RefreshIndicator(
        onRefresh: () async {
          if (ref.read(onlineProvider).value == true) {
            await ref.read(databaseProvider).seed(refresh: true);
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            RecordView(
              table: 'members',
              builder: (members) => members.isEmpty
                  ? Text(l.noItems)
                  : ListTile(
                      leading: CircleAvatar(
                        child: CatalogImage(record: members.first),
                      ),
                      title: Text(
                        members.first['name'] as String,
                        style: AppTypography.title,
                      ),
                      subtitle: Text(
                        '${members.first['tier']} · ${members.first['pointsToNextTier']} ${l.pointsToNext}',
                      ),
                      trailing: Badge(
                        label: Text('${members.first['notificationCount']}'),
                        child: const Icon(Icons.notifications_outlined),
                      ),
                    ),
            ),
            Entrance(
              begin: .1,
              end: .65,
              child: RecordView(
                table: 'banners',
                builder: (banners) => BannerCarousel(banners: banners),
              ),
            ),
            for (final entry in [
              ('seasonal', l.seasonal),
              ('popular', l.popular),
              ('order_again', l.orderAgain),
            ].indexed)
              Entrance(
                begin: .2 + entry.$1 * .12,
                end: .65 + entry.$1 * .12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(entry.$2.$2),
                    RecordView(
                      table: 'products',
                      builder: (products) {
                        final filtered = products
                            .where(
                              (p) => (p['sections'] as List<dynamic>).contains(
                                entry.$2.$1,
                              ),
                            )
                            .toList();
                        return filtered.isEmpty
                            ? Text(l.noItems)
                            : SizedBox(
                                height: AppSpacing.xl * 8,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    for (final product in filtered)
                                      ProductTile(
                                        product: product,
                                        section: entry.$2.$1,
                                      ),
                                  ],
                                ),
                              );
                      },
                    ),
                  ],
                ),
              ),
            SectionHeader(l.shopsNearYou),
            RecordView(
              table: 'shops',
              builder: (shops) => Column(
                children: [
                  for (final shop in shops)
                    Card(
                      child: ListTile(
                        leading: SizedBox(
                          width: AppSpacing.xl * 2,
                          child: CatalogImage(record: shop),
                        ),
                        title: Text(shop['name'] as String),
                        subtitle: Text(shop['address'] as String),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const new({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MainScaffold(
    index: 4,
    child: ListView(
      children: [
        ListTile(
          title: Text(AppLocalizations.of(context).logOut),
          leading: const Icon(Icons.logout),
          onTap: () async {
            final result = await ref.read(sessionProvider).logOut();
            if (context.mounted) {
              if (result.isSuccess) {
                context.go(AppRoutes.onboarding);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context).somethingWentWrong,
                    ),
                  ),
                );
              }
            }
          },
        ),
      ],
    ),
  );
}

class BannerCarousel extends StatefulWidget {
  const new({required this.banners, super.key});
  final List<Map<String, dynamic>> banners;
  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final controller = PageController();
  Timer? timer;
  int page = 0;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    timer?.cancel();
    if (!MediaQuery.disableAnimationsOf(context) && widget.banners.length > 1) {
      timer = Timer.periodic(AppMotion.bannerAutoPlay, (_) {
        if (!controller.hasClients) return;
        page = (page + 1) % widget.banners.length;
        controller.animateToPage(
          page,
          duration: AppMotion.medium,
          curve: AppMotion.enter,
        );
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSpacing.xl * 5,
    child: PageView(
      controller: controller,
      onPageChanged: (value) => page = value,
      children: [
        for (final banner in widget.banners)
          Card(
            child: Stack(
              fit: StackFit.expand,
              children: [
                CatalogImage(record: banner),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      banner['title'] as String,
                      style: AppTypography.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
