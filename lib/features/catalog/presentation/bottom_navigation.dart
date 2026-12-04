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

  static const double _barHeight = 79;
  static const double _pillHeight = 50;
  static const double _pillInset = 9;
  static const double _iconSize = 18;
  static const _barColor = Color(0xFF32C4E9);
  static const _accentColor = Color(0xFFF359A1);
  static const _outerCorners = BorderRadius.vertical(top: Radius.circular(22));
  static const _innerCorners = BorderRadius.vertical(top: Radius.circular(21));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final labels = [l.home, l.rewards, l.menu, l.wallet, l.settings];
    const icons = [
      CustomPaint(
        size: Size.square(_iconSize),
        painter: _NavSymbolPainter(_NavSymbol.home),
      ),
      CustomPaint(
        size: Size.square(_iconSize),
        painter: _NavSymbolPainter(_NavSymbol.crown),
      ),
      CustomPaint(
        size: Size.square(_iconSize),
        painter: _NavSymbolPainter(_NavSymbol.donut),
      ),
      Icon(Icons.account_balance_wallet_outlined, size: 20),
      Icon(Icons.settings_outlined, size: 20),
    ];
    const routes = [AppRoutes.home, AppRoutes.rewards, null, null, '/settings'];
    final memory = ref.read(_navigationProvider);

    return Stack(
      children: [
        const Positioned(
          left: 0,
          right: 0,
          top: _barHeight / 2,
          bottom: 0,
          child: ColoredBox(color: _accentColor),
        ),
        SafeArea(
          top: false,
          bottom: false,
          minimum: const EdgeInsets.symmetric(horizontal: 20),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: _outerCorners,
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 1, top: 1, right: 1),
              child: Material(
                color: _barColor,
                borderRadius: _innerCorners,
                clipBehavior: Clip.antiAlias,
                child: SafeArea(
                  top: false,
                  left: false,
                  right: false,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 7, end: 2),
                    child: SizedBox(
                      height: _barHeight - 1,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // The selected tab occupies two slots.
                          final slot =
                              constraints.maxWidth / (labels.length + 1);
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                  begin: memory.previous * slot,
                                  end: index * slot,
                                ),
                                duration: AppMotion.resolve(
                                  context,
                                  AppMotion.medium,
                                ),
                                curve: AppMotion.emphasized,
                                builder: (context, start, child) =>
                                    PositionedDirectional(
                                      start: start + _pillInset,
                                      width: slot * 2 - _pillInset * 2,
                                      height: _pillHeight,
                                      child: child!,
                                    ),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: _accentColor,
                                    border: Border.all(
                                      color: AppColors.surface,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: IconTheme.merge(
                                  data: const IconThemeData(
                                    color: AppColors.surface,
                                    size: _iconSize,
                                  ),
                                  child: Row(
                                    children: [
                                      for (var i = 0; i < labels.length; i++)
                                        Expanded(
                                          flex: i == index ? 2 : 1,
                                          child: _NavTab(
                                            label: labels[i],
                                            icon: icons[i],
                                            selected: i == index,
                                            onTap: () {
                                              final route = routes[i];
                                              if (route == null) {
                                                showPlaceholderSheet(
                                                  context,
                                                  labels[i],
                                                );
                                              } else if (i != index) {
                                                memory.previous = index;
                                                context.go(route);
                                              }
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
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
            ),
          ),
        ),
      ],
    );
  }
}

class _NavTab extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      onTap: onTap,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            if (selected) ...[
              const SizedBox(width: 8),
              Flexible(
                child: ExcludeSemantics(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.navigation.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .4,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

enum _NavSymbol { home, crown, donut }

class _NavSymbolPainter extends CustomPainter {
  const new(this.symbol);

  final _NavSymbol symbol;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 20, size.height / 20);
    final outline = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (symbol) {
      case _NavSymbol.home:
        final house = Path()
          ..moveTo(3, 8.2)
          ..lineTo(10, 2.4)
          ..lineTo(17, 8.2)
          ..lineTo(17, 17.8)
          ..lineTo(3, 17.8)
          ..close()
          ..moveTo(7.5, 17.8)
          ..lineTo(7.5, 12.4)
          ..lineTo(12.5, 12.4)
          ..lineTo(12.5, 17.8);
        canvas.drawPath(house, outline);
      case _NavSymbol.crown:
        final crown = Path()
          ..moveTo(2.8, 8.4)
          ..lineTo(5.1, 16.9)
          ..lineTo(14.9, 16.9)
          ..lineTo(17.2, 8.4)
          ..lineTo(13, 10.9)
          ..lineTo(10, 4.8)
          ..lineTo(7, 10.9)
          ..close();
        canvas
          ..drawPath(crown, outline)
          ..drawCircle(const Offset(2.4, 7.3), 1.2, outline)
          ..drawCircle(const Offset(10, 3.6), 1.2, outline)
          ..drawCircle(const Offset(17.6, 7.3), 1.2, outline);
      case _NavSymbol.donut:
        final icing = Path()
          ..moveTo(1.6, 10.2)
          ..quadraticBezierTo(3.7, 12.5, 7.1, 11.1)
          ..moveTo(12.9, 11.1)
          ..quadraticBezierTo(16.3, 9.7, 18.4, 10.2);
        canvas
          ..drawCircle(const Offset(10, 10), 8.5, outline)
          ..drawCircle(const Offset(10, 10), 2.9, outline)
          ..drawPath(icing, outline);
    }
  }

  @override
  bool shouldRepaint(covariant _NavSymbolPainter oldDelegate) =>
      oldDelegate.symbol != symbol;
}
