import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ShopsSection extends StatelessWidget {
  const new({required this.shops, super.key});
  final List<Map<String, dynamic>> shops;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (shops.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(l.noItems),
      );
    }
    return ColoredBox(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Text(
                l.nearbyShopsCount(shops.length),
                style: AppTypography.shopHeading,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Text(l.exploreNow, style: AppTypography.shopAction),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: AppSpacing.shopRowHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                itemCount: shops.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, index) => _ShopCard(shop: shops[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  const new({required this.shop});
  final Map<String, dynamic> shop;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox(
      width: AppSpacing.shopCardWidth,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusField),
                child: SizedBox(
                  width: double.infinity,
                  height: AppSpacing.shopImageHeight,
                  child: CatalogImage(record: shop),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                shop['name'] as String,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                shop['address'] as String,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(l.orderOnline, style: AppTypography.shopLink),
            ],
          ),
        ),
      ),
    );
  }
}
