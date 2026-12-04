import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/skeleton_loading.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_screen.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class CatalogSectionScreen extends StatefulWidget {
  const new({required this.section, super.key});

  final CatalogSection section;

  @override
  State<CatalogSectionScreen> createState() => _CatalogSectionScreenState();
}

class _CatalogSectionScreenState extends State<CatalogSectionScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String value) =>
      setState(() => _query = value.trim().toLowerCase());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            _CatalogHeader(section: widget.section),
            SliverToBoxAdapter(
              child: ColoredBox(
                color: AppColors.homeBackground,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.md,
                    AppSpacing.screenPadding,
                    36,
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _search,
                    textInputAction: TextInputAction.search,
                    style: AppTypography.body.copyWith(fontSize: 16),
                    decoration: InputDecoration(
                      hintText: l.catalogSearch,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Icon(Icons.search),
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: MaterialLocalizations.of(context)
                                  .deleteButtonTooltip,
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _search('');
                              },
                            ),
                      filled: true,
                      fillColor: AppColors.surface,
                      constraints: const BoxConstraints(minHeight: 54),
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(
                          Radius.circular(AppSpacing.radiusField),
                        ),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            RecordView(
              table: 'products',
              sliver: true,
              loading: const _CatalogGridLoading(),
              builder: (products) {
                final items = widget.section
                    .productsFrom(products)
                    .where(
                      (product) => (product['name'] as String)
                          .toLowerCase()
                          .contains(_query),
                    )
                    .toList();
                if (items.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(l.noItems, textAlign: TextAlign.center),
                    ),
                  );
                }
                return _CatalogGrid(section: widget.section, items: items);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogGridLoading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(24, 48, 24, 24),
    child: Column(
      children: [
        _CatalogLoadingRow(),
        SizedBox(height: AppSpacing.lg),
        _CatalogLoadingRow(),
      ],
    ),
  );
}

class _CatalogLoadingRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var column = 0; column < 2; column++) ...[
        if (column != 0) const SizedBox(width: AppSpacing.md),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(aspectRatio: 1.1, child: SkeletonBox(radius: 16)),
              SizedBox(height: AppSpacing.md),
              SkeletonBox(height: 16),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(width: 64, height: 14),
            ],
          ),
        ),
      ],
    ],
  );
}

class _CatalogHeader extends StatelessWidget {
  const new({required this.section});

  final CatalogSection section;

  @override
  Widget build(BuildContext context) {
    final seasonal = section == CatalogSection.seasonal;
    final title = section.pageTitle(AppLocalizations.of(context));
    return SliverAppBar(
      pinned: true,
      expandedHeight: 180,
      toolbarHeight: 80,
      leadingWidth: 64,
      foregroundColor: AppColors.surface,
      backgroundColor: seasonal ? const Color(0xFFA84B19) : AppColors.navBlue,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      leading: Align(
        alignment: Alignment.bottomCenter,
        child: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
      ),
      flexibleSpace: Builder(
        builder: (context) {
          final space = context
              .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
          final expansion =
              ((space.currentExtent - space.minExtent) /
                      (space.maxExtent - space.minExtent))
                  .clamp(0.0, 1.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              if (seasonal)
                Opacity(
                  opacity: expansion,
                  child: Image.asset(
                    'assets/images/seasonal_banner.webp',
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
              if (seasonal)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x27000000),
                        Color(0x16000000),
                        Color(0x62000000),
                      ],
                    ),
                  ),
                ),
              PositionedDirectional(
                start: 64 - 48 * expansion,
                end: AppSpacing.md,
                bottom: 18 + 14 * expansion,
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: expansion > .6 ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.display.copyWith(
                      color: AppColors.surface,
                      fontSize: 20 + 15 * expansion,
                      height: 1.05,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CatalogGrid extends StatelessWidget {
  const new({required this.section, required this.items});

  final CatalogSection section;
  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final numberFormat = NumberFormat.decimalPattern(l.localeName);
    final textHeight = MediaQuery.textScalerOf(context).scale(16) * 3.75;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        48,
        AppSpacing.screenPadding,
        AppSpacing.lg,
      ),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.crossAxisExtent - AppSpacing.md) / 2;
          final imageHeight = (width * .91).clamp(64.0, 220.0);
          return SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              mainAxisExtent: imageHeight + textHeight + 18,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final product = items[index];
              final id = product['id'] as String;
              final tag = 'catalog:${section.id}:$id';
              final price = numberFormat.format(product['priceMmk'] as int);
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () =>
                    context.push(AppRoutes.productPath(id), extra: tag),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: imageHeight,
                      clipBehavior: Clip.antiAlias,
                      foregroundDecoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFD7DCDE)),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: HeroMode(
                        enabled: !MediaQuery.disableAnimationsOf(context),
                        child: Hero(
                          tag: tag,
                          child: CatalogImage(
                            record: product,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['name'] as String,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.productName.copyWith(
                              fontSize: 15,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l.catalogPrice(price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body.copyWith(
                              fontSize: 15,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
