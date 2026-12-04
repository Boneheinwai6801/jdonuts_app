import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/skeleton_loading.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

String money(int value) => '${NumberFormat.decimalPattern().format(value)} MMK';

enum CatalogSection {
  seasonal('seasonal'),
  popular('popular'),
  orderAgain('order_again'),
  promotions('promotions');

  new(this.id);

  final String id;

  static CatalogSection? fromId(String? id) =>
      values.where((section) => section.id == id).firstOrNull;

  String homeTitle(AppLocalizations l) => switch (this) {
    seasonal => l.seasonalHomeTitle,
    popular => l.popularHomeTitle,
    orderAgain => l.orderAgain,
    promotions => l.seasonalPromotions,
  };

  String pageTitle(AppLocalizations l) => switch (this) {
    seasonal => l.seasonalCatalogTitle,
    popular => l.popularCatalogTitle,
    orderAgain || promotions => homeTitle(l),
  };

  List<Map<String, dynamic>> productsFrom(
    List<Map<String, dynamic>> products,
  ) =>
      products.where((product) {
        final sections = product['sections'];
        return sections is List<dynamic> && sections.contains(id);
      }).toList()..sort(
        (a, b) => ((a['sortOrder'] as int?) ?? 1000).compareTo(
          (b['sortOrder'] as int?) ?? 1000,
        ),
      );
}

class CatalogImage extends ConsumerWidget {
  const new({
    required this.record,
    this.height,
    this.fit = BoxFit.cover,
    this.backgroundColor = AppColors.surface,
    this.fallback,
    super.key,
  });
  final Map<String, dynamic> record;
  final double? height;
  final BoxFit fit;
  final Color backgroundColor;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uri = Uri.tryParse((record['imageUrl'] as String?)?.trim() ?? '');
    final url =
        uri != null &&
            (uri.scheme == 'https' || uri.scheme == 'http') &&
            uri.host.isNotEmpty
        ? uri.toString()
        : null;
    final online = url != null && ref.watch(onlineProvider).value == true;
    final asset =
        record['imageAsset'] as String? ?? record['photoAsset'] as String?;
    final unavailable =
        fallback ??
        const Center(
          child: Icon(
            Icons.donut_large,
            size: AppSpacing.xl * 2,
            color: AppColors.accent,
          ),
        );
    Widget offlineFallback() => url != null && !online
        ? _CachedFileImage(url: url, fit: fit, fallback: unavailable)
        : unavailable;
    Widget localImage() => asset == null || asset.isEmpty
        ? offlineFallback()
        : Image.asset(
            asset,
            fit: fit,
            width: double.infinity,
            height: height,
            errorBuilder: (_, _, _) => offlineFallback(),
          );
    return Container(
      height: height,
      color: backgroundColor,
      child: online
          ? CachedNetworkImage(
              imageUrl: url,
              fit: fit,
              width: double.infinity,
              height: height,
              fadeInDuration: AppMotion.resolve(context, AppMotion.imageFadeIn),
              fadeOutDuration: AppMotion.resolve(
                context,
                AppMotion.imageFadeOut,
              ),
              placeholder: (_, _) => asset != null && asset.isNotEmpty
                  ? localImage()
                  : LayoutBuilder(
                      builder: (context, constraints) => SkeletonLoading(
                        child: SkeletonBox(
                          width: constraints.hasBoundedWidth
                              ? constraints.maxWidth
                              : AppSpacing.xl * 2,
                          height: constraints.hasBoundedHeight
                              ? constraints.maxHeight
                              : height ?? AppSpacing.xl * 2,
                          radius: 0,
                        ),
                      ),
                    ),
              errorWidget: (_, _, _) => localImage(),
            )
          : localImage(),
    );
  }
}

class _CachedFileImage extends StatefulWidget {
  const new({required this.url, required this.fit, required this.fallback});

  final String url;
  final BoxFit fit;
  final Widget fallback;

  @override
  State<_CachedFileImage> createState() => _CachedFileImageState();
}

class _CachedFileImageState extends State<_CachedFileImage> {
  late Future<FileImage?> _image = _readCache(widget.url);

  @override
  void didUpdateWidget(covariant _CachedFileImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _image = _readCache(widget.url);
  }

  Future<FileImage?> _readCache(String url) async {
    try {
      final entry = await CachedNetworkImageProvider.defaultCacheManager
          .getFileFromCache(url);
      return entry == null ? null : FileImage(entry.file);
    } on Exception {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<FileImage?>(
    key: ValueKey(widget.url),
    future: _image,
    builder: (context, snapshot) {
      final image = snapshot.data;
      if (image == null) return widget.fallback;
      return Image(
        image: image,
        fit: widget.fit,
        width: double.infinity,
        errorBuilder: (_, _, _) => widget.fallback,
      );
    },
  );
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
    final width = section == 'seasonal'
        ? AppSpacing.seasonalTileWidth
        : AppSpacing.productTileWidth;
    return SizedBox(
      width: width,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        onTap: () => context.push(AppRoutes.productPath(id), extra: heroTag),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: AppSpacing.productImageHeight,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    HeroMode(
                      enabled: !MediaQuery.disableAnimationsOf(context),
                      child: Hero(
                        tag: heroTag,
                        child: CatalogImage(
                          record: product,
                          fit: BoxFit.contain,
                        ),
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
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text(
                product['name'] as String,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.productName,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const new(this.title, {this.onOpen, super.key});
  final String title;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) {
    final onOpen = this.onOpen;
    final row = Padding(
      padding: onOpen != null
          ? const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.lg,
              AppSpacing.screenPadding,
              AppSpacing.md,
            )
          : const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: onOpen != null
                  ? AppTypography.sectionTitle
                  : AppTypography.title,
            ),
          ),
          if (onOpen != null)
            const ExcludeSemantics(
              child: CircleAvatar(
                backgroundColor: AppColors.surface,
                radius: AppSpacing.md,
                child: Icon(Icons.chevron_right, color: AppColors.textPrimary),
              ),
            ),
        ],
      ),
    );
    if (onOpen == null) return row;
    return Semantics(
      button: true,
      child: InkWell(onTap: onOpen, child: row),
    );
  }
}
