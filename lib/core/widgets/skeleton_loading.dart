import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

class SkeletonLoading extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: MediaQuery.disableAnimationsOf(context)
        ? child
        : Shimmer.fromColors(
            baseColor: AppColors.disabled,
            highlightColor: AppColors.homeBackground,
            period: AppMotion.shimmer,
            child: child,
          ),
  );
}

class SkeletonBox extends StatelessWidget {
  const new({this.width, this.height, this.radius = 8, super.key});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width ?? double.infinity,
    height: height,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.disabled,
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}
