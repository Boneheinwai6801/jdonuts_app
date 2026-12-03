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
  const BottomNavigation({required this.index, super.key});
  final int index;

  /// The selected item takes this many "units" of width, others take 1.
  static const double _selectedFlex = 2;

  /// Height of the blue bar (excluding the bottom safe-area inset).
  /// Increase for a taller bar, decrease for a shorter one.
  static const double _barHeight = 88;

  /// Vertical gap between the bar edge and the pill.
  /// Increase to make the pill shorter inside the bar.
  static const double _pillVerticalInset = AppSpacing.md;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final labels = [l.home, l.rewards, l.menu, l.wallet, l.settings];
    final icons = [
      Icons.home_outlined,
      Icons.card_giftcard, // swap for a crown icon/SVG
      Icons.restaurant_menu, // swap for your round "menu" icon/SVG
      Icons.account_balance_wallet_outlined,
      Icons.settings_outlined,
    ];
    final memory = ref.read(_navigationProvider);

    return DecoratedBox(
      // Top half = primary color, bottom half = pink accent.
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary,
            AppColors.primary,
            AppColors.accent,
            AppColors.accent,
          ],
          stops: [0, 0.5, 0.5, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 18, right: 18, top: 10),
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
              height: _barHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Total width = (items - 1) * 1 + selectedFlex units.
                  final totalUnits = labels.length - 1 + _selectedFlex;
                  final unit = constraints.maxWidth / totalUnits;

                  // Left edge of item i given the current selection.
                  double startOf(int i) =>
                      i <= index ? unit * i : unit * (i - 1 + _selectedFlex);

                  return Stack(
                    children: [
                      // Animated pill
                      TweenAnimationBuilder<double>(
                        tween: Tween(
                          begin: startOf(memory.previous),
                          end: startOf(index),
                        ),
                        duration: AppMotion.resolve(context, AppMotion.medium),
                        curve: AppMotion.emphasized,
                        builder: (context, left, _) => Positioned(
                          left: left + AppSpacing.xs,
                          width: unit * _selectedFlex - AppSpacing.xs * 2,
                          top: _pillVerticalInset,
                          bottom: _pillVerticalInset,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              border: Border.all(color: AppColors.surface),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusPill,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Items fill the stack so they center vertically
                      Positioned.fill(
                        child: Row(
                          children: [
                            for (var i = 0; i < labels.length; i++)
                              Expanded(
                                flex: i == index ? 2 : 1,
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
                                        showPlaceholderSheet(
                                          context,
                                          labels[i],
                                        );
                                        return;
                                      }
                                      memory.previous = index;
                                      if (i == 0) context.go(AppRoutes.home);
                                      if (i == 1) context.go(AppRoutes.rewards);
                                      if (i == 4) context.go('/settings');
                                    },
                                    child: Center(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            icons[i],
                                            color: AppColors.surface,
                                          ),
                                          if (i == index) ...[
                                            const SizedBox(
                                              width: AppSpacing.xs,
                                            ),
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
                              ),
                          ],
                        ),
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
