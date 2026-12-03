import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

String money(int value) => '${NumberFormat.decimalPattern().format(value)} MMK';

class CatalogImage extends StatelessWidget {
  const new({required this.record, this.height, super.key});
  final Map<String, dynamic> record;
  final double? height;
  @override
  Widget build(BuildContext context) {
    final url = record['imageUrl'] as String?;
    final asset =
        record['imageAsset'] as String? ?? record['photoAsset'] as String?;
    const fallback = Center(
      child: Icon(
        Icons.donut_large,
        size: AppSpacing.xl * 2,
        color: AppColors.accent,
      ),
    );
    return Container(
      height: height,
      color: AppColors.homeBackground,
      child: url != null && url.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            )
          : asset != null
          ? Image.asset(
              asset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            )
          : fallback,
    );
  }
}

class ProductTile extends StatelessWidget {
  const new({required this.product, required this.section, super.key});
  final Map<String, dynamic> product;
  final String section;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final id = product['id'] as String;
    final heroTag = '$section:$id';
    return SizedBox(
      width: AppSpacing.xl * 5,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.productPath(id), extra: heroTag),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Hero(
                        tag: heroTag,
                        child: CatalogImage(record: product),
                      ),
                    ),
                    if (product['discountPercent'] != null)
                      Positioned(
                        top: AppSpacing.sm,
                        left: AppSpacing.sm,
                        child: Chip(
                          label: Text(
                            l.discount(product['discountPercent'] as int),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['name'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body,
                    ),
                    Text(
                      money(product['priceMmk'] as int),
                      style: AppTypography.title,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const new(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    child: Text(title, style: AppTypography.title),
  );
}
