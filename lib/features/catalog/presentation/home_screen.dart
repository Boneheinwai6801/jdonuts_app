import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/widgets/entrance.dart';
import 'package:jdonuts_app/core/widgets/skeleton_loading.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';
import 'package:jdonuts_app/features/catalog/presentation/bottom_navigation.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_header.dart';
import 'package:jdonuts_app/features/catalog/presentation/shops_section.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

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
  const new({
    required this.index,
    required this.child,
    this.backgroundColor = AppColors.homeBackground,
    super.key,
  });
  final int index;
  final Widget child;
  final Color backgroundColor;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final offline = ref.watch(onlineProvider).value == false;
    ref.listen(onlineProvider, (previous, next) {
      if (previous?.value == false && next.value == true) {
        unawaited(_refreshOnReconnect(ref.read(databaseProvider)));
      }
    });
    return Scaffold(
      extendBody: true,
      backgroundColor: backgroundColor,
      body: SafeArea(
        top: index != 0 || offline,
        bottom: false,
        child: Column(
          children: [
            if (offline)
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
  const new({
    required this.table,
    required this.builder,
    this.sliver = false,
    this.loading,
    super.key,
  });
  final String table;
  final Widget Function(List<Map<String, dynamic>>) builder;
  final bool sliver;
  final Widget? loading;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget status(Widget child) =>
        sliver ? SliverToBoxAdapter(child: child) : child;
    return ref
        .watch(recordsProvider(table))
        .when(
          data: builder,
          loading: () => status(
            SkeletonLoading(
              child:
                  loading ??
                  const SkeletonBox(height: AppSpacing.xl * 2, radius: 0),
            ),
          ),
          error: (_, _) => status(
            Column(
              children: [
                Text(AppLocalizations.of(context).somethingWentWrong),
                TextButton(
                  onPressed: () => ref.invalidate(recordsProvider(table)),
                  child: Text(AppLocalizations.of(context).retry),
                ),
              ],
            ),
          ),
        );
  }
}

class HomeScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      const MainScaffold(index: 0, child: _HomeFeed());
}

class _HomeFeed extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends ConsumerState<_HomeFeed> {
  static const double _heroScrollFraction = 1 / 3;
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final members = ref.watch(recordsProvider('members')).value;
    final session = ref.watch(sessionProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final feed = RefreshIndicator(
      edgeOffset: topInset,
      onRefresh: () async {
        if (ref.read(onlineProvider).value == true) {
          await ref.read(databaseProvider).seed(refresh: true);
        }
      },
      child: ListView(
        controller: _scrollController,
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ClipRect(
            child: AnimatedBuilder(
              animation: _scrollController,
              builder: (context, child) {
                final offset = _scrollController.hasClients
                    ? _scrollController.offset
                    : 0.0;
                // Keep the translated hero clipped at the catalog's top edge.
                return Transform.translate(
                  offset: Offset(
                    0,
                    reduceMotion || offset <= 0
                        ? 0
                        : offset * (1 - _heroScrollFraction),
                  ),
                  child: child,
                );
              },
              child: ColoredBox(
                color: AppColors.homeSky,
                child: Column(
                  children: [
                    SizedBox(height: topInset),
                    RecordView(
                      table: 'members',
                      loading: const _MemberLoading(),
                      builder: (members) => members.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Text(l.noItems),
                            )
                          : ListenableBuilder(
                              listenable: session,
                              builder: (context, _) => MemberHeader(
                                member: members.first,
                                accountName: session.profile?.fullName,
                              ),
                            ),
                    ),
                    Entrance(
                      begin: .1,
                      end: .65,
                      child: RecordView(
                        table: 'banners',
                        loading: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenPadding,
                          ),
                          child: SkeletonBox(
                            height: AppSpacing.homeBannerHeight,
                            radius: AppSpacing.radiusCard,
                          ),
                        ),
                        builder: (banners) => BannerCarousel(banners: banners),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ColoredBox(
            color: AppColors.homeBackground,
            child: Column(
              children: [
                for (final (index, section) in CatalogSection.values.indexed)
                  Entrance(
                    begin: .2 + index * .12,
                    end: (.65 + index * .12).clamp(0.0, 1.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          section.homeTitle(l),
                          onOpen: () => unawaited(
                            context.push(AppRoutes.sectionPath(section.id)),
                          ),
                        ),
                        RecordView(
                          table: 'products',
                          loading: _ProductRowLoading(section: section),
                          builder: (products) {
                            final filtered = section.productsFrom(products);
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
                                  section: section.id,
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
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          feed,
          if (members != null && members.isNotEmpty)
            PositionedDirectional(
              top: topInset + AppSpacing.homeHeroTop,
              end: 0,
              height: AppSpacing.homeAvatar,
              child: IgnorePointer(
                child: Center(
                  child: HomeNotificationBadge(
                    count: members.first['notificationCount'],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MemberLoading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.screenPadding,
      AppSpacing.homeHeroTop,
      AppSpacing.screenPadding,
      AppSpacing.lg,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SkeletonBox(
              width: AppSpacing.homeAvatar,
              height: AppSpacing.homeAvatar,
              radius: AppSpacing.radiusPill,
            ),
            SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 100, height: 22),
                SizedBox(height: AppSpacing.sm),
                SkeletonBox(width: 64, height: 14),
              ],
            ),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        SkeletonBox(width: 170, height: 34, radius: AppSpacing.radiusPill),
      ],
    ),
  );
}

class _ProductRowLoading extends StatelessWidget {
  const new({required this.section});

  final CatalogSection section;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSpacing.productRowHeight,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
      itemBuilder: (context, index) => SizedBox(
        width: section == CatalogSection.seasonal
            ? AppSpacing.seasonalTileWidth
            : AppSpacing.productTileWidth,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(
              height: AppSpacing.productImageHeight,
              radius: AppSpacing.radiusCard,
            ),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(width: 110, height: 16),
          ],
        ),
      ),
    ),
  );
}
