import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Slides and fades a child during a selected portion of the entrance.
class Entrance extends StatelessWidget {
  const new({required this.child, this.begin = 0, this.end = 1, super.key});
  final Widget child;
  final double begin;
  final double end;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: AppMotion.resolve(context, AppMotion.ringSweep),
    builder: (context, value, child) {
      final progress = Interval(
        begin,
        end,
        curve: AppMotion.enter,
      ).transform(value);
      return Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, (1 - progress) * AppSpacing.lg),
          child: child,
        ),
      );
    },
    child: child,
  );
}

class BrandLogo extends StatelessWidget {
  const new({this.size = AppSpacing.xl * 5, super.key});
  final double size;
  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/logo.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

class BrandArtwork extends StatelessWidget {
  const new({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSpacing.xl * 6,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const Positioned(
          left: 0,
          top: 0,
          child: Entrance(end: .55, child: BrandLogo(size: AppSpacing.xl * 2)),
        ),
        const Positioned(
          right: 0,
          bottom: 0,
          child: Entrance(
            begin: .12,
            end: .7,
            child: BrandLogo(size: AppSpacing.xl * 2),
          ),
        ),
        Entrance(
          begin: .06,
          end: .65,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: const BrandLogo(),
          ),
        ),
      ],
    ),
  );
}
