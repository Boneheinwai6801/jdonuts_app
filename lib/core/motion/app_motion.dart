import 'package:flutter/widgets.dart';

/// Single source of truth for every duration and curve in the app.
abstract final class AppMotion {
  // Durations
  static const Duration instant = Duration(milliseconds: 80);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 600);
  static const Duration ringSweep = Duration(milliseconds: 1400);
  static const Duration shake = Duration(milliseconds: 420);
  static const Duration bannerAutoPlay = Duration(seconds: 4);
  static const Duration staggerStep = Duration(milliseconds: 70);
  static const Duration shimmer = Duration(milliseconds: 1200);
  static const Duration imageFadeIn = Duration(milliseconds: 500);
  static const Duration imageFadeOut = Duration(seconds: 1);

  // Curves
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;
  static const Curve pop = Curves.elasticOut;

  // Press feedback
  static const double pressedScale = 0.96;

  /// Respect the OS "Reduce Motion" setting.
  static Duration resolve(BuildContext context, Duration normal) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;
  }

  static AnimationStyle? sheetStyle(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null;
}
