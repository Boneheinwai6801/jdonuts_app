import 'package:jdonuts_app/core/motion/app_motion.dart';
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
      final progress = MediaQuery.disableAnimationsOf(context)
          ? 1.0
          : Interval(begin, end, curve: AppMotion.enter).transform(value);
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
