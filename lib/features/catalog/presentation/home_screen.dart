import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/widgets/entrance.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';
import 'package:jdonuts_app/features/catalog/presentation/bottom_navigation.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_header.dart';
import 'package:jdonuts_app/features/catalog/presentation/shops_section.dart';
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
      backgroundColor: index == 0
          ? AppColors.homeSky
          : AppColors.homeBackground,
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
          children: [
            ColoredBox(
              color: AppColors.homeSky,
              child: Column(
                children: [
                  RecordView(
                    table: 'members',
                    builder: (members) => members.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Text(l.noItems),
                          )
                        : MemberHeader(member: members.first),
                  ),
                  Entrance(
                    begin: .1,
                    end: .65,
                    child: RecordView(
                      table: 'banners',
                      builder: (banners) => BannerCarousel(banners: banners),
                    ),
                  ),
                ],
              ),
            ),
            ColoredBox(
              color: AppColors.homeBackground,
              child: Column(
                children: [
                  for (final entry in [
                    ('seasonal', l.seasonalHomeTitle),
                    ('popular', l.popularHomeTitle),
                    ('order_again', l.orderAgain),
                    ('promotions', l.seasonalPromotions),
                  ].indexed)
                    Entrance(
                      begin: .2 + entry.$1 * .12,
                      end: (.65 + entry.$1 * .12).clamp(0.0, 1.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionHeader(entry.$2.$2, showChevron: true),
                          RecordView(
                            table: 'products',
                            builder: (products) {
                              final filtered =
                                  products
                                      .where(
                                        (p) => (p['sections'] as List<dynamic>)
                                            .contains(entry.$2.$1),
                                      )
                                      .toList()
                                    ..sort(
                                      (a, b) =>
                                          ((a['sortOrder'] as int?) ?? 1000)
                                              .compareTo(
                                                (b['sortOrder'] as int?) ??
                                                    1000,
                                              ),
                                    );
                              if (filtered.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.screenPadding,
                                  ),
                                  child: Text(l.noItems),
                                );
                              }
                              return SizedBox(
                                height: AppSpacing.productRowHeight,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.screenPadding,
                                  ),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: AppSpacing.md),
                                  itemBuilder: (context, index) => ProductTile(
                                    product: filtered[index],
                                    section: entry.$2.$1,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            RecordView(
              table: 'shops',
              builder: (shops) => ShopsSection(shops: shops),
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
