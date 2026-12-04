import 'dart:async';

import 'package:intl/intl.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class MemberHeader extends StatelessWidget {
  const new({required this.member, this.accountName, super.key});
  final Map<String, dynamic> member;
  final String? accountName;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tier = switch (member['tier']) {
      'silver' => l.silver,
      'gold' => l.gold,
      'platinum' => l.platinum,
      _ => member['tier'] as String? ?? '',
    };
    final photo = member['photoAsset'] as String?;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.screenPadding,
        top: AppSpacing.homeHeroTop,
        bottom: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: AppSpacing.homeAvatar / 2,
                backgroundColor: AppColors.accent,
                child: photo == null
                    ? const _AvatarFallback()
                    : ClipOval(
                        child: Image.asset(
                          photo,
                          fit: BoxFit.cover,
                          width: AppSpacing.homeAvatar,
                          height: AppSpacing.homeAvatar,
                          errorBuilder: (_, _, _) => const _AvatarFallback(),
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      accountName?.isNotEmpty == true
                          ? accountName!
                          : member['name'] as String,
                      style: AppTypography.homeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(tier, style: AppTypography.body),
                  ],
                ),
              ),
              const SizedBox(width: HomeNotificationBadge.width),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Text(
              l.tierProgress(
                NumberFormat.decimalPattern().format(
                  member['pointsToNextTier'],
                ),
              ),
              style: AppTypography.body,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeNotificationBadge extends StatelessWidget {
  const new({required this.count, super.key});

  static const double _iconSize = 24;
  static const double width =
      _iconSize + AppSpacing.xs + 2 * (AppSpacing.sm + AppSpacing.md);

  final Object? count;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: const BoxDecoration(
      color: AppColors.badge,
      borderRadius: BorderRadiusDirectional.horizontal(
        start: Radius.circular(AppSpacing.radiusPill),
      ),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.notifications_none,
          size: _iconSize,
          color: AppColors.surface,
        ),
        const SizedBox(width: AppSpacing.xs),
        CircleAvatar(
          radius: AppSpacing.sm,
          backgroundColor: AppColors.surface,
          child: Text('$count', style: AppTypography.caption),
        ),
      ],
    ),
  );
}

class _AvatarFallback extends StatelessWidget {
  const new();
  @override
  Widget build(BuildContext context) => const Icon(
    Icons.sentiment_very_satisfied,
    size: AppSpacing.xl,
    color: AppColors.textPrimary,
  );
}

class BannerCarousel extends StatefulWidget {
  const new({required this.banners, super.key});
  final List<Map<String, dynamic>> banners;
  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  static const initialPage = 1000;
  final controller = PageController(
    initialPage: initialPage,
    viewportFraction: .72,
  );
  Timer? timer;
  int page = initialPage;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant BannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banners.length != widget.banners.length) _startTimer();
  }

  void _startTimer() {
    timer?.cancel();
    if (!MediaQuery.disableAnimationsOf(context) && widget.banners.length > 1) {
      timer = Timer.periodic(AppMotion.bannerAutoPlay, (_) {
        if (!controller.hasClients) return;
        controller.animateToPage(
          ++page,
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
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: AppSpacing.homeBannerHeight,
      child: PageView.builder(
        controller: controller,
        onPageChanged: (value) => page = value,
        itemBuilder: (context, index) => _BannerCard(
          banner: widget.banners[index % widget.banners.length],
          alternate: index.isOdd,
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const new({required this.banner, required this.alternate});
  final Map<String, dynamic> banner;
  final bool alternate;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      child: ColoredBox(
        color: alternate ? AppColors.promoPink : AppColors.promoOrange,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: AppSpacing.md,
              top: AppSpacing.md,
              right: AppSpacing.xl * 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.surface),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        banner['tag'] as String,
                        style: AppTypography.button,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    banner['title'] as String,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bannerTitle,
                  ),
                ],
              ),
            ),
            Positioned(
              right: -AppSpacing.lg,
              bottom: -AppSpacing.md,
              top: AppSpacing.xl,
              width: AppSpacing.xl * 4,
              child: CatalogImage(
                record: banner,
                fit: BoxFit.contain,
                backgroundColor: AppColors.transparent,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
