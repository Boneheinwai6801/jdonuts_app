import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/features/auth/presentation/onboarding_screen.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

final _navigationProvider = Provider<_NavigationMemory>(
  (ref) => _NavigationMemory(),
);

class _NavigationMemory {
  int previous = 0;
}

class BottomNavigation extends ConsumerWidget {
  const new({required this.index, super.key});
  final int index;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final labels = [l.home, l.rewards, l.menu, l.wallet, l.settings];
    final icons = [
      Icons.home_outlined,
      Icons.card_giftcard,
      Icons.restaurant_menu,
      Icons.account_balance_wallet_outlined,
      Icons.settings_outlined,
    ];
    final memory = ref.read(_navigationProvider);
    return ColoredBox(
      color: AppColors.accent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.navBlue,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppSpacing.radiusCard),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: AppSpacing.xl * 2,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth / labels.length;
                  return Stack(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(
                          begin: memory.previous.toDouble(),
                          end: index.toDouble(),
                        ),
                        duration: AppMotion.resolve(context, AppMotion.medium),
                        curve: AppMotion.emphasized,
                        builder: (context, value, _) => Positioned(
                          left: width * value + AppSpacing.xs,
                          top: AppSpacing.sm,
                          width: width - AppSpacing.sm,
                          bottom: AppSpacing.sm,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              border: Border.all(
                                color: AppColors.surface,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusPill,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < labels.length; i++)
                            Expanded(
                              child: Semantics(
                                button: true,
                                selected: i == index,
                                label: labels[i],
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusPill,
                                  ),
                                  onTap: () {
                                    if (i == 2 || i == 3) {
                                      showPlaceholderSheet(context, labels[i]);
                                      return;
                                    }
                                    memory.previous = index;
                                    if (i == 0) context.go(AppRoutes.home);
                                    if (i == 1) context.go(AppRoutes.rewards);
                                    if (i == 4) context.go('/settings');
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(icons[i], color: AppColors.surface),
                                      if (i == index) ...[
                                        const SizedBox(width: AppSpacing.xs),
                                        Flexible(
                                          child: Text(
                                            labels[i],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.navigation,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
