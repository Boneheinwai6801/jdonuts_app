import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/database/app_database.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/offline_banner.dart';
import 'package:jdonuts_app/core/widgets/skeleton_loading.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_screen.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _productCyan = Color(0xFF52CBE7);

class ProductScreen extends ConsumerStatefulWidget {
  const new({required this.id, this.heroTag, super.key});

  final String id;
  final String? heroTag;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  int _quantity = 1;
  bool _adding = false;

  Future<void> _addToCart() async {
    if (_adding) return;
    setState(() => _adding = true);
    final l = AppLocalizations.of(context);
    var message = l.cartAdded;
    try {
      await ref.read(databaseProvider).addToCart(widget.id, _quantity);
    } on Exception {
      message = l.somethingWentWrong;
    } finally {
      if (mounted) {
        setState(() => _adding = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final offline = ref.watch(onlineProvider).value == false;
    final buttonTextStyle = Theme.of(context).textTheme.labelLarge
        ?.merge(AppTypography.button)
        .copyWith(fontSize: 15, letterSpacing: .9);
    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        backgroundColor: AppColors.homeBackground,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          if (offline) const OfflineBanner(),
          Expanded(
            child: RecordView(
              table: 'products',
              loading: const _ProductDetailsLoading(),
              builder: (products) {
                final product = products
                    .where((p) => p['id'] == widget.id)
                    .firstOrNull;
                if (product == null) return Center(child: Text(l.noItems));
                final price = product['priceMmk'] as int;
                return SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screenPadding,
                            AppSpacing.md,
                            AppSpacing.screenPadding,
                            AppSpacing.md,
                          ),
                          children: [
                            Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 34),
                                  child: _ProductCard(
                                    product: product,
                                    heroTag: widget.heroTag ?? widget.id,
                                  ),
                                ),
                                _QuantityControl(
                                  quantity: _quantity,
                                  onDecrease: _quantity > 1 && !_adding
                                      ? () => setState(() => _quantity--)
                                      : null,
                                  onIncrease: _adding
                                      ? null
                                      : () => setState(() => _quantity++),
                                ),
                              ],
                            ),
                            const SizedBox(height: 36),
                            _Description(
                              text: product['description'] as String,
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenPadding,
                          AppSpacing.xs,
                          AppSpacing.screenPadding,
                          AppSpacing.lg,
                        ),
                        child: FilledButton(
                          onPressed: _adding ? null : _addToCart,
                          style: FilledButton.styleFrom(
                            backgroundColor: _productCyan,
                            foregroundColor: AppColors.surface,
                            minimumSize: const Size.fromHeight(54),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            textStyle: buttonTextStyle,
                          ),
                          child: Text.rich(
                            TextSpan(
                              text: l.addToCart.toUpperCase(),
                              children: [
                                const TextSpan(
                                  text: '  |  ',
                                  style: TextStyle(color: Color(0x9EFFFFFF)),
                                ),
                                TextSpan(text: money(price * _quantity)),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductDetailsLoading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(24, 16, 24, 24),
    child: Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: const [
              Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 32),
                    child: AspectRatio(
                      aspectRatio: .83,
                      child: SkeletonBox(radius: AppSpacing.radiusCard),
                    ),
                  ),
                  SkeletonBox(
                    width: 168,
                    height: 60,
                    radius: AppSpacing.radiusPill,
                  ),
                ],
              ),
              SizedBox(height: 36),
              SkeletonBox(height: 16),
              SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: 16),
            ],
          ),
        ),
        const SkeletonBox(height: 54, radius: AppSpacing.radiusPill),
      ],
    ),
  );
}

class _ProductCard extends StatelessWidget {
  const new({required this.product, required this.heroTag});

  final Map<String, dynamic> product;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product['code'] as String,
                        style: AppTypography.caption.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        product['name'] as String,
                        style: AppTypography.display.copyWith(height: 1.08),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        money(product['priceMmk'] as int),
                        style: AppTypography.productName,
                      ),
                    ],
                  ),
                ),
                if (product['isNew'] == true) ...[
                  const SizedBox(width: AppSpacing.sm),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.badge,
                      borderRadius: BorderRadius.circular(AppSpacing.sm),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      child: Text(
                        l.newLabel,
                        style: AppTypography.button.copyWith(letterSpacing: 0),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: 1.1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 34),
              child: HeroMode(
                enabled: !MediaQuery.disableAnimationsOf(context),
                child: Hero(
                  tag: heroTag,
                  child: CatalogImage(record: product, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityControl extends StatelessWidget {
  const new({required this.quantity, this.onIncrease, this.onDecrease});

  final int quantity;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = IconButton.styleFrom(
      backgroundColor: _productCyan,
      disabledBackgroundColor: _productCyan.withValues(alpha: .75),
      foregroundColor: AppColors.surface,
      disabledForegroundColor: AppColors.surface,
      fixedSize: const Size.square(36),
      minimumSize: const Size.square(36),
      padding: EdgeInsets.zero,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.homeBackground,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: AppColors.surface, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton.filled(
              tooltip: l.decreaseQuantity,
              style: style,
              onPressed: onDecrease,
              icon: const Icon(Icons.remove),
            ),
            const SizedBox(width: AppSpacing.md),
            Semantics(
              label: l.quantity,
              child: AnimatedSwitcher(
                duration: AppMotion.resolve(context, AppMotion.fast),
                child: Text(
                  '$quantity',
                  key: ValueKey(quantity),
                  style: AppTypography.display,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            IconButton.filled(
              tooltip: l.increaseQuantity,
              style: style,
              onPressed: onIncrease,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}

class _Description extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 76,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.help, color: Color(0xFF84BC42), size: 19),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppLocalizations.of(context).whatsThis,
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      Expanded(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: AppColors.surface, width: 2),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: Text(
              text,
              style: AppTypography.body.copyWith(fontSize: 15, height: 1.55),
            ),
          ),
        ),
      ),
    ],
  );
}
